import XCTest
@testable import LokaliteCore

final class EnvironmentSwitchingTests: XCTestCase {
    private func makeVault() throws -> Vault {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let store = try VaultStore(path: directory.appendingPathComponent("vault.db").path)
        return Vault(store: store, key: VaultCrypto.generateKey())
    }

    /// A project "App" with a Default (active) and a staging environment, and a
    /// secret "DB" whose value differs per environment.
    private func makeProjectWithTwoEnvironments(_ vault: Vault) throws -> Project {
        let project = try vault.addProject(name: "App", path: nil)
        _ = try vault.addEnvironment(name: "staging", projectId: project.id)
        _ = try vault.add(name: "DB", value: "dev-val", projectId: project.id, environmentName: nil)
        _ = try vault.set(name: "DB", value: "stg-val", projectId: project.id, environmentName: "staging")
        return project
    }

    func testActiveEnvironmentDecidesWhichValueIsResolved() throws {
        let vault = try makeVault()
        let project = try makeProjectWithTwoEnvironments(vault)
        let workspace = SecretWorkspace(vault: vault)

        let before = try workspace.get(name: "DB", context: try workspace.resolveContext(projectName: "App"))
        XCTAssertEqual(before.value, "dev-val")

        try vault.setActiveEnvironment(name: "staging", projectId: project.id)
        XCTAssertEqual(try vault.listProjects().first?.activeEnvironment, "staging")

        let after = try workspace.get(name: "DB", context: try workspace.resolveContext(projectName: "App"))
        XCTAssertEqual(after.value, "stg-val")
    }

    func testReadingAnotherEnvironmentDoesNotChangeTheActiveOne() throws {
        let vault = try makeVault()
        let project = try makeProjectWithTwoEnvironments(vault)

        let staging = try vault.get(name: "DB", projectId: project.id, environmentName: "staging")
        XCTAssertEqual(staging.value, "stg-val")
        XCTAssertEqual(try vault.listProjects().first?.activeEnvironment, "Default")
    }

    func testSetActiveEnvironmentPostsSyncNotification() throws {
        let vault = try makeVault()
        let project = try makeProjectWithTwoEnvironments(vault)

        let expectation = XCTNSNotificationExpectation(name: .lokaliteActiveEnvironmentDidChange)
        try vault.setActiveEnvironment(name: "staging", projectId: project.id)
        wait(for: [expectation], timeout: 2.0)
    }
}
