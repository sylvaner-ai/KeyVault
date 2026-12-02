import XCTest
@testable import KeyVaultCore

final class StandardEnvironmentTests: XCTestCase {
    func testDevMarkersPickDev() {
        for name in ["STRIPE_SANDBOX_KEY", "DEV_DATABASE_URL", "API_TEST_TOKEN", "LOCAL_SECRET",
                     "STAGING_URL", "DEBUG_KEY", "DEMO_PASSWORD", "stripe_sandbox_key"] {
            XCTAssertEqual(StandardEnvironment.guess(forSecretNamed: name), "Dev", name)
        }
    }

    func testOtherNamesPickProd() {
        for name in ["GEMINI_API_KEY", "STRIPE_LIVE_KEY", "OPENAI_API_KEY", "DATABASE_URL"] {
            XCTAssertEqual(StandardEnvironment.guess(forSecretNamed: name), "Prod", name)
        }
    }

    func testGroupKeepsOrderAndSkipsEmptyEnvironments() {
        let pairs = [("A_KEY", "1"), ("B_SANDBOX", "2"), ("C_KEY", "3")]
        let groups = StandardEnvironment.group(pairs)
        XCTAssertEqual(groups.map(\.environment), ["Dev", "Prod"])
        XCTAssertEqual(groups[0].pairs.map(\.name), ["B_SANDBOX"])
        XCTAssertEqual(groups[1].pairs.map(\.name), ["A_KEY", "C_KEY"])
        XCTAssertEqual(StandardEnvironment.group([("A_KEY", "1")]).map(\.environment), ["Prod"])
    }

    func testNewProjectHasDevAndProd() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "app")
        XCTAssertEqual(try vault.listEnvironments(projectId: project.id).map(\.name), ["Dev", "Prod"])
        XCTAssertEqual(project.activeEnvironment, "Prod")
    }

    func testImportAutoAssigningSplitsByName() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "app")
        let pairs = [("STRIPE_SANDBOX_KEY", "t"), ("STRIPE_LIVE_KEY", "l")]

        let plan = try vault.planEnvImportAutoAssigning(pairs: pairs, projectId: project.id)
        XCTAssertEqual(Set(plan.items.map(\.environment)), ["Dev", "Prod"])

        let summary = try vault.importEnvAutoAssigning(pairs: pairs, projectId: project.id)
        XCTAssertEqual(summary, ImportSummary(added: 2, updated: 0, skipped: 0))
        XCTAssertEqual(try vault.list(projectId: project.id, environmentName: "Dev").map(\.name),
                       ["STRIPE_SANDBOX_KEY"])
        XCTAssertEqual(try vault.list(projectId: project.id, environmentName: "Prod").map(\.name),
                       ["STRIPE_LIVE_KEY"])
    }

    private func makeVault() throws -> Vault {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let store = try VaultStore(path: directory.appendingPathComponent("vault.db").path)
        return Vault(store: store, key: VaultCrypto.generateKey())
    }
}
