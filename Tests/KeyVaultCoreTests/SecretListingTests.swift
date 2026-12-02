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
