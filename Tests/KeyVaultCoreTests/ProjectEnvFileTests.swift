import XCTest
@testable import KeyVaultCore

/// Export et import d'un projet en `.env`, suppressions groupées.
final class ProjectEnvFileTests: XCTestCase {
    private func makeVault() throws -> Vault {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let store = try VaultStore(path: directory.appendingPathComponent("vault.db").path)
        return Vault(store: store, key: VaultCrypto.generateKey())
    }

    func testExportWritesOneSectionPerEnvironmentThatHoldsSecrets() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "shop")
        _ = try vault.add(name: "API_KEY", value: "prod-1", projectId: project.id, environmentName: "Prod")
        _ = try vault.add(name: "API_KEY", value: "dev-1", projectId: project.id, environmentName: "Dev")
        _ = try vault.add(name: "ONLY_PROD", value: "p", projectId: project.id, environmentName: "Prod")

        let result = try vault.exportProjectEnvFile(projectId: project.id)
        XCTAssertEqual(result.count, 3)
        XCTAssertEqual(result.environmentCount, 2)
        let text = String(decoding: result.data, as: UTF8.self)
        XCTAssertLessThan(try XCTUnwrap(text.range(of: "# [Dev]")).lowerBound,
                          try XCTUnwrap(text.range(of: "# [Prod]")).lowerBound)
    }

    func testExportOfAnEmptyProjectIsEmpty() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "vide")
        let result = try vault.exportProjectEnvFile(projectId: project.id)
        XCTAssertEqual(result.count, 0)
        XCTAssertTrue(result.data.isEmpty)
    }

    func testExportThenImportRestoresBothEnvironments() throws {
        let source = try makeVault()
        let shop = try source.addProject(name: "shop")
        _ = try source.add(name: "API_KEY", value: "prod \"1\"", projectId: shop.id, environmentName: "Prod")
        _ = try source.add(name: "API_KEY", value: "dev-1", projectId: shop.id, environmentName: "Dev")
        let text = String(decoding: try source.exportProjectEnvFile(projectId: shop.id).data, as: UTF8.self)

        let target = try makeVault()
        let sections = EnvFileFormat.parseSections(text)
        let result = try target.importEnvProject(name: "shop", sections: sections)
        XCTAssertTrue(result.created)
        XCTAssertEqual(result.summary.added, 2)
        XCTAssertEqual(try target.get(name: "API_KEY", projectId: result.project.id, environmentName: "Prod").value, "prod \"1\"")
        XCTAssertEqual(try target.get(name: "API_KEY", projectId: result.project.id, environmentName: "Dev").value, "dev-1")
    }

    func testImportWithoutSectionsPlacesNamesByTheirWords() throws {
        let vault = try makeVault()
        let sections = EnvFileFormat.parseSections("STRIPE_KEY=live\nSTRIPE_SANDBOX_KEY=test\n")
        let result = try vault.importEnvProject(name: "app", sections: sections)
        XCTAssertEqual(try vault.listSummaries(projectId: result.project.id, environmentName: "Prod").map(\.name), ["STRIPE_KEY"])
        XCTAssertEqual(try vault.listSummaries(projectId: result.project.id, environmentName: "Dev").map(\.name), ["STRIPE_SANDBOX_KEY"])
    }

    func testPlanTellsNewFromExistingAndConflicts() throws {
        let vault = try makeVault()
        let sections = EnvFileFormat.parseSections("A_KEY=1\nB_KEY=2\n")

        let fresh = try vault.planEnvProjectImport(name: "app", sections: sections)
        XCTAssertFalse(fresh.projectExists)
        XCTAssertEqual(fresh.plan.newCount, 2)
        XCTAssertNil(try vault.project(name: "app"), "a plan writes nothing")

        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "A_KEY", value: "1", projectId: project.id, environmentName: "Prod")
        _ = try vault.add(name: "B_KEY", value: "other", projectId: project.id, environmentName: "Prod")
        let existing = try vault.planEnvProjectImport(name: "app", sections: sections)
        XCTAssertTrue(existing.projectExists)
        XCTAssertEqual(existing.plan.unchangedCount, 1)
        XCTAssertEqual(existing.plan.conflicts.map(\.name), ["B_KEY"])
    }

    func testImportKeepsDifferentValuesUnlessAsked() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "A_KEY", value: "old", projectId: project.id, environmentName: "Prod")
        let sections = EnvFileFormat.parseSections("A_KEY=new\n")

        let kept = try vault.importEnvProject(name: "app", sections: sections)
        XCTAssertFalse(kept.created)
        XCTAssertEqual(kept.summary.skipped, 1)
        XCTAssertEqual(try vault.get(name: "A_KEY", projectId: project.id, environmentName: "Prod").value, "old")

        let replaced = try vault.importEnvProject(name: "app", sections: sections, overwriteNames: ["A_KEY"])
        XCTAssertEqual(replaced.summary.updated, 1)
        XCTAssertEqual(try vault.get(name: "A_KEY", projectId: project.id, environmentName: "Prod").value, "new")
    }

    func testDeleteSeveralSecretsAtOnce() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "app")
        for name in ["A_KEY", "B_KEY", "C_KEY"] {
            _ = try vault.add(name: name, value: "v", projectId: project.id, environmentName: "Prod")
        }
        try vault.deleteSecrets(names: ["A_KEY", "C_KEY"], projectId: project.id)
        XCTAssertEqual(try vault.listSummaries(projectId: project.id, environmentName: "Prod").map(\.name), ["B_KEY"])
    }

    func testDeleteSeveralSecretsIsAllOrNothing() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "A_KEY", value: "v", projectId: project.id, environmentName: "Prod")
        XCTAssertThrowsError(try vault.deleteSecrets(names: ["A_KEY", "MISSING"], projectId: project.id))
        XCTAssertEqual(try vault.listSummaries(projectId: project.id, environmentName: "Prod").map(\.name), ["A_KEY"])
    }

    func testDeleteSeveralProjectsAtOnce() throws {
        let vault = try makeVault()
        let keep = try vault.addProject(name: "keep")
        let one = try vault.addProject(name: "one")
        let two = try vault.addProject(name: "two")
        _ = try vault.add(name: "A_KEY", value: "v", projectId: one.id, environmentName: "Prod")

        try vault.deleteProjectsIncludingContents(ids: [one.id, two.id])
        let remaining = Set(try vault.listProjects().map(\.id))
        XCTAssertTrue(remaining.contains(keep.id))
        XCTAssertFalse(remaining.contains(one.id) || remaining.contains(two.id))
    }
}
