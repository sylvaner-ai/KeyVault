import Foundation

extension VaultStore {
    // MARK: - Config

    func configValue(key: String) throws -> String? {
        try db.query("SELECT value FROM config WHERE key = ?", [key]).first?.optionalText("value")
    }

    func setConfigValue(key: String, value: String?) throws {
        if let value {
            try db.execute("INSERT OR REPLACE INTO config (key, value) VALUES (?, ?)", [key, value])
        } else {
            try db.execute("DELETE FROM config WHERE key = ?", [key])
        }
    }
}
