import XCTest
@testable import KeyVaultCore

final class VaultArchiveTests: XCTestCase {
    private let fastParameters = ExportKDFParameters(iterations: 1, memoryKiB: 64, parallelism: 1)

    private func samplePayload() -> VaultArchivePayload {
        VaultArchivePayload(createdAt: "2026-12-01T10:00:00Z", projects: [
            ArchiveProject(
                name: "app", path: "/tmp/app", icon: "folder", activeEnvironment: "prod",
                environments: [ArchiveEnvironment(name: "Default"), ArchiveEnvironment(name: "prod", color: "red")],
                secrets: [
                    ArchiveSecret(name: "API_KEY", description: "key", icon: nil, category: "apiKey",
                                  values: [ArchiveValue(environment: "Default", value: "dev-1"),
                                           ArchiveValue(environment: "prod", value: "prod-\"1\"\nline2")]),
                ]
            ),
        ])
    }

    func testSealOpenRoundTrip() throws {
        let data = try VaultArchive.seal(samplePayload(), passphrase: "correct horse", parameters: fastParameters)
        XCTAssertEqual(data.first, VaultArchive.version)
        XCTAssertTrue(VaultArchive.isArchive(data))
        XCTAssertEqual(try VaultArchive.open(data, passphrase: "correct horse"), samplePayload())
    }

    func testArchiveDoesNotContainPlaintext() throws {
        let data = try VaultArchive.seal(samplePayload(), passphrase: "pw", parameters: fastParameters)
        XCTAssertNil(data.range(of: Data("dev-1".utf8)))
        XCTAssertNil(data.range(of: Data("API_KEY".utf8)))
    }

    func testWrongPassphraseFails() throws {
        let data = try VaultArchive.seal(samplePayload(), passphrase: "right", parameters: fastParameters)
        XCTAssertThrowsError(try VaultArchive.open(data, passphrase: "wrong")) {
            XCTAssertEqual($0 as? ArchiveError, .wrongPassphraseOrTampered)
        }
    }

    func testEmptyPassphraseIsRejected() {
        XCTAssertThrowsError(try VaultArchive.seal(samplePayload(), passphrase: "", parameters: fastParameters)) {
            XCTAssertEqual($0 as? ArchiveError, .emptyPassphrase)
        }
    }

    func testTamperingWithCiphertextOrHeaderFails() throws {
        let data = try VaultArchive.seal(samplePayload(), passphrase: "pw", parameters: fastParameters)

        var ciphertext = data
        ciphertext[ciphertext.count - 1] ^= 0x01
        XCTAssertThrowsError(try VaultArchive.open(ciphertext, passphrase: "pw"))

        // Parallelism is the last byte of the KDF block (offset 12); 1 -> 2 keeps it in range.
        var header = data
        header[12] = 2
        XCTAssertThrowsError(try VaultArchive.open(header, passphrase: "pw"))
    }

    func testTruncatedArchiveFails() throws {
        let data = try VaultArchive.seal(samplePayload(), passphrase: "pw", parameters: fastParameters)
        XCTAssertThrowsError(try VaultArchive.open(data.prefix(20), passphrase: "pw")) {
            XCTAssertEqual($0 as? ArchiveError, .corrupted)
        }
        XCTAssertThrowsError(try VaultArchive.open(data.prefix(data.count - 5), passphrase: "pw"))
    }

    func testOutOfRangeKDFParametersAreRejectedBeforeDerivation() throws {
        var data = try VaultArchive.seal(samplePayload(), passphrase: "pw", parameters: fastParameters)
        // memoryKiB = 0xFFFFFFFF (about 4 TiB)
        data.replaceSubrange(5..<9, with: [0xFF, 0xFF, 0xFF, 0xFF])
        XCTAssertThrowsError(try VaultArchive.open(data, passphrase: "pw")) {
            XCTAssertEqual($0 as? ArchiveError, .unsafeParameters)
        }
    }

    func testLegacyEnvelopeIsNotAnArchive() {
        let legacy = Data([0x02]) + Data(repeating: 0, count: 80)
        XCTAssertFalse(VaultArchive.isArchive(legacy))
        XCTAssertThrowsError(try VaultArchive.open(legacy, passphrase: "pw")) {
            XCTAssertEqual($0 as? ArchiveError, .notAnArchive)
        }
    }

    func testNewerSchemaIsRefused() throws {
        var payload = samplePayload()
        payload.schema = VaultArchivePayload.currentSchema + 1
        let data = try VaultArchive.seal(payload, passphrase: "pw", parameters: fastParameters)
        XCTAssertThrowsError(try VaultArchive.open(data, passphrase: "pw")) {
            XCTAssertEqual($0 as? ArchiveError, .unsupportedSchema(VaultArchivePayload.currentSchema + 1))
        }
    }

    func testErrorMessagesDoNotContainSecrets() {
        let errors: [ArchiveError] = [.emptyPassphrase, .notAnArchive, .corrupted, .unsafeParameters,
                                      .wrongPassphraseOrTampered, .unsupportedSchema(9)]
        for error in errors {
            XCTAssertFalse((error.errorDescription ?? "").contains("dev-1"))
        }
    }
}

final class VaultArchiveVaultTests: XCTestCase {
    private func makeVault() throws -> Vault {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let store = try VaultStore(path: directory.appendingPathComponent("vault.db").path)
        return Vault(store: store, key: VaultCrypto.generateKey())
    }

    private func populate(_ vault: Vault) throws {
        let app = try vault.addProject(name: "app", path: "/tmp/app")
        _ = try vault.addEnvironment(name: "prod", projectId: app.id, color: "red")
        _ = try vault.add(name: "API_KEY", value: "dev-key", projectId: app.id, environmentName: "Default")
        _ = try vault.add(name: "API_KEY", value: "prod-key", projectId: app.id, environmentName: "prod")
        _ = try vault.add(name: "OPEN", value: "o", projectId: app.id, environmentName: "Default")
        _ = try vault.add(name: "LOCKED", value: "l", projectId: app.id, environmentName: "Default")
        try vault.setActiveEnvironment(name: "prod", projectId: app.id)

        let other = try vault.addProject(name: "other")
        _ = try vault.add(name: "TOKEN", value: "t", projectId: other.id, environmentName: "Default")
    }

    func testExportSummaryCountsEverySecret() throws {
        let vault = try makeVault()
        try populate(vault)

        let result = try vault.exportArchive(passphrase: "pw")
        // A fresh vault already holds the migration-seeded "Default" project and its environment.
        XCTAssertEqual(result.summary.projectCount, 3)
        XCTAssertEqual(result.summary.environmentCount, 4)
        XCTAssertEqual(result.summary.secretCount, 4)

        let payload = try VaultArchive.open(result.data, passphrase: "pw")
        let names = payload.projects.flatMap { $0.secrets.map(\.name) }
        XCTAssertTrue(names.contains("LOCKED"))
        XCTAssertNil(result.data.range(of: Data("prod-key".utf8)))
    }

    func testExportEnvFileRendersEnvironment() throws {
        let vault = try makeVault()
        try populate(vault)
        let app = try XCTUnwrap(try vault.project(name: "app"))

        let result = try vault.exportEnvFile(projectId: app.id, environmentName: "Default")
        XCTAssertEqual(result.count, 3)
        let text = String(decoding: result.data, as: UTF8.self)
        XCTAssertTrue(text.contains("API_KEY=\"dev-key\""))
        XCTAssertTrue(text.contains("LOCKED=\"l\""))
        XCTAssertFalse(text.contains("prod-key"))
        XCTAssertEqual(EnvFileFormat.parse(text).count, 3)
    }

    func testExportTextFileRendersPlainLinesThatReadBack() throws {
        let vault = try makeVault()
        try populate(vault)
        let app = try XCTUnwrap(try vault.project(name: "app"))

        let result = try vault.exportEnvFile(projectId: app.id, environmentName: "Default", format: .txt)
        XCTAssertEqual(result.count, 3)
        let text = String(decoding: result.data, as: UTF8.self)
        XCTAssertTrue(text.contains("API_KEY=dev-key\n"), "plain values are written without quotes")
        XCTAssertEqual(EnvFileFormat.parseLoose(text).count, 3)
    }

    func testExportProjectTextFileHasOneSectionPerEnvironment() throws {
        let vault = try makeVault()
        try populate(vault)
        let app = try XCTUnwrap(try vault.project(name: "app"))

        let result = try vault.exportProjectTextFile(projectId: app.id)
        XCTAssertEqual(result.environmentCount, 2)
        XCTAssertEqual(result.count, 4)
        let text = String(decoding: result.data, as: UTF8.self)
        XCTAssertTrue(text.contains("# [Default]\n"))
        XCTAssertTrue(text.contains("# [prod]\n"))
        XCTAssertTrue(text.contains("API_KEY=dev-key"))
        XCTAssertTrue(text.contains("API_KEY=prod-key"))
        XCTAssertEqual(EnvFileFormat.parseLoose(text).count, 4, "comment headers are skipped on re-import")
    }

    func testExportEnvFileOfEmptyEnvironmentIsEmpty() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "empty")
        let result = try vault.exportEnvFile(projectId: project.id)
        XCTAssertEqual(result.count, 0)
        XCTAssertTrue(result.data.isEmpty)
    }

    func testFullRoundTripIntoEmptyVault() throws {
        let source = try makeVault()
        try populate(source)
        let archive = try source.exportArchive(passphrase: "pw").data

        let target = try makeVault()
        let payload = try VaultArchive.open(archive, passphrase: "pw")
        let summary = try target.importArchive(payload)

        XCTAssertEqual(summary.projectsCreated, 2)
        XCTAssertEqual(summary.added, 5)
        XCTAssertTrue(summary.failedNames.isEmpty)

        let app = try XCTUnwrap(try target.project(name: "app"))
        XCTAssertEqual(app.path, "/tmp/app")
        XCTAssertEqual(app.activeEnvironment, "prod")
        XCTAssertEqual(try target.list(projectId: app.id, environmentName: "prod").map(\.value), ["prod-key"])
        let defaults = try target.list(projectId: app.id, environmentName: "Default")
        XCTAssertEqual(defaults.first(where: { $0.name == "OPEN" })?.value, "o")
        XCTAssertEqual(defaults.first(where: { $0.name == "LOCKED" })?.value, "l")
    }

    func testImportNeverOverwritesWithoutExplicitFlag() throws {
        let source = try makeVault()
        try populate(source)
        let payload = try VaultArchive.open(try source.exportArchive(passphrase: "pw").data, passphrase: "pw")

        let target = try makeVault()
        let project = try target.addProject(name: "app")
        _ = try target.add(name: "API_KEY", value: "keep-me", projectId: project.id, environmentName: "Default")

        let kept = try target.importArchive(payload)
        XCTAssertEqual(kept.skipped, 1)
        XCTAssertEqual(try target.list(projectId: project.id, environmentName: "Default")
            .first(where: { $0.name == "API_KEY" })?.value, "keep-me")

        let replaced = try target.importArchive(payload, overwrite: true)
        // API_KEY (Default + prod), OPEN, LOCKED and TOKEN exist after the first import.
        XCTAssertEqual(replaced.updated, 5)
        XCTAssertEqual(try target.list(projectId: project.id, environmentName: "Default")
            .first(where: { $0.name == "API_KEY" })?.value, "dev-key")
    }

    func testInvalidNamesAreReportedNotFatal() throws {
        let payload = VaultArchivePayload(createdAt: "now", projects: [
            ArchiveProject(name: "p", environments: [ArchiveEnvironment(name: "Default")], secrets: [
                ArchiveSecret(name: "bad name; rm -rf", category: "other",
                              values: [ArchiveValue(environment: "Default", value: "x")]),
                ArchiveSecret(name: "GOOD", category: "other",
                              values: [ArchiveValue(environment: "Default", value: "y")]),
            ]),
        ])
        let vault = try makeVault()
        let summary = try vault.importArchive(payload)
        XCTAssertEqual(summary.failedNames, ["p/bad name; rm -rf"])
        XCTAssertEqual(summary.added, 1)
    }
}
