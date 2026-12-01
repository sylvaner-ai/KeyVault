import ArgumentParser
import XCTest
@testable import LokaliteCore
@testable import lokalite

/// End-to-end flows across several components: export to a real file, read it
/// back, and restore into a different vault, as after a reinstall.
final class CriticalFlowTests: XCTestCase {
    private var root: URL!

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("critical-flow-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: root)
    }

    private func makeVault(snapshots: Bool = false) throws -> Vault {
        let store = try VaultStore(path: root.appendingPathComponent("\(UUID().uuidString).db").path)
        let snapshotStore = snapshots ? SnapshotStore(directory: root.appendingPathComponent("Backups-\(UUID().uuidString)")) : nil
        return Vault(store: store, key: VaultCrypto.generateKey(), snapshots: snapshotStore)
    }

    private func dump(_ vault: Vault, project name: String, environment: String) throws -> [String: String] {
        let project = try XCTUnwrap(try vault.project(name: name))
        return Dictionary(uniqueKeysWithValues:
            try vault.list(projectId: project.id, environmentName: environment).map { ($0.name, $0.value) })
    }

    // MARK: .env

    func testEnvFileExportedToDiskImportsIdenticallyElsewhere() throws {
        let source = try makeVault()
        let project = try source.addProject(name: "app")
        let tricky = ["PLAIN": "abc", "QUOTED": #"say "hi" \o/"#, "MULTI": "line1\nline2", "EMPTY": ""]
        for (name, value) in tricky {
            _ = try source.add(name: name, value: value, projectId: project.id, environmentName: "Default")
        }

        let exported = try source.exportEnvFile(projectId: project.id, environmentName: "Default")
        let file = root.appendingPathComponent("app.env")
        try AtomicFileWriter.write(exported.data, to: file)

        let pairs = EnvFileFormat.parse(try String(contentsOf: file, encoding: .utf8))
        let target = try makeVault()
        let created = try target.createProjectFromEnv(name: "app", environmentName: "Default",
                                                      linkPath: nil, pairs: pairs)
        XCTAssertEqual(created.summary.added, tricky.count)
        XCTAssertEqual(try dump(target, project: "app", environment: "Default"), tricky)
    }

    // MARK: Full backup

    private func populate(_ vault: Vault) throws {
        let app = try vault.addProject(name: "app", path: "/tmp/app")
        _ = try vault.addEnvironment(name: "prod", projectId: app.id, color: "red")
        _ = try vault.add(name: "API_KEY", value: "dev-1", description: "key", projectId: app.id, environmentName: "Default")
        _ = try vault.add(name: "API_KEY", value: "prod-1", projectId: app.id, environmentName: "prod")
        _ = try vault.add(name: "TOKEN", value: "t", projectId: app.id, environmentName: "Default")
        try vault.setAgentAccess(name: "TOKEN", projectId: app.id, policy: .blocked)
        _ = try vault.add(name: "ASK", value: "never-exported", projectId: app.id, environmentName: "Default")
        try vault.setAgentAccess(name: "ASK", projectId: app.id, policy: .requiresApproval)
        let other = try vault.addProject(name: "other")
        _ = try vault.add(name: "DB_URL", value: "postgres://x", projectId: other.id, environmentName: "Default")
    }

    func testFullBackupFileRestoresIntoFreshVault() throws {
        let source = try makeVault()
        try populate(source)

        let built = try source.exportArchive(passphrase: "a long passphrase 1")
        let file = root.appendingPathComponent("vault.lokalite")
        try AtomicFileWriter.write(built.data, to: file)
        XCTAssertEqual(built.summary.skippedNames, ["app/ASK"])

        // "New Mac": a different vault, a different key.
        let target = try makeVault()
        let payload = try VaultArchive.open(try Data(contentsOf: file), passphrase: "a long passphrase 1")
        let plan = try target.planArchiveImport(payload)
        XCTAssertEqual(plan.conflictCount, 0)
        XCTAssertEqual(plan.newCount, 5)

        let summary = try target.importArchive(payload)
        XCTAssertEqual(summary.added, 5)
        XCTAssertEqual(try dump(target, project: "app", environment: "Default"),
                       ["API_KEY": "dev-1", "TOKEN": "t"])
        XCTAssertEqual(try dump(target, project: "app", environment: "prod"), ["API_KEY": "prod-1"])
        XCTAssertEqual(try dump(target, project: "other", environment: "Default"), ["DB_URL": "postgres://x"])
        XCTAssertNil(try dump(target, project: "app", environment: "Default")["ASK"])

        // Restoring twice changes nothing and replaces nothing.
        let again = try target.importArchive(payload)
        XCTAssertEqual(again.added, 0)
        XCTAssertEqual(again.skipped, 5)
    }

    func testWrongPassphraseNeverTouchesTheTargetVault() throws {
        let source = try makeVault()
        try populate(source)
        let archive = try source.exportArchive(passphrase: "right passphrase 12").data

        let target = try makeVault()
        let before = try target.listProjects().count
        XCTAssertThrowsError(try VaultArchive.open(archive, passphrase: "wrong passphrase 1"))
        XCTAssertEqual(try target.listProjects().count, before)
    }

    func testFailedExportWritesNothing() throws {
        let source = try makeVault()
        try populate(source)
        let archive = try source.exportArchive(passphrase: "a long passphrase 1").data
        let missing = root.appendingPathComponent("no-such-dir/vault.lokalite")

        XCTAssertThrowsError(try AtomicFileWriter.write(archive, to: missing))
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: root.path)
            .filter { $0.hasSuffix(".lokalite") || $0.contains(".tmp-") }, [])
    }

    func testLegacySingleProjectBackupStillRestores() throws {
        let source = try makeVault()
        try populate(source)
        let app = try XCTUnwrap(try source.project(name: "app"))
        let legacy = try source.export(projectId: app.id, passphrase: "legacy passphrase 1")
        XCTAssertEqual(legacy.first, 0x02)
        XCTAssertFalse(VaultArchive.isArchive(legacy))

        let target = try makeVault()
        let secrets = try target.decryptExport(legacy, passphrase: "legacy passphrase 1")
        let project = try target.addProject(name: "restored")
        let summary = try target.importEnv(pairs: secrets.map { (name: $0.key, value: $0.value) },
                                           projectId: project.id, environmentName: "Default")
        XCTAssertEqual(summary.added, secrets.count)
    }

    // MARK: Automatic backup

    func testDeletedSecretComesBackFromTheAutomaticBackup() throws {
        let vault = try makeVault(snapshots: true)
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "PRECIOUS", value: "do-not-lose", projectId: project.id, environmentName: "Default")

        try vault.delete(name: "PRECIOUS", projectId: project.id)
        XCTAssertTrue(try dump(vault, project: "app", environment: "Default").isEmpty)

        let snapshot = try XCTUnwrap(vault.listSnapshots().first)
        let payload = try vault.readSnapshot(snapshot)
        try vault.importArchive(payload)
        XCTAssertEqual(try dump(vault, project: "app", environment: "Default"), ["PRECIOUS": "do-not-lose"])
    }

    // MARK: CLI wiring

    func testCommandLineFlagsParse() throws {
        let backup = try BackupCommand.parse(["--all", "--output", "out.lokalite"])
        XCTAssertTrue(backup.all)
        XCTAssertEqual(backup.output, "out.lokalite")

        let restore = try RestoreCommand.parse(["in.lokalite", "--dry-run", "--overwrite"])
        XCTAssertTrue(restore.dryRun)
        XCTAssertTrue(restore.overwrite)

        let export = try ExportCommand.parse(["--env", "prod", "--format", "env", "--output", "x.env"])
        XCTAssertEqual(export.env, "prod")
        XCTAssertEqual(export.format, "env")

        let config = try SnapshotsCommand.Config.parse(["--keep", "5", "--on"])
        XCTAssertEqual(config.keep, 5)
        XCTAssertTrue(config.on)
    }

    func testInvalidSnapshotSettingsAreRejected() {
        XCTAssertThrowsError(try SnapshotsCommand.Config.parse(["--keep", "0"]))
        XCTAssertThrowsError(try SnapshotsCommand.Config.parse(["--on", "--off"]))
    }
}
