import Foundation

/// File flavour written by an environment export.
public enum EnvExportFormat: String, CaseIterable, Sendable {
    /// `NAME="value"` lines, always quoted (a `.env` file).
    case env
    /// `NAME=value` lines, quoted only when the value would not survive being read back (a `.txt` file).
    case txt

    public var fileExtension: String { rawValue }
}

public enum EnvFileFormat {
    /// File extensions read with the tolerant `parseLoose` instead of the strict `.env` parser.
    public static let looseExtensions: Set<String> = ["txt", "md", "markdown"]

    /// Reads `content` the way its file type calls for: `.txt` and `.md` files with the
    /// tolerant parser, everything else (including `.env`) with the strict one.
    public static func parse(content: String, fileExtension: String) -> [(name: String, value: String)] {
        looseExtensions.contains(fileExtension.lowercased()) ? parseLoose(content) : parse(content)
    }

    /// Renders pairs as the text of a `.txt` file: `NAME=value`, one per line. A value that
    /// has spaces, quotes, `#`, backslashes or line breaks is written quoted and escaped, so
    /// `parseLoose` (and `parse`) read back the exact original value.
    public static func renderPlain(_ pairs: [(name: String, value: String)]) -> String {
        guard !pairs.isEmpty else { return "" }
        return pairs.map { pair in
            isPlainSafe(pair.value) ? "\(pair.name)=\(pair.value)" : line(name: pair.name, value: pair.value)
        }.joined(separator: "\n") + "\n"
    }

    /// Renders a whole project as one `.txt`: a `# [environment]` comment line, then that
    /// environment's `NAME=value` lines, with a blank line between environments. Both
    /// parsers skip the `#` lines, so the file reads back as one flat list of keys.
    public static func renderProject(
        _ sections: [(environment: String, pairs: [(name: String, value: String)])]
    ) -> String {
        sections.filter { !$0.pairs.isEmpty }.map { section in
            let title = section.environment.replacingOccurrences(of: "\n", with: " ")
                .replacingOccurrences(of: "\r", with: " ")
            return "# [\(title)]\n" + renderPlain(section.pairs)
        }.joined(separator: "\n")
    }

    // MARK: - Tout le coffre en un seul .txt

    private static let projectHeader = try! NSRegularExpression(pattern: #"^# === (.+) ===$"#)
    private static let environmentHeader = try! NSRegularExpression(pattern: #"^# \[(.+)\]$"#)

    private static func headerTitle(_ regex: NSRegularExpression, in line: String) -> String? {
        let range = NSRange(line.startIndex..., in: line)
        guard let match = regex.firstMatch(in: line, range: range),
              let titleRange = Range(match.range(at: 1), in: line) else { return nil }
        return String(line[titleRange]).trimmingCharacters(in: .whitespaces)
    }

    private static func singleLine(_ text: String) -> String {
        text.replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: "\r", with: " ")
    }

    /// Renders every project as one `.txt`: a `# === Projet ===` line, then one
    /// `# [Environnement]` section per environment that holds secrets. `parseVault` reads it back.
    public static func renderVault(_ payload: VaultArchivePayload) -> String {
        payload.projects.compactMap { project -> String? in
            var environments: [String] = []
            for secret in project.secrets {
                for value in secret.values where !environments.contains(value.environment) {
                    environments.append(value.environment)
                }
            }
            let sections = environments.sorted().map { environment in
                (environment: environment, pairs: project.secrets.compactMap { secret in
                    secret.values.first { $0.environment == environment }
                        .map { (name: secret.name, value: $0.value) }
                })
            }
            let body = renderProject(sections)
            guard !body.isEmpty else { return nil }
            return "# === \(singleLine(project.name)) ===\n" + body
        }.joined(separator: "\n")
    }

    /// Reads a file written by `renderVault`. Lines outside a project and an environment
    /// section are ignored. The result feeds the same preview and import as an archive.
    public static func parseVault(_ content: String) -> VaultArchivePayload {
        var order: [String] = []
        var sections: [String: [(environment: String, lines: [String])]] = [:]
        var project: String?
        for rawLine in content.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if let title = headerTitle(projectHeader, in: line) {
                project = title
                if sections[title] == nil { order.append(title); sections[title] = [] }
            } else if let project, let title = headerTitle(environmentHeader, in: line) {
                sections[project, default: []].append((environment: title, lines: []))
            } else if let project, !(sections[project] ?? []).isEmpty {
                sections[project]![sections[project]!.count - 1].lines.append(rawLine)
            }
        }
        let projects = order.map { name -> ArchiveProject in
            var environments: [ArchiveEnvironment] = []
            var secrets: [ArchiveSecret] = []
            for section in sections[name] ?? [] {
                if !environments.contains(where: { $0.name == section.environment }) {
                    environments.append(ArchiveEnvironment(name: section.environment))
                }
                for pair in parse(section.lines.joined(separator: "\n")) {
                    let value = ArchiveValue(environment: section.environment, value: pair.value)
                    if let index = secrets.firstIndex(where: { $0.name == pair.name }) {
                        if !secrets[index].values.contains(where: { $0.environment == section.environment }) {
                            secrets[index].values.append(value)
                        }
                    } else {
                        secrets.append(ArchiveSecret(name: pair.name, values: [value]))
                    }
                }
            }
            return ArchiveProject(name: name, environments: environments, secrets: secrets)
        }
        return VaultArchivePayload(createdAt: ISO8601DateFormatter().string(from: Date()), projects: projects)
    }

    // MARK: - Un projet en .env

    /// Renders a whole project as one `.env`: a `# [Dev]` / `# [Prod]` comment line, then that
    /// environment's `NAME="value"` lines, a blank line between environments. Any `.env`
    /// reader skips the comment lines; `parseSections` uses them to restore the environments.
    public static func renderProjectEnv(
        _ sections: [(environment: String, pairs: [(name: String, value: String)])]
    ) -> String {
        sections.filter { !$0.pairs.isEmpty }.map { section in
            "# [\(singleLine(section.environment))]\n" + render(section.pairs)
        }.joined(separator: "\n")
    }

    /// Reads a project `.env`. Lines under a `# [Dev]` or `# [Prod]` comment belong to that
    /// environment; the others (no comment, or an unknown one) get `environment == nil` and
    /// are placed by their name. Empty sections are left out.
    public static func parseSections(
        _ content: String,
        fileExtension: String = "env"
    ) -> [(environment: String?, pairs: [(name: String, value: String)])] {
        var chunks: [(environment: String?, lines: [String])] = [(environment: nil, lines: [])]
        for rawLine in content.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if let title = headerTitle(environmentHeader, in: line) {
                let known = StandardEnvironment.all.first { $0.caseInsensitiveCompare(title) == .orderedSame }
                chunks.append((environment: known, lines: []))
            } else {
                chunks[chunks.count - 1].lines.append(rawLine)
            }
        }
        return chunks.compactMap { chunk -> (environment: String?, pairs: [(name: String, value: String)])? in
            let pairs = parse(content: chunk.lines.joined(separator: "\n"), fileExtension: fileExtension)
            return pairs.isEmpty ? nil : (environment: chunk.environment, pairs: pairs)
        }
    }

    /// Project name suggested by a file: `mon-projet.env` gives `mon-projet`; `.env`,
    /// `.env.local`… take the name of the folder that holds them.
    public static func projectName(forFileAt url: URL) -> String {
        let file = url.lastPathComponent
        let base: String
        if file.lowercased().hasPrefix(".env") {
            base = url.deletingLastPathComponent().lastPathComponent
        } else if file.lowercased().hasSuffix(".env") {
            base = String(file.dropLast(4))
        } else {
            base = (file as NSString).deletingPathExtension
        }
        let trimmed = base.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty || trimmed == "/" ? "Projet importé" : trimmed
    }

    /// File name safe to write for a project (no `/`, `:` or control characters).
    public static func fileName(forProject name: String) -> String {
        let cleaned = name.unicodeScalars.map { scalar -> Character in
            "/:\\".unicodeScalars.contains(scalar) || CharacterSet.controlCharacters.contains(scalar)
                ? "-" : Character(scalar)
        }
        let result = String(cleaned).trimmingCharacters(in: .whitespaces)
        let safe = result.isEmpty || result.hasPrefix(".") ? "projet" + result : result
        return safe + ".env"
    }

    private static func isPlainSafe(_ value: String) -> Bool {
        guard let first = value.first, first != "\"", first != "'", first != "`" else { return false }
        return !value.contains { char in
            char.isWhitespace || char == "#" || char == "\\" || char == "\"" || char == "'"
        }
    }

    /// Tolerant reader for `.txt` and Markdown notes. Keeps lines that look like
    /// `NAME=value` or `NAME: value`, after removing list bullets, quote marks,
    /// bold/backtick decoration and table borders. Skips headings, code fences and prose
    /// whose first word is not a valid secret name. Empty values are skipped.
    public static func parseLoose(_ content: String) -> [(name: String, value: String)] {
        var normalized: [String] = []
        for rawLine in content.components(separatedBy: .newlines) {
            if let line = normalizeLooseLine(rawLine) { normalized.append(line) }
        }
        return parse(normalized.joined(separator: "\n")).filter { !$0.value.isEmpty }
    }

    private static let tableHeaderNames: Set<String> = ["name", "key", "variable", "nom", "cle", "secret"]

    private static let validName = try! NSRegularExpression(pattern: "^[A-Za-z_][A-Za-z0-9_]*$")

    private static func isValidName(_ name: String) -> Bool {
        validName.firstMatch(in: name, range: NSRange(name.startIndex..., in: name)) != nil
    }

    private static func stripDecoration(_ text: String) -> String {
        var result = text.trimmingCharacters(in: .whitespaces)
        while let first = result.first, "*`".contains(first), result.count > 1 { result.removeFirst() }
        while let last = result.last, "*`".contains(last), result.count > 1 { result.removeLast() }
        return result.trimmingCharacters(in: .whitespaces)
    }

    /// One line of a note as `NAME=value`, or nil when the line is not a key.
    private static func normalizeLooseLine(_ rawLine: String) -> String? {
        var line = rawLine.trimmingCharacters(in: .whitespaces)
        guard !line.isEmpty, !line.hasPrefix("#"), !line.hasPrefix("```"),
              !line.hasPrefix("~~~"), !line.hasPrefix("<!--") else { return nil }

        // List bullets, block quotes and numbering: "- ", "* ", "> ", "1. ".
        while let match = line.range(of: #"^([-*+>]|\d+[.)])\s+"#, options: .regularExpression) {
            line.removeSubrange(match)
        }

        // Markdown table row: "| NAME | value |". Header separators ("---") are skipped.
        if line.hasPrefix("|") {
            let cells = line.split(separator: "|", omittingEmptySubsequences: true)
                .map { $0.trimmingCharacters(in: .whitespaces) }
            guard cells.count >= 2 else { return nil }
            let name = stripDecoration(cells[0])
            guard isValidName(name), !tableHeaderNames.contains(name.lowercased()) else { return nil }
            var value = cells[1]
            if value.count >= 2, value.hasPrefix("`"), value.hasSuffix("`") {
                value = String(value.dropFirst().dropLast())
            }
            return "\(name)=\(value)"
        }

        if line.hasPrefix("export ") { line = String(line.dropFirst(7)) }

        // The first "=" or ": " splits name and value. A ":" without a following
        // space is left alone so that URLs ("https://…") are not read as keys.
        var splitIndex: String.Index?
        var index = line.startIndex
        while index < line.endIndex {
            let char = line[index]
            if char == "=" { splitIndex = index; break }
            if char == ":" {
                let next = line.index(after: index)
                if next < line.endIndex, line[next] == " " { splitIndex = index }
                break
            }
            index = line.index(after: index)
        }
        guard let splitIndex else { return nil }

        let name = stripDecoration(String(line[line.startIndex..<splitIndex]))
        guard isValidName(name) else { return nil }
        var value = String(line[line.index(after: splitIndex)...]).trimmingCharacters(in: .whitespaces)
        if value.count >= 2, value.hasPrefix("`"), value.hasSuffix("`") {
            value = String(value.dropFirst().dropLast())
        }
        return "\(name)=\(value)"
    }

    /// Formats one `NAME="value"` line. Backslash, double quote and newlines are
    /// escaped so that `parse` returns the exact original value.
    public static func line(name: String, value: String) -> String {
        let escaped = value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\r", with: "\\r")
            .replacingOccurrences(of: "\n", with: "\\n")
        return "\(name)=\"\(escaped)\""
    }

    /// Renders pairs as the text of a `.env` file (one line each, trailing newline).
    public static func render(_ pairs: [(name: String, value: String)]) -> String {
        guard !pairs.isEmpty else { return "" }
        return pairs.map { line(name: $0.name, value: $0.value) }.joined(separator: "\n") + "\n"
    }

    /// Parse the contents of a `.env` file into ordered key/value pairs.
    /// Skips blank lines and `#` comments, strips an optional `export ` prefix,
    /// unwraps single/double quotes, and drops trailing ` #` comments on bare values.
    /// Double-quoted values understand `\\`, `\"`, `\n` and `\r`; any other
    /// backslash sequence is kept as written. Single-quoted values are literal.
    public static func parse(_ content: String) -> [(name: String, value: String)] {
        var result: [(name: String, value: String)] = []
        for rawLine in content.components(separatedBy: .newlines) {
            var line = rawLine.trimmingCharacters(in: .whitespaces)
            guard !line.isEmpty, !line.hasPrefix("#") else { continue }
            if line.hasPrefix("export ") {
                line = String(line.dropFirst(7)).trimmingCharacters(in: .whitespaces)
            }
            guard let eqIdx = line.firstIndex(of: "=") else { continue }
            let key = String(line[line.startIndex..<eqIdx]).trimmingCharacters(in: .whitespaces)
            guard !key.isEmpty else { continue }
            var value = String(line[line.index(after: eqIdx)...])
            if value.count >= 2, value.hasPrefix("\""), value.hasSuffix("\"") {
                value = unescapeDoubleQuoted(String(value.dropFirst().dropLast()))
            } else if value.count >= 2, value.hasPrefix("'"), value.hasSuffix("'") {
                value = String(value.dropFirst().dropLast())
            } else if let commentRange = value.range(of: " #") {
                value = String(value[value.startIndex..<commentRange.lowerBound])
                    .trimmingCharacters(in: .whitespaces)
            }
            result.append((name: key, value: value))
        }
        return result
    }

    private static func unescapeDoubleQuoted(_ text: String) -> String {
        var output = ""
        var iterator = text.makeIterator()
        while let char = iterator.next() {
            guard char == "\\" else {
                output.append(char)
                continue
            }
            guard let next = iterator.next() else {
                output.append("\\")
                break
            }
            switch next {
            case "\\": output.append("\\")
            case "\"": output.append("\"")
            case "n": output.append("\n")
            case "r": output.append("\r")
            default:
                output.append("\\")
                output.append(next)
            }
        }
        return output
    }
}
