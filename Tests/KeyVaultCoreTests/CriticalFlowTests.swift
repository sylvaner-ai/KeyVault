import XCTest
@testable import KeyVaultCore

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
            _ = try source.add(name: name, value: value, projectId: project.id, environmentName: "Prod")
        }

        let exported = try source.exportEnvFile(projectId: project.id, environmentName: "Prod")
        let file = root.appendingPathComponent("app.env")
        try AtomicFileWriter.write(exported.data, to: file)

        let pairs = EnvFileFormat.parse(try String(contentsOf: file, encoding: .utf8))
        let target = try makeVault()
        let targetProject = try target.addProject(name: "app")
        let summary = try target.importEnv(pairs: pairs, projectId: targetProject.id,
                                           environmentName: "Prod", overwriteNames: [])
        XCTAssertEqual(summary.added, tricky.count)
        XCTAssertEqual(try dump(target, project: "app", environment: "Prod"), tricky)
    }

    // MARK: Full backup

    private func populate(_ vault: Vault) throws {
        let app = try vault.addProject(name: "app", path: "/tmp/app")
        _ = try vault.addEnvironment(name: "live", projectId: app.id)
        _ = try vault.add(name: "API_KEY", value: "dev-1", description: "key", projectId: app.id, environmentName: "Prod")
        _ = try vault.add(name: "API_KEY", value: "prod-1", projectId: app.id, environmentName: "live")
        _ = try vault.add(name: "TOKEN", value: "t", projectId: app.id, environmentName: "Prod")
        _ = try vault.add(name: "ASK", value: "exported-too", projectId: app.id, environmentName: "Prod")
        let other = try vault.addProject(name: "other")
        _ = try vault.add(name: "DB_URL", value: "postgres://x", projectId: other.id, environmentName: "Prod")
    }

    func testFullBackupFileRestoresIntoFreshVault() throws {
        let source = try makeVault()
        try populate(source)

        let built = try source.exportArchive(passphrase: "a long passphrase 1")
        let file = root.appendingPathComponent("vault.keyvault")
        try AtomicFileWriter.write(built.data, to: file)

        // "New Mac": a different vault, a different key.
        let target = try makeVault()
        let payload = try VaultArchive.open(try Data(contentsOf: file), passphrase: "a long passphrase 1")
        let plan = try target.planArchiveImport(payload)
        XCTAssertEqual(plan.conflictCount, 0)
        XCTAssertEqual(plan.newCount, 5)

        let summary = try target.importArchive(payload)
        XCTAssertEqual(summary.added, 5)
        XCTAssertEqual(try dump(target, project: "app", environment: "Prod"),
                       ["API_KEY": "dev-1", "TOKEN": "t", "ASK": "exported-too"])
        XCTAssertEqual(try dump(target, project: "app", environment: "live"), ["API_KEY": "prod-1"])
        XCTAssertEqual(try dump(target, project: "other", environment: "Prod"), ["DB_URL": "postgres://x"])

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
        let missing = root.appendingPathComponent("no-such-dir/vault.keyvault")

        XCTAssertThrowsError(try AtomicFileWriter.write(archive, to: missing))
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: root.path)
            .filter { $0.hasSuffix(".keyvault") || $0.contains(".tmp-") }, [])
    }

    // MARK: Automatic backup

    func testDeletedSecretComesBackFromTheAutomaticBackup() throws {
        let vault = try makeVault(snapshots: true)
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "PRECIOUS", value: "do-not-lose", projectId: project.id, environmentName: "Prod")

        try vault.delete(name: "PRECIOUS", projectId: project.id)
        XCTAssertTrue(try dump(vault, project: "app", environment: "Prod").isEmpty)

        let snapshot = try XCTUnwrap(vault.listSnapshots().first)
        let payload = try vault.readSnapshot(snapshot)
        try vault.importArchive(payload)
        XCTAssertEqual(try dump(vault, project: "app", environment: "Prod"), ["PRECIOUS": "do-not-lose"])
    }

    // MARK: Renommer / .txt multi-projets

    func testRenameSecretKeepsValuesAndRejectsDuplicates() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "OLD", value: "v", projectId: project.id, environmentName: "Prod")
        _ = try vault.add(name: "OTHER", value: "w", projectId: project.id, environmentName: "Prod")
        try vault.renameSecret(name: "OLD", to: "NEW", projectId: project.id)
        XCTAssertEqual(try vault.get(name: "NEW", projectId: project.id, environmentName: "Prod").value, "v")
        XCTAssertThrowsError(try vault.get(name: "OLD", projectId: project.id, environmentName: "Prod"))
        XCTAssertThrowsError(try vault.renameSecret(name: "NEW", to: "OTHER", projectId: project.id))
        XCTAssertThrowsError(try vault.renameSecret(name: "NEW", to: "1 bad", projectId: project.id))
    }

    func testAllProjectsTextExportImportsIntoAnotherVault() throws {
        let source = try makeVault()
        let a = try source.addProject(name: "alpha")
        let b = try source.addProject(name: "beta")
        _ = try source.add(name: "K1", value: "one", projectId: a.id, environmentName: "Prod")
        _ = try source.add(name: "K1", value: "dev one", projectId: a.id, environmentName: "Dev")
        _ = try source.add(name: "K2", value: "two words", projectId: b.id, environmentName: "Prod")
        let exported = try source.exportAllProjectsTextFile()
        XCTAssertEqual(exported.summary.projectCount, 3, "alpha, beta et le projet Default créé d'office")

        let target = try makeVault()
        let payload = EnvFileFormat.parseVault(String(decoding: exported.data, as: UTF8.self))
        try target.importArchive(payload)
        XCTAssertEqual(try dump(target, project: "alpha", environment: "Prod"), ["K1": "one"])
        XCTAssertEqual(try dump(target, project: "alpha", environment: "Dev"), ["K1": "dev one"])
        XCTAssertEqual(try dump(target, project: "beta", environment: "Prod"), ["K2": "two words"])
    }
}

