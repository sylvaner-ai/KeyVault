import XCTest
@testable import LokaliteCore

final class ImportPlanTests: XCTestCase {
    private func makeVault() throws -> Vault {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let store = try VaultStore(path: directory.appendingPathComponent("vault.db").path)
        return Vault(store: store, key: VaultCrypto.generateKey())
    }

    private func seededProject(_ vault: Vault) throws -> Project {
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "SAME", value: "1", projectId: project.id, environmentName: "Default")
        _ = try vault.add(name: "DIFF", value: "old", projectId: project.id, environmentName: "Default")
        _ = try vault.add(name: "DIFF2", value: "old2", projectId: project.id, environmentName: "Default")
        return project
    }

    private let pairs: [(name: String, value: String)] = [
        ("SAME", "1"), ("DIFF", "new"), ("DIFF2", "new2"), ("FRESH", "f"),
    ]

    func testEnvPlanClassifiesNewUnchangedAndConflict() throws {
        let vault = try makeVault()
        let project = try seededProject(vault)

        let plan = try vault.planEnvImport(pairs: pairs, projectId: project.id, environmentName: "Default")
        let byName = Dictionary(uniqueKeysWithValues: plan.items.map { ($0.name, $0.status) })
        XCTAssertEqual(byName["SAME"], .unchanged)
        XCTAssertEqual(byName["DIFF"], .conflict)
        XCTAssertEqual(byName["FRESH"], .new)
        XCTAssertEqual(plan.newCount, 1)
        XCTAssertEqual(plan.unchangedCount, 1)
        XCTAssertEqual(plan.conflictCount, 2)
    }

    func testPlanWritesNothing() throws {
        let vault = try makeVault()
        let project = try seededProject(vault)
        _ = try vault.planEnvImport(pairs: pairs, projectId: project.id, environmentName: "Default")

        let values = try vault.list(projectId: project.id, environmentName: "Default")
        XCTAssertEqual(Set(values.map(\.name)), ["SAME", "DIFF", "DIFF2"])
        XCTAssertEqual(values.first(where: { $0.name == "DIFF" })?.value, "old")
    }

    func testPlanItemsNeverContainValues() throws {
        let vault = try makeVault()
        let project = try seededProject(vault)
        let plan = try vault.planEnvImport(pairs: pairs, projectId: project.id, environmentName: "Default")
        let description = String(describing: plan)
        XCTAssertFalse(description.contains("new2"))
        XCTAssertFalse(description.contains("old2"))
    }

    func testEnvImportOverwritesOnlyChosenNames() throws {
        let vault = try makeVault()
        let project = try seededProject(vault)

        let summary = try vault.importEnv(pairs: pairs, projectId: project.id,
                                          environmentName: "Default", overwriteNames: ["DIFF"])
        XCTAssertEqual(summary, ImportSummary(added: 1, updated: 1, skipped: 2))

        let values = Dictionary(uniqueKeysWithValues:
            try vault.list(projectId: project.id, environmentName: "Default").map { ($0.name, $0.value) })
        XCTAssertEqual(values["DIFF"], "new")
        XCTAssertEqual(values["DIFF2"], "old2", "unchosen conflicts keep their value")
        XCTAssertEqual(values["FRESH"], "f")
    }

    func testEnvImportWithEmptyChoiceChangesNoExistingValue() throws {
        let vault = try makeVault()
        let project = try seededProject(vault)
        let summary = try vault.importEnv(pairs: pairs, projectId: project.id,
                                          environmentName: "Default", overwriteNames: [])
        XCTAssertEqual(summary.updated, 0)
        XCTAssertEqual(try vault.list(projectId: project.id, environmentName: "Default")
            .first(where: { $0.name == "DIFF" })?.value, "old")
    }

    func testArchivePlanAndSelectiveRestore() throws {
        let vault = try makeVault()
        let project = try seededProject(vault)
        let payload = VaultArchivePayload(createdAt: "now", projects: [
            ArchiveProject(name: "app", environments: [ArchiveEnvironment(name: "Default"),
                                                        ArchiveEnvironment(name: "prod")], secrets: [
                ArchiveSecret(name: "SAME", category: "other", agentAccess: "allowed",
                              values: [ArchiveValue(environment: "Default", value: "1")]),
                ArchiveSecret(name: "DIFF", category: "other", agentAccess: "allowed",
                              values: [ArchiveValue(environment: "Default", value: "new"),
                                       ArchiveValue(environment: "prod", value: "p")]),
                ArchiveSecret(name: "DIFF2", category: "other", agentAccess: "allowed",
                              values: [ArchiveValue(environment: "Default", value: "new2")]),
            ]),
            ArchiveProject(name: "brand-new", environments: [ArchiveEnvironment(name: "Default")], secrets: [
                ArchiveSecret(name: "X", category: "other", agentAccess: "allowed",
                              values: [ArchiveValue(environment: "Default", value: "x")]),
            ]),
        ])

        let plan = try vault.planArchiveImport(payload)
        XCTAssertEqual(plan.unchangedCount, 1)
        XCTAssertEqual(plan.conflictCount, 2)
        XCTAssertEqual(plan.newCount, 2) // DIFF in the missing "prod" environment, and brand-new/X

        let chosen = ImportItemKey.make(project: "app", environment: "Default", name: "DIFF")
        XCTAssertTrue(plan.conflictKeys.contains(chosen))

        let summary = try vault.importArchive(payload, overwriteKeys: [chosen])
        XCTAssertEqual(summary.updated, 1)
        let values = Dictionary(uniqueKeysWithValues:
            try vault.list(projectId: project.id, environmentName: "Default").map { ($0.name, $0.value) })
        XCTAssertEqual(values["DIFF"], "new")
        XCTAssertEqual(values["DIFF2"], "old2")
    }
}
