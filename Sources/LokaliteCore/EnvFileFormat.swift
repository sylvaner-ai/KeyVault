public enum EnvFileFormat {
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
