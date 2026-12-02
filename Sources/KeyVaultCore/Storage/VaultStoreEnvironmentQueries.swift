import Foundation

extension VaultStore {
    // MARK: - Environments

    func insertEnvironment(_ record: EnvironmentRecord) throws {
        try db.transaction {
            guard try db.query("SELECT 1 FROM environments WHERE project_id = ? AND name = ?",
                               [record.projectId, record.name]).isEmpty else {
                throw VaultError.environmentAlreadyExists(record.name)
            }
            try db.execute("""
                INSERT INTO environments (id, project_id, name, color, created_at) VALUES (?, ?, ?, ?, ?)
            """, [record.id, record.projectId, record.name, record.color, record.createdAt])
        }
    }

    func fetchAllEnvironments(projectId: String) throws -> [EnvironmentRecord] {
        try db.query("SELECT * FROM environments WHERE project_id = ? ORDER BY name", [projectId])
            .map { try EnvironmentRecord(row: $0) }
    }

    func fetchEnvironment(name: String, projectId: String) throws -> EnvironmentRecord? {
        try db.query("SELECT * FROM environments WHERE project_id = ? AND name = ?", [projectId, name])
            .first.map { try EnvironmentRecord(row: $0) }
    }

    func fetchEnvironment(id: String) throws -> EnvironmentRecord? {
        try db.query("SELECT * FROM environments WHERE id = ?", [id]).first.map { try EnvironmentRecord(row: $0) }
    }

    func renameProject(id: String, newName: String) throws {
        try db.transaction {
            guard try db.query("SELECT 1 FROM projects WHERE name = ?", [newName]).isEmpty else {
                throw VaultError.projectAlreadyExists(newName)
            }
            try db.execute("UPDATE projects SET name = ?, updated_at = ? WHERE id = ?", [newName, iso8601(), id])
        }
    }

    /// Déplace la valeur d'un secret d'un environnement à un autre. Remplace celle qui s'y trouvait.
    func moveSecretValue(secretId: String, fromEnvironmentId: String?, toEnvironmentId: String?) throws {
        guard fromEnvironmentId != toEnvironmentId else { return }
        try db.transaction {
            guard let row = try db.query(
                "SELECT * FROM secret_values WHERE secret_id = ? AND environment_id IS ?",
                [secretId, fromEnvironmentId]).first else { return }
            let record = try SecretValueRecord(row: row)
            try db.execute("DELETE FROM secret_values WHERE secret_id = ? AND environment_id IS ?",
                           [secretId, toEnvironmentId])
            try db.execute("UPDATE secret_values SET environment_id = ?, updated_at = ? WHERE id = ?",
                           [toEnvironmentId, iso8601(), record.id])
        }
    }
}
