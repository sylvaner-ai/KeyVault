import XCTest
@testable import KeyVaultCore

/// `.txt` / `.md` import and `.txt` export.
final class TextImportExportTests: XCTestCase {
    private func dictionary(_ pairs: [(name: String, value: String)]) -> [String: String] {
        Dictionary(pairs.map { ($0.name, $0.value) }, uniquingKeysWith: { _, last in last })
    }

    // MARK: Import

    func testPlainTextKeyValueLines() {
        let text = """
        API_KEY=abc123
        DB_URL = postgres://user:pw@host/db
        TOKEN: ghp_xyz
        """
        XCTAssertEqual(dictionary(EnvFileFormat.parseLoose(text)),
                       ["API_KEY": "abc123", "DB_URL": "postgres://user:pw@host/db", "TOKEN": "ghp_xyz"])
    }

    func testMarkdownListsHeadingsAndCodeFences() {
        let text = """
        # My keys

        Some intro text without a key.

        - `STRIPE_KEY`: sk_live_1
        * **GITHUB_TOKEN**: ghp_2
        1. SENDGRID=SG.3

        ```
        export AWS_SECRET=aws4
        ```
        """
        XCTAssertEqual(dictionary(EnvFileFormat.parseLoose(text)),
                       ["STRIPE_KEY": "sk_live_1", "GITHUB_TOKEN": "ghp_2",
                        "SENDGRID": "SG.3", "AWS_SECRET": "aws4"])
    }

    func testMarkdownTableSkipsHeaderAndSeparator() {
        let text = """
        | Name | Value |
        | --- | --- |
        | `API_KEY` | `abc` |
        | DB_PASSWORD | s3cret |
        """
        XCTAssertEqual(dictionary(EnvFileFormat.parseLoose(text)),
                       ["API_KEY": "abc", "DB_PASSWORD": "s3cret"])
    }

    func testProseAndUrlsAreNotTakenForKeys() {
        let text = """
        See https://example.com/docs for details.
        two words: nope
        EMPTY=
        """
        XCTAssertTrue(EnvFileFormat.parseLoose(text).isEmpty)
    }

    func testFileExtensionPicksTheParser() {
        let text = "- KEY: value\n"
        XCTAssertEqual(EnvFileFormat.parse(content: text, fileExtension: "md").count, 1)
        XCTAssertEqual(EnvFileFormat.parse(content: text, fileExtension: "TXT").count, 1)
        XCTAssertEqual(EnvFileFormat.parse(content: text, fileExtension: "env").count, 0,
                       "a .env file keeps the strict parser")
        XCTAssertEqual(EnvFileFormat.parse(content: "KEY=value\n", fileExtension: "env").count, 1)
    }

    // MARK: Export

    func testPlainTextExportReadsBackIdentically() {
        let tricky: [(name: String, value: String)] = [
            (name: "PLAIN", value: "abc123"),
            (name: "URL", value: "postgres://u:p@h/db?x=1"),
            (name: "SPACED", value: "two words"),
            (name: "HASH", value: "a#b"),
            (name: "QUOTED", value: #"say "hi""#),
            (name: "BACKSLASH", value: #"C:\temp"#),
            (name: "MULTI", value: "line1\nline2"),
            (name: "STARTS_QUOTE", value: "'x"),
        ]
        let text = EnvFileFormat.renderPlain(tricky)
        XCTAssertTrue(text.contains("PLAIN=abc123\n"))
        XCTAssertEqual(dictionary(EnvFileFormat.parseLoose(text)), dictionary(tricky))
        XCTAssertEqual(dictionary(EnvFileFormat.parse(text)), dictionary(tricky))
    }

    func testPlainTextExportOfNothingIsEmpty() {
        XCTAssertEqual(EnvFileFormat.renderPlain([]), "")
    }

    // MARK: Tous les projets

    func testVaultTextRoundTripsProjectsEnvironmentsAndTrickyValues() {
        let payload = VaultArchivePayload(createdAt: "2026-01-01T00:00:00Z", projects: [
            ArchiveProject(name: "App A", environments: [ArchiveEnvironment(name: "Dev"), ArchiveEnvironment(name: "Prod")], secrets: [
                ArchiveSecret(name: "API_KEY", values: [
                    ArchiveValue(environment: "Dev", value: "dev-1"),
                    ArchiveValue(environment: "Prod", value: "prod 1 \"x\"")]),
                ArchiveSecret(name: "MULTI", values: [ArchiveValue(environment: "Prod", value: "a\nb")]),
            ]),
            ArchiveProject(name: "B", environments: [ArchiveEnvironment(name: "Prod")], secrets: [
                ArchiveSecret(name: "TOKEN", values: [ArchiveValue(environment: "Prod", value: "t")]),
            ]),
        ])
        let parsed = EnvFileFormat.parseVault(EnvFileFormat.renderVault(payload))
        XCTAssertEqual(parsed.projects.map(\.name), ["App A", "B"])
        let first = parsed.projects[0]
        XCTAssertEqual(first.secrets.first { $0.name == "API_KEY" }?.values.sorted { $0.environment < $1.environment },
                       [ArchiveValue(environment: "Dev", value: "dev-1"),
                        ArchiveValue(environment: "Prod", value: "prod 1 \"x\"")])
        XCTAssertEqual(first.secrets.first { $0.name == "MULTI" }?.values.first?.value, "a\nb")
        XCTAssertEqual(parsed.projects[1].secrets.first?.values.first?.value, "t")
    }

    func testVaultTextWithoutHeadersHoldsNoProject() {
        XCTAssertTrue(EnvFileFormat.parseVault("API_KEY=abc\n").projects.isEmpty)
    }

    // MARK: Un projet en .env

    func testProjectEnvRoundTripsEnvironmentsAndTrickyValues() {
        let text = EnvFileFormat.renderProjectEnv([
            (environment: "Dev", pairs: [(name: "API_KEY", value: "dev 1")]),
            (environment: "Prod", pairs: [(name: "API_KEY", value: "prod \"2\""),
                                          (name: "MULTI", value: "a\nb")]),
            (environment: "Empty", pairs: []),
        ])
        XCTAssertTrue(text.contains("# [Dev]\nAPI_KEY=\"dev 1\"\n"))
        XCTAssertFalse(text.contains("Empty"))

        let sections = EnvFileFormat.parseSections(text)
        XCTAssertEqual(sections.map { $0.environment }, ["Dev", "Prod"])
        XCTAssertEqual(dictionary(sections[0].pairs), ["API_KEY": "dev 1"])
        XCTAssertEqual(dictionary(sections[1].pairs), ["API_KEY": "prod \"2\"", "MULTI": "a\nb"])
    }

    func testParseSectionsKeepsLinesWithoutAKnownEnvironmentUnassigned() {
        let text = """
        FIRST=1
        # [dev]
        SECOND=2
        # [Staging]
        THIRD=3
        """
        let sections = EnvFileFormat.parseSections(text)
        XCTAssertEqual(sections.map { $0.environment }, [nil, "Dev", nil])
        XCTAssertEqual(sections.map { $0.pairs.map(\.name) }, [["FIRST"], ["SECOND"], ["THIRD"]])
    }

    func testPlainEnvFileIsOneUnassignedSection() {
        let sections = EnvFileFormat.parseSections("A=1\nB=2\n")
        XCTAssertEqual(sections.count, 1)
        XCTAssertNil(sections[0].environment)
        XCTAssertTrue(EnvFileFormat.parseSections("# nothing\n").isEmpty)
    }

    func testProjectNameComesFromTheFileOrItsFolder() {
        func name(_ path: String) -> String { EnvFileFormat.projectName(forFileAt: URL(fileURLWithPath: path)) }
        XCTAssertEqual(name("/tmp/mon-projet.env"), "mon-projet")
        XCTAssertEqual(name("/tmp/shop/.env"), "shop")
        XCTAssertEqual(name("/tmp/shop/.env.production"), "shop")
        XCTAssertEqual(name("/tmp/notes.txt"), "notes")
    }

    func testFileNameForProjectIsSafe() {
        XCTAssertEqual(EnvFileFormat.fileName(forProject: "Mon projet"), "Mon projet.env")
        XCTAssertEqual(EnvFileFormat.fileName(forProject: "a/b:c"), "a-b-c.env")
        XCTAssertEqual(EnvFileFormat.fileName(forProject: ".env"), "projet.env.env")
        XCTAssertEqual(EnvFileFormat.fileName(forProject: "  "), "projet.env")
    }
}

