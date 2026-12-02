import XCTest
@testable import KeyVaultCore

final class SQLiteDatabaseTests: XCTestCase {
    private func makeDatabase() throws -> SQLiteDatabase {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let database = try SQLiteDatabase(path: directory.appendingPathComponent("test.db").path)
        try database.execute("CREATE TABLE t (id TEXT PRIMARY KEY, note TEXT, blob BLOB, n INTEGER)")
        return database
    }

    func testValuesRoundTripWithNullsBlobsAndUnicode() throws {
        let db = try makeDatabase()
        let bytes = Data([0x00, 0xFF, 0x10, 0x80])
        try db.execute("INSERT INTO t (id, note, blob, n) VALUES (?, ?, ?, ?)", ["a", "é « ✓ »", bytes, 42])
        try db.execute("INSERT INTO t (id, note, blob, n) VALUES (?, ?, ?, ?)", ["b", String?.none, Data(), 0])

        let rows = try db.query("SELECT * FROM t ORDER BY id")
        XCTAssertEqual(rows.count, 2)
        XCTAssertEqual(try rows[0].text("id"), "a")
        XCTAssertEqual(rows[0].optionalText("note"), "é « ✓ »")
        XCTAssertEqual(try rows[0].blob("blob"), bytes)
        XCTAssertEqual(rows[0].integer("n"), 42)
        XCTAssertNil(rows[1].optionalText("note"))
        XCTAssertEqual(try rows[1].blob("blob"), Data())
    }

    func testIsComparesWithNullParameters() throws {
        let db = try makeDatabase()
        try db.execute("INSERT INTO t (id, note) VALUES ('a', NULL), ('b', 'x')")
        XCTAssertEqual(try db.query("SELECT id FROM t WHERE note IS ?", [String?.none]).count, 1)
        XCTAssertEqual(try db.query("SELECT id FROM t WHERE note IS ?", [String?.some("x")]).count, 1)
    }

    func testTransactionRollsBackOnError() throws {
        let db = try makeDatabase()
        struct Boom: Error {}
        XCTAssertThrowsError(try db.transaction {
            try db.execute("INSERT INTO t (id) VALUES ('a')")
            throw Boom()
        })
        XCTAssertTrue(try db.query("SELECT * FROM t").isEmpty)
    }

    func testNestedTransactionJoinsTheOuterOne() throws {
        let db = try makeDatabase()
        try db.transaction {
            try db.execute("INSERT INTO t (id) VALUES ('a')")
            try db.transaction {
                try db.execute("INSERT INTO t (id) VALUES ('b')")
            }
        }
        XCTAssertEqual(try db.query("SELECT * FROM t").count, 2)
    }

    func testConstraintViolationThrowsDatabaseError() throws {
        let db = try makeDatabase()
        try db.execute("INSERT INTO t (id) VALUES ('a')")
        XCTAssertThrowsError(try db.execute("INSERT INTO t (id) VALUES ('a')")) { error in
            guard case VaultError.databaseError = error else {
                return XCTFail("Expected databaseError, got \(error)")
            }
        }
    }

    func testForeignKeysCascade() throws {
        let db = try makeDatabase()
        try db.execute("CREATE TABLE child (id TEXT PRIMARY KEY, parent TEXT REFERENCES t(id) ON DELETE CASCADE)")
        try db.execute("INSERT INTO t (id) VALUES ('a')")
        try db.execute("INSERT INTO child (id, parent) VALUES ('c', 'a')")
        try db.execute("DELETE FROM t WHERE id = 'a'")
        XCTAssertTrue(try db.query("SELECT * FROM child").isEmpty)
    }

    func testVaultFileIsReadableByItsOwnerOnly() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let path = directory.appendingPathComponent("vault.db").path

        _ = try VaultStore(path: path)
        let attributes = try FileManager.default.attributesOfItem(atPath: path)
        XCTAssertEqual((attributes[.posixPermissions] as? NSNumber)?.intValue, 0o600)
    }

    func testFreshStoreHasSchemaVersionAndSeed() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
        let path = directory.appendingPathComponent("vault.db").path

        let store = try VaultStore(path: path)
        XCTAssertEqual(try store.db.userVersion, VaultStore.schemaVersion)
        let project = try XCTUnwrap(store.fetchProject(name: "Default"))
        XCTAssertEqual(try store.fetchAllEnvironments(projectId: project.id).map(\.name), ["Dev", "Prod"])

        // Reopening keeps the data and does not seed twice.
        let reopened = try VaultStore(path: path)
        XCTAssertEqual(try reopened.fetchAllProjects().count, 1)
    }
}
