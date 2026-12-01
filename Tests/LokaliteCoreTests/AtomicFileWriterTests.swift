import XCTest
@testable import LokaliteCore

final class AtomicFileWriterTests: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("atomic-writer-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    func testWritesNewFileWithOwnerOnlyPermissions() throws {
        let url = directory.appendingPathComponent("out.env")
        try AtomicFileWriter.write(Data("A=1\n".utf8), to: url)

        XCTAssertEqual(try Data(contentsOf: url), Data("A=1\n".utf8))
        let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
        XCTAssertEqual((attributes[.posixPermissions] as? NSNumber)?.intValue, 0o600)
    }

    func testReplacesExistingFileCompletely() throws {
        let url = directory.appendingPathComponent("out.env")
        try Data("old-and-much-longer-content".utf8).write(to: url)
        try AtomicFileWriter.write(Data("new".utf8), to: url)
        XCTAssertEqual(try Data(contentsOf: url), Data("new".utf8))
    }

    func testLeavesNoTemporaryFileOnSuccess() throws {
        let url = directory.appendingPathComponent("out.env")
        try AtomicFileWriter.write(Data("x".utf8), to: url)
        let names = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        XCTAssertEqual(names, ["out.env"])
    }

    func testFailsWhenDirectoryDoesNotExist() {
        let url = directory.appendingPathComponent("missing/out.env")
        XCTAssertThrowsError(try AtomicFileWriter.write(Data("x".utf8), to: url))
    }

    func testFailedRenameLeavesNoTemporaryFileAndKeepsTarget() throws {
        // Renaming a file over a non-empty directory fails.
        let target = directory.appendingPathComponent("target")
        try FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
        try Data("keep".utf8).write(to: target.appendingPathComponent("inner"))

        XCTAssertThrowsError(try AtomicFileWriter.write(Data("secret".utf8), to: target))

        let names = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        XCTAssertEqual(names, ["target"])
        XCTAssertEqual(try Data(contentsOf: target.appendingPathComponent("inner")), Data("keep".utf8))
    }

    func testErrorMessageDoesNotContainData() {
        let url = directory.appendingPathComponent("missing/out.env")
        do {
            try AtomicFileWriter.write(Data("TOP-SECRET-VALUE".utf8), to: url)
            XCTFail("Expected failure")
        } catch {
            XCTAssertFalse(error.localizedDescription.contains("TOP-SECRET-VALUE"))
        }
    }
}
