import XCTest
@testable import KeyVaultCore

final class ActivityLogTests: XCTestCase {
    private func makeVault() throws -> Vault {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let store = try VaultStore(path: directory.appendingPathComponent("vault.db").path)
        return Vault(store: store, key: VaultCrypto.generateKey())
    }

    func testLogAccessPersistsAction() throws {
        let vault = try makeVault()
        vault.logAccess(secretName: "K", projectName: "App", environmentName: "prod", source: .app)
        vault.logAccess(secretName: "K", projectName: "App", environmentName: "prod", source: .app, action: .created)

        let entries = try vault.listActivity()
        XCTAssertEqual(entries.count, 2)
        XCTAssertEqual(Set(entries.map(\.action)), [.read, .created])
        XCTAssertTrue(entries.allSatisfy { $0.source == .app })
    }

    func testWorkspaceLogsWriteActions() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "App", path: nil)
        let workspace = SecretWorkspace(vault: vault)
        let ctx = SecretWorkspaceContext(project: project, environmentName: nil)

        _ = try workspace.add(name: "K", value: "v1", context: ctx, accessSource: .app)
        _ = try workspace.set(name: "K", value: "v2", context: ctx, accessSource: .app)
        try workspace.delete(name: "K", context: ctx, accessSource: .app)

        let actions = try vault.listActivity().map(\.action)
        XCTAssertEqual(Set(actions), [.created, .updated, .deleted])
    }

    func testWorkspaceWritesAreNotLoggedWithoutAccessSource() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "App", path: nil)
        let workspace = SecretWorkspace(vault: vault)
        let ctx = SecretWorkspaceContext(project: project, environmentName: nil)

        _ = try workspace.add(name: "K", value: "v1", context: ctx)

        XCTAssertTrue(try vault.listActivity().isEmpty, "no source → no audit entry")
    }

    func testListActivityFiltersByProjectAndAction() throws {
        let vault = try makeVault()
        vault.logAccess(secretName: "A", projectName: "App", environmentName: "prod", source: .app, action: .read)
        vault.logAccess(secretName: "B", projectName: "App", environmentName: "prod", source: .app, action: .deleted)
        vault.logAccess(secretName: "C", projectName: "Site", environmentName: "dev", source: .app, action: .created)

        let byProject = try vault.listActivity(filter: ActivityFilter(projectName: "App"))
        XCTAssertEqual(Set(byProject.map(\.secretName)), ["A", "B"])

        let byAction = try vault.listActivity(filter: ActivityFilter(action: .created))
        XCTAssertEqual(byAction.map(\.secretName), ["C"])

        // Filters combine, and a contradictory combination yields nothing.
        XCTAssertTrue(try vault.listActivity(filter: ActivityFilter(projectName: "Site", action: .read)).isEmpty)
    }

    func testListActivitySearchMatchesSecretAndEnvironment() throws {
        let vault = try makeVault()
        vault.logAccess(secretName: "STRIPE_KEY", projectName: "App", environmentName: "prod", source: .app)
        vault.logAccess(secretName: "DB_URL", projectName: "App", environmentName: "staging", source: .app)

        XCTAssertEqual(try vault.listActivity(filter: ActivityFilter(search: "stripe")).map(\.secretName), ["STRIPE_KEY"])
        XCTAssertEqual(try vault.listActivity(filter: ActivityFilter(search: "staging")).map(\.secretName), ["DB_URL"])
        XCTAssertEqual(try vault.listActivity(filter: ActivityFilter(search: "   ")).count, 2, "a blank search is not a filter")
    }
}
