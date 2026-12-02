import Foundation
import GRDB

extension VaultStore {
    // MARK: - Activity Log

    /// Newest entries kept. Older ones are deleted on each insert.
    static let activityRetention = 1000

    func insertActivityLog(_ record: ActivityLogRecord) throws {
        try db.write { db in
            try record.insert(db)
            try db.execute(sql: """
                DELETE FROM activity_log WHERE accessed_at < (
                    SELECT accessed_at FROM activity_log ORDER BY accessed_at DESC LIMIT 1 OFFSET ?
                )
            """, arguments: [Self.activityRetention - 1])
        }
    }

    func fetchActivityLogs(limit: Int = 100, filter: ActivityFilter = ActivityFilter()) throws -> [ActivityLogRecord] {
        var request = ActivityLogRecord.all()
        if let projectName = filter.projectName {
            request = request.filter(Column("project_name") == projectName)
        }
        if let action = filter.action {
            request = request.filter(Column("action") == action.rawValue)
        }
        let term = filter.search.trimmingCharacters(in: .whitespaces)
        if !term.isEmpty {
            let pattern = "%\(term)%"
            request = request.filter(
                Column("secret_name").like(pattern)
                    || Column("environment_name").like(pattern)
            )
        }
        return try db.read { db in
            try request
                .order(Column("accessed_at").desc)
                .limit(limit)
                .fetchAll(db)
        }
    }
}
