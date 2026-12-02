import XCTest
@testable import KeyVaultCore

final class SecretListingTests: XCTestCase {
    private func makeVault() throws -> Vault {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let store = try VaultStore(path: directory.appendingPathComponent("vault.db").path)
        return Vault(store: store, key: VaultCrypto.generateKey())
    }

    func testSummariesListNamesAndNotesOfOneEnvironmentOnly() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "B_KEY", value: "b", description: "second", projectId: project.id, environmentName: "Prod")
        _ = try vault.add(name: "A_KEY", value: "a", projectId: project.id, environmentName: "Prod")
        _ = try vault.add(name: "DEV_KEY", value: "d", projectId: project.id, environmentName: "Dev")

        let prod = try vault.listSummaries(projectId: project.id, environmentName: "Prod")
        XCTAssertEqual(prod.map(\.name), ["A_KEY", "B_KEY"])
        XCTAssertEqual(prod.last?.description, "second")
        XCTAssertEqual(try vault.listSummaries(projectId: project.id, environmentName: "Dev").map(\.name), ["DEV_KEY"])
    }

    func testListStillDecryptsInTheSameOrder() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "B_KEY", value: "bee", projectId: project.id, environmentName: "Prod")
        _ = try vault.add(name: "A_KEY", value: "ay", projectId: project.id, environmentName: "Prod")

        let secrets = try vault.list(projectId: project.id, environmentName: "Prod")
        XCTAssertEqual(secrets.map(\.name), ["A_KEY", "B_KEY"])
        XCTAssertEqual(secrets.map(\.value), ["ay", "bee"])
    }

    func testValueIsDecryptedOnDemand() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "TOKEN", value: "s3cret", projectId: project.id, environmentName: "Prod")
        XCTAssertEqual(try vault.get(name: "TOKEN", projectId: project.id, environmentName: "Prod").value, "s3cret")
    }

    func testSearchFindsSecretsInEveryProjectWithoutValues() throws {
        let vault = try makeVault()
        let shop = try vault.addProject(name: "shop", icon: "cart")
        let blog = try vault.addProject(name: "blog")
        _ = try vault.add(name: "STRIPE_KEY", value: "sk-live-123", description: "Paiements", projectId: shop.id, environmentName: "Prod")
        _ = try vault.add(name: "STRIPE_KEY", value: "sk-test-456", projectId: shop.id, environmentName: "Dev")
        _ = try vault.add(name: "DB_URL", value: "postgres://secret-host", projectId: blog.id, environmentName: "Prod")
        _ = try vault.add(name: "STRIPE_WEBHOOK", value: "whsec", projectId: blog.id, environmentName: "Prod")

        let hits = try vault.searchSecrets(query: "stripe")
        XCTAssertEqual(hits.map(\.name), ["STRIPE_WEBHOOK", "STRIPE_KEY", "STRIPE_KEY"])
        XCTAssertEqual(hits.map(\.projectName), ["blog", "shop", "shop"])
        XCTAssertEqual(Set(hits.map(\.environment)), ["Dev", "Prod"])
        XCTAssertEqual(hits.first(where: { $0.projectName == "shop" })?.projectIcon, "cart")
        XCTAssertFalse(String(describing: hits).contains("sk-live-123"))

        // One hit per environment that holds a value: STRIPE_KEY exists in Dev and Prod.
        XCTAssertEqual(try vault.searchSecrets(query: "paiements").map(\.name), ["STRIPE_KEY", "STRIPE_KEY"])
        XCTAssertEqual(try vault.searchSecrets(query: "stripe key").count, 2)
        XCTAssertTrue(try vault.searchSecrets(query: "   ").isEmpty)
        XCTAssertTrue(try vault.searchSecrets(query: "postgres").isEmpty, "values are not searchable")
    }

    func testSearchTreatsPercentAndUnderscoreAsPlainCharacters() throws {
        let vault = try makeVault()
        let project = try vault.addProject(name: "app")
        _ = try vault.add(name: "A_KEY", value: "1", projectId: project.id, environmentName: "Prod")
        _ = try vault.add(name: "AXKEY", value: "2", projectId: project.id, environmentName: "Prod")

        XCTAssertEqual(try vault.searchSecrets(query: "A_K").map(\.name), ["A_KEY"])
        XCTAssertTrue(try vault.searchSecrets(query: "%").isEmpty)
    }

    func testActivityLogKeepsOnlyTheNewestEntries() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let store = try VaultStore(path: directory.appendingPathComponent("vault.db").path)
        let formatter = ISO8601DateFormatter()

        for index in 0..<(VaultStore.activityRetention + 100) {
            let date = Date(timeIntervalSince1970: 1_700_000_000 + Double(index))
            try store.insertActivityLog(ActivityLogRecord(
                id: UUID().uuidString, secretName: "K\(index)", projectName: "App", environmentName: "Prod",
                source: "app", accessedAt: formatter.string(from: date), action: "read"))
        }

        let entries = try store.fetchActivityLogs(limit: 5000)
        XCTAssertEqual(entries.count, VaultStore.activityRetention)
        XCTAssertEqual(entries.first?.secretName, "K\(VaultStore.activityRetention + 99)")
    }
}
