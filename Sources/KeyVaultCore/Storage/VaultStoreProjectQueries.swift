import Foundation

extension VaultStore {
    // MARK: - Projects

    func insertProject(_ record: ProjectRecord) throws {
        try db.transaction {
            guard try db.query("SELECT 1 FROM projects WHERE name = ?", [record.name]).isEmpty else {
                throw VaultError.projectAlreadyExists(record.name)
            }
            try db.execute("""
                INSERT INTO projects (id, name, path, active_environment, icon, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?, ?, ?)
            """, record.insertArguments)
        }
    }

    func fetchAllProjects() throws -> [ProjectRecord] {
        try db.query("SELECT * FROM projects ORDER BY name").map { try ProjectRecord(row: $0) }
    }

    func fetchProject(id: String) throws -> ProjectRecord? {
        try db.query("SELECT * FROM projects WHERE id = ?", [id]).first.map { try ProjectRecord(row: $0) }
    }

    func fetchProject(name: String) throws -> ProjectRecord? {
        try db.query("SELECT * FROM projects WHERE name = ?", [name]).first.map { try ProjectRecord(row: $0) }
    }

    func updateProject(_ record: ProjectRecord) throws {
        try db.execute("""
            UPDATE projects SET name = ?, path = ?, active_environment = ?, icon = ?, updated_at = ?
            WHERE id = ?
        """, [record.name, record.path, record.activeEnvironment, record.icon, record.updatedAt, record.id])
    }

    func deleteProject(id: String) throws {
        try db.transaction {
            guard let project = try fetchProject(id: id) else { throw VaultError.projectNotFound(id) }
            let secretCount = try db.query("SELECT COUNT(*) AS n FROM secrets WHERE project_id = ?", [id])
                .first?.integer("n") ?? 0
            let environmentCount = try db.query("SELECT COUNT(*) AS n FROM environments WHERE project_id = ?", [id])
                .first?.integer("n") ?? 0
            guard secretCount == 0 && environmentCount == 0 else {
                throw VaultError.projectContainsSecrets(project.name)
            }
            guard try db.execute("DELETE FROM projects WHERE id = ?", [id]) > 0 else {
                throw VaultError.projectNotFound(id)
            }
            try db.execute("DELETE FROM config WHERE key = 'active_project_id' AND value = ?", [id])
        }
    }

    /// Deletes several projects in one transaction: all of them go, or none.
    func deleteProjectsIncludingContents(ids: [String]) throws {
        try db.transaction {
            for id in ids { try deleteProjectIncludingContents(id: id) }
        }
    }

    func deleteProjectIncludingContents(id: String) throws {
        try db.transaction {
            guard try fetchProject(id: id) != nil else { throw VaultError.projectNotFound(id) }
            try db.execute("""
                DELETE FROM secret_values
                WHERE secret_id IN (SELECT id FROM secrets WHERE project_id = ?)
            """, [id])
            try db.execute("DELETE FROM secrets WHERE project_id = ?", [id])
            try db.execute("DELETE FROM environments WHERE project_id = ?", [id])
            guard try db.execute("DELETE FROM projects WHERE id = ?", [id]) > 0 else {
                throw VaultError.projectNotFound(id)
            }
            try db.execute("DELETE FROM config WHERE key = 'active_project_id' AND value = ?", [id])
        }
    }
}
