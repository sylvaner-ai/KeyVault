import XCTest
@testable import KeyVaultCore

final class SecretSearchTests: XCTestCase {
    private func makeVault(locked: Bool = false) throws -> Vault {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let store = try VaultStore(path: directory.appendingPathComponent("vault.db").path)
        return Vault(store: store, key: locked ? nil : VaultCrypto.generateKey())
    }

    private func populate(_ vault: Vault) throws {
        let shop = try vault.addProject(name: "shop")
        _ = try vault.addEnvironment(name: "staging", projectId: shop.id)
        _ = try vault.add(name: "STRIPE_KEY", value: "sk-live-123", description: "Payments",
                          projectId: shop.id, environmentName: "Default")
        _ = try vault.add(name: "STRIPE_KEY", value: "sk-test-456", projectId: shop.id, environmentName: "staging")
        let blog = try vault.addProject(name: "blog")
        _ = try vault.add(name: "DB_URL", value: "postgres://secret-host", projectId: blog.id, environmentName: "Default")
    }

    func testMatchesNameProjectEnvironmentAndDescription() throws {
        let vault = try makeVault()
        try populate(vault)

        XCTAssertEqual(try vault.searchSecrets(query: "stripe").map(\.name), ["STRIPE_KEY"])
        XCTAssertEqual(try vault.searchSecrets(query: "blog").map(\.name), ["DB_URL"])
        XCTAssertEqual(try vault.searchSecrets(query: "staging").map(\.name), ["STRIPE_KEY"])
        XCTAssertEqual(try vault.searchSecrets(query: "payments").map(\.projectName), ["shop"])
    }

    func testEveryWordMustMatchAndCaseIsIgnored() throws {
        let vault = try makeVault()
        try populate(vault)
        XCTAssertEqual(try vault.searchSecrets(query: "SHOP stripe").count, 1)
        XCTAssertTrue(try vault.searchSecrets(query: "blog stripe").isEmpty)
        XCTAssertTrue(try vault.searchSecrets(query: "   ").isEmpty)
    }

    func testHitListsEnvironmentsAndNeverTheValue() throws {
        let vault = try makeVault()
        try populate(vault)
        let hit = try XCTUnwrap(try vault.searchSecrets(query: "stripe").first)
        XCTAssertEqual(hit.environments, ["Default", "staging"])
        XCTAssertFalse(String(describing: hit).contains("sk-live-123"))
    }

    func testValuesAreNotSearchable() throws {
        let vault = try makeVault()
        try populate(vault)
        XCTAssertTrue(try vault.searchSecrets(query: "postgres").isEmpty)
        XCTAssertTrue(try vault.searchSecrets(query: "sk-live").isEmpty)
    }

    func testWorksWhileLockedAndHonorsLimit() throws {
        let vault = try makeVault(locked: true)
        let project = try vault.addProject(name: "many")
        // Locked vault cannot add values; metadata search still runs on what exists.
        XCTAssertTrue(try vault.searchSecrets(query: "many").isEmpty)
        _ = project

        let unlocked = try makeVault()
        let many = try unlocked.addProject(name: "many")
        for index in 0..<5 {
            _ = try unlocked.add(name: "KEY_\(index)", value: "v", projectId: many.id, environmentName: "Default")
        }
        XCTAssertEqual(try unlocked.searchSecrets(query: "key", limit: 3).count, 3)
    }
}
