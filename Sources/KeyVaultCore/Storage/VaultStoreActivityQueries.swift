import Foundation

extension VaultStore {
    // MARK: - Activity Log

    /// Newest entries kept. Older ones are deleted on each insert.
    static let activityRetention = 1000

    func insertActivityLog(_ record: ActivityLogRecord) throws {
        try db.transaction {
            try db.execute("""
                INSERT INTO activity_log (id, secret_name, project_name, environment_name, source, accessed_at, action)
                VALUES (?, ?, ?, ?, ?, ?, ?)
            """, [record.id, record.secretName, record.projectName, record.environmentName,
                  record.source, record.accessedAt, record.action])
            try db.execute("""
                DELETE FROM activity_log WHERE accessed_at < (
                    SELECT accessed_at FROM activity_log ORDER BY accessed_at DESC LIMIT 1 OFFSET ?
                )
            """, [Self.activityRetention - 1])
        }
    }

    func fetchActivityLogs(limit: Int = 100, filter: ActivityFilter = ActivityFilter()) throws -> [ActivityLogRecord] {
        var conditions: [String] = []
        var arguments: [SQLConvertible] = []
        if let projectName = filter.projectName {
            conditions.append("project_name = ?")
            arguments.append(projectName)
        }
        if let action = filter.action {
            conditions.append("action = ?")
            arguments.append(action.rawValue)
        }
        let term = filter.search.trimmingCharacters(in: .whitespaces)
        if !term.isEmpty {
            conditions.append("(secret_name LIKE ? OR environment_name LIKE ?)")
            arguments.append("%\(term)%")
            arguments.append("%\(term)%")
        }
        let whereClause = conditions.isEmpty ? "" : "WHERE " + conditions.joined(separator: " AND ")
        arguments.append(limit)
        return try db.query("""
            SELECT * FROM activity_log \(whereClause) ORDER BY accessed_at DESC LIMIT ?
        """, arguments).map { try ActivityLogRecord(row: $0) }
    }
}
