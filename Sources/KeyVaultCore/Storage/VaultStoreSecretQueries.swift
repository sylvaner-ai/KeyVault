import Foundation

extension VaultStore {
    // MARK: - Secrets

    func insertSecret(_ record: SecretRecord) throws {
        try db.transaction {
            guard try db.query("SELECT 1 FROM secrets WHERE project_id = ? AND name = ?",
                               [record.projectId, record.name]).isEmpty else {
                throw VaultError.secretAlreadyExists(record.name)
            }
            try db.execute("""
                INSERT INTO secrets (id, project_id, name, description, icon, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?, ?, ?)
            """, [record.id, record.projectId, record.name, record.description, record.icon,
                  record.createdAt, record.updatedAt])
        }
    }

    func fetchSecret(name: String, projectId: String) throws -> SecretRecord? {
        try db.query("SELECT * FROM secrets WHERE project_id = ? AND name = ?", [projectId, name])
            .first.map { try SecretRecord(row: $0) }
    }

    func fetchAllSecrets(projectId: String) throws -> [SecretRecord] {
        try db.query("SELECT * FROM secrets WHERE project_id = ? ORDER BY name", [projectId])
            .map { try SecretRecord(row: $0) }
    }

    /// Secrets that hold a value in one environment, without reading any value. One query.
    func fetchSecretRecords(projectId: String, environmentId: String?) throws -> [SecretRecord] {
        try db.query("""
            SELECT s.* FROM secrets s
            JOIN secret_values v ON v.secret_id = s.id
            WHERE s.project_id = ? AND v.environment_id IS ?
            ORDER BY s.name
        """, [projectId, environmentId]).map { try SecretRecord(row: $0) }
    }

    /// Same, with each encrypted value. One query instead of one per secret.
    func fetchSecretsWithValues(
        projectId: String, environmentId: String?
    ) throws -> [(secret: SecretRecord, encryptedValue: Data)] {
        let rows = try db.query("""
            SELECT s.*, v.encrypted_value AS value_blob FROM secrets s
            JOIN secret_values v ON v.secret_id = s.id
            WHERE s.project_id = ? AND v.environment_id IS ?
            ORDER BY s.name
        """, [projectId, environmentId])
        return try rows.map { row -> (secret: SecretRecord, encryptedValue: Data) in
            (secret: try SecretRecord(row: row), encryptedValue: try row.blob("value_blob"))
        }
    }

    func secretCount(projectId: String) throws -> Int {
        try db.query("SELECT COUNT(*) AS n FROM secrets WHERE project_id = ?", [projectId]).first?.integer("n") ?? 0
    }

    func updateSecret(_ record: SecretRecord) throws {
        try db.execute("""
            UPDATE secrets SET name = ?, description = ?, icon = ?, updated_at = ? WHERE id = ?
        """, [record.name, record.description, record.icon, record.updatedAt, record.id])
    }

    func deleteSecret(name: String, projectId: String) throws {
        let deleted = try db.execute("DELETE FROM secrets WHERE project_id = ? AND name = ?", [projectId, name])
        guard deleted > 0 else { throw VaultError.secretNotFound(name) }
    }

    // MARK: - Secret Values

    func upsertSecretValue(_ record: SecretValueRecord) throws {
        try db.execute("""
            INSERT OR REPLACE INTO secret_values (id, secret_id, environment_id, encrypted_value, updated_at)
            VALUES (?, ?, ?, ?, ?)
        """, [record.id, record.secretId, record.environmentId, record.encryptedValue, record.updatedAt])
    }

    func fetchSecretValue(secretId: String, environmentId: String?) throws -> SecretValueRecord? {
        try db.query("SELECT * FROM secret_values WHERE secret_id = ? AND environment_id IS ?",
                     [secretId, environmentId]).first.map { try SecretValueRecord(row: $0) }
    }

    func fetchAllSecretValues(secretId: String) throws -> [SecretValueRecord] {
        try db.query("SELECT * FROM secret_values WHERE secret_id = ?", [secretId])
            .map { try SecretValueRecord(row: $0) }
    }

    #if DEBUG
    func insertSecretValueForTesting(_ record: SecretValueRecord) throws {
        try db.execute("""
            INSERT INTO secret_values (id, secret_id, environment_id, encrypted_value, updated_at)
            VALUES (?, ?, ?, ?, ?)
        """, [record.id, record.secretId, record.environmentId, record.encryptedValue, record.updatedAt])
    }
    #endif

    func countSecretValuesInEnvironment(projectId: String, environmentId: String?) throws -> Int {
        try db.query("""
            SELECT COUNT(*) AS n FROM secret_values sv
            JOIN secrets s ON s.id = sv.secret_id
            WHERE s.project_id = ? AND sv.environment_id IS ?
        """, [projectId, environmentId]).first?.integer("n") ?? 0
    }
}
