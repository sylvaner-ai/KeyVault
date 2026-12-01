import CryptoKit
import XCTest
@testable import LokaliteCore

final class SnapshotStoreTests: XCTestCase {
    private var directory: URL!
    private let key = VaultCrypto.generateKey()

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("snapshots-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    private func payload(_ value: String) -> VaultArchivePayload {
        VaultArchivePayload(createdAt: "now", projects: [
            ArchiveProject(name: "app", environments: [ArchiveEnvironment(name: "Default")], secrets: [
                ArchiveSecret(name: "KEY", category: "other", agentAccess: "allowed",
                              values: [ArchiveValue(environment: "Default", value: value)]),
            ]),
        ])
    }

    func testWriteReadRoundTripWithOwnerOnlyPermissions() throws {
        let store = SnapshotStore(directory: directory)
        let info = try store.write(payload("v1"), key: key, reason: "delete-secret", retention: 10)

        XCTAssertEqual(try store.read(info, key: key), payload("v1"))
        XCTAssertEqual(info.reason, "delete-secret")
        let file = try FileManager.default.attributesOfItem(atPath: info.url.path)
        XCTAssertEqual((file[.posixPermissions] as? NSNumber)?.intValue, 0o600)
        let folder = try FileManager.default.attributesOfItem(atPath: directory.path)
        XCTAssertEqual((folder[.posixPermissions] as? NSNumber)?.intValue, 0o700)
    }

    func testSnapshotContainsNoPlaintext() throws {
        let store = SnapshotStore(directory: directory)
        let info = try store.write(payload("super-secret-value"), key: key, reason: "x", retention: 10)
        let data = try Data(contentsOf: info.url)
        XCTAssertNil(data.range(of: Data("super-secret-value".utf8)))
        XCTAssertNil(data.range(of: Data("KEY".utf8)))
    }

    func testWrongKeyAndTamperingAreRejected() throws {
        let store = SnapshotStore(directory: directory)
        let info = try store.write(payload("v1"), key: key, reason: "x", retention: 10)

        XCTAssertThrowsError(try store.read(info, key: VaultCrypto.generateKey())) {
            XCTAssertEqual($0 as? ArchiveError, .snapshotUnreadable)
        }

        var data = try Data(contentsOf: info.url)
        data[data.count - 1] ^= 0x01
        try data.write(to: info.url)
        XCTAssertThrowsError(try store.read(info, key: key))
    }

    func testRetentionKeepsOnlyTheNewest() throws {
        let store = SnapshotStore(directory: directory)
        let base = Date(timeIntervalSince1970: 1_800_000_000)
        for index in 0..<4 {
            try store.write(payload("v\(index)"), key: key, reason: "r", retention: 2,
                            now: base.addingTimeInterval(Double(index)))
        }
        let kept = store.list()
        XCTAssertEqual(kept.count, 2)
        XCTAssertEqual(try store.read(kept[0], key: key), payload("v3"))
        XCTAssertEqual(try store.read(kept[1], key: key), payload("v2"))
    }

    func testUnchangedVaultDoesNotCreateAnotherSnapshot() throws {
        let store = SnapshotStore(directory: directory)
        let first = try store.write(payload("v1"), key: key, reason: "a", retention: 10)
        let second = try store.write(payload("v1"), key: key, reason: "b", retention: 10,
                                     now: Date().addingTimeInterval(5))
        XCTAssertEqual(first, second)
        XCTAssertEqual(store.list().count, 1)
    }

    func testListIgnoresForeignFilesAndSortsNewestFirst() throws {
        let store = SnapshotStore(directory: directory)
        let base = Date(timeIntervalSince1970: 1_800_000_000)
        try store.write(payload("a"), key: key, reason: "old", retention: 10, now: base)
        try store.write(payload("b"), key: key, reason: "new", retention: 10, now: base.addingTimeInterval(60))
        try Data("x".utf8).write(to: directory.appendingPathComponent("notes.txt"))

        XCTAssertEqual(store.list().map(\.reason), ["new", "old"])
    }

    func testPolicyClampsRetention() {
        XCTAssertEqual(SnapshotPolicy(retention: 0).retention, 1)
        XCTAssertEqual(SnapshotPolicy(retention: 500).retention, 50)
        XCTAssertEqual(SnapshotPolicy().retention, 10)
    }
}

final class AutomaticBackupVaultTests: XCTestCase {
    private var root: URL!

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("auto-backup-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: root)
    }

    private func makeVault(snapshotDirectory: URL? = nil) throws -> (Vault, SnapshotStore) {
        let store = try VaultStore(path: root.appendingPathComponent("vault-\(UUID().uuidString).db").path)
        let snapshots = SnapshotStore(directory: snapshotDirectory ?? root.appendingPathComponent("Backups"))
        return (Vault(store: store, key: VaultCrypto.generateKey(), snapshots: snapshots), snapshots)
    }

    private func values(in payload: VaultArchivePayload) -> [String: String] {
        var result: [String: String] = [:]
        for project in payload.projects where project.name == "app" {
            for secret in project.secrets {
                for value in secret.values { result["\(secret.name)@\(value.environment)"] = value.value }
            }
        }
        return result
    }

    func testDeleteTakesASnapshotThatStillHoldsTheSecret() throws {
        let (vault, _) = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "TOKEN", value: "keep-me", projectId: project.id, environmentName: "Default")

        try vault.delete(name: "TOKEN", projectId: project.id)

        XCTAssertTrue(try vault.list(projectId: project.id, environmentName: "Default").isEmpty)
        let snapshot = try XCTUnwrap(vault.listSnapshots().first)
        XCTAssertEqual(snapshot.reason, "delete-secret")
        XCTAssertEqual(values(in: try vault.readSnapshot(snapshot))["TOKEN@Default"], "keep-me")
    }

    func testEditKeepsTheOldValueInTheSnapshotAndRestoreBringsItBack() throws {
        let (vault, _) = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "TOKEN", value: "old", projectId: project.id, environmentName: "Default")

        _ = try vault.set(name: "TOKEN", value: "new", projectId: project.id, environmentName: "Default")

        let snapshot = try XCTUnwrap(vault.listSnapshots().first)
        let payload = try vault.readSnapshot(snapshot)
        XCTAssertEqual(values(in: payload)["TOKEN@Default"], "old")

        let plan = try vault.planArchiveImport(payload)
        let summary = try vault.importArchive(payload, overwriteKeys: plan.conflictKeys)
        XCTAssertEqual(summary.updated, 1)
        XCTAssertEqual(try vault.list(projectId: project.id, environmentName: "Default").first?.value, "old")
    }

    func testImportOverwriteSnapshotsOnceBeforeTheBatch() throws {
        let (vault, _) = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "A", value: "1", projectId: project.id, environmentName: "Default")
        _ = try vault.add(name: "B", value: "2", projectId: project.id, environmentName: "Default")

        try vault.importEnv(pairs: [("A", "x"), ("B", "y")], projectId: project.id,
                            environmentName: "Default", overwrite: true)

        let snapshots = vault.listSnapshots()
        XCTAssertEqual(snapshots.count, 1)
        XCTAssertEqual(values(in: try vault.readSnapshot(snapshots[0]))["A@Default"], "1")
    }

    func testNonDestructiveAddDoesNotSnapshot() throws {
        let (vault, _) = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "A", value: "1", projectId: project.id, environmentName: "Default")
        try vault.importEnv(pairs: [("A", "x")], projectId: project.id, environmentName: "Default",
                            overwrite: false)
        XCTAssertTrue(vault.listSnapshots().isEmpty)
    }

    func testDisabledPolicyTakesNoSnapshot() throws {
        let (vault, _) = try makeVault()
        try vault.setAutoBackupPolicy(SnapshotPolicy(enabled: false, retention: 10))
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "A", value: "1", projectId: project.id, environmentName: "Default")
        try vault.delete(name: "A", projectId: project.id)
        XCTAssertTrue(vault.listSnapshots().isEmpty)
        XCTAssertFalse(vault.autoBackupPolicy().enabled)
    }

    func testPolicyIsPersistedAndRetentionApplied() throws {
        let (vault, _) = try makeVault()
        XCTAssertEqual(vault.autoBackupPolicy(), SnapshotPolicy(enabled: true, retention: 10))

        try vault.setAutoBackupPolicy(SnapshotPolicy(enabled: true, retention: 2))
        XCTAssertEqual(vault.autoBackupPolicy().retention, 2)

        let project = try vault.addProject(name: "app")
        for index in 0..<4 {
            _ = try vault.add(name: "K\(index)", value: "v", projectId: project.id, environmentName: "Default")
            try vault.delete(name: "K\(index)", projectId: project.id)
            _ = try vault.add(name: "S\(index)", value: "v", projectId: project.id, environmentName: "Default")
            try vault.createSnapshot(reason: "manual")
            Thread.sleep(forTimeInterval: 0.01)
        }
        XCTAssertLessThanOrEqual(vault.listSnapshots().count, 2)
    }

    func testFailedSnapshotRefusesTheDestructiveChange() throws {
        // The backup folder path is a regular file, so it cannot be created.
        let blocker = root.appendingPathComponent("blocked")
        try Data("x".utf8).write(to: blocker)
        let (vault, _) = try makeVault(snapshotDirectory: blocker.appendingPathComponent("Backups"))
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "TOKEN", value: "v", projectId: project.id, environmentName: "Default")

        XCTAssertThrowsError(try vault.delete(name: "TOKEN", projectId: project.id)) { error in
            guard case VaultError.snapshotFailed = error else {
                return XCTFail("Expected snapshotFailed, got \(error)")
            }
        }
        XCTAssertEqual(try vault.list(projectId: project.id, environmentName: "Default").count, 1,
                       "the secret must still exist")
    }

    func testApprovalTierSecretsAreKeptInSnapshots() throws {
        let (vault, _) = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "LOCKED", value: "l", projectId: project.id, environmentName: "Default")
        try vault.setAgentAccess(name: "LOCKED", projectId: project.id, policy: .requiresApproval)
        _ = try vault.add(name: "OTHER", value: "o", projectId: project.id, environmentName: "Default")

        try vault.delete(name: "OTHER", projectId: project.id)

        let snapshot = try XCTUnwrap(vault.listSnapshots().first)
        XCTAssertEqual(values(in: try vault.readSnapshot(snapshot))["LOCKED@Default"], "l")
    }
}
