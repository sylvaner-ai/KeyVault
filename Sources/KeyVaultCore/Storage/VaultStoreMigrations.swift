import Foundation

extension VaultStore {
    /// Version du schéma, rangée dans `PRAGMA user_version`.
    static let schemaVersion = 2

    func migrate() throws {
        try db.transaction {
            guard try db.userVersion < Self.schemaVersion else { return }

            let hasTables = try !db.query(
                "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'projects'").isEmpty
            if !hasTables {
                try createSchema()
                try seedDefaultProject()
            }
            // Un coffre créé avec l'ancienne bibliothèque (données de test) a déjà ses tables :
            // seul l'index de l'historique est ajouté.
            try db.execute("CREATE INDEX IF NOT EXISTS activity_log_accessed_at ON activity_log(accessed_at)")
            try db.execute("PRAGMA user_version = \(Self.schemaVersion)")
        }
    }

    private func createSchema() throws {
        try db.execute("""
            CREATE TABLE config (
                key TEXT PRIMARY KEY,
                value TEXT NOT NULL
            )
        """)
        try db.execute("""
            CREATE TABLE projects (
                id TEXT PRIMARY KEY,
                name TEXT NOT NULL UNIQUE,
                path TEXT,
                active_environment TEXT,
                icon TEXT,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL
            )
        """)
        try db.execute("""
            CREATE TABLE environments (
                id TEXT PRIMARY KEY,
                project_id TEXT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
                name TEXT NOT NULL,
                color TEXT,
                created_at TEXT NOT NULL,
                UNIQUE (project_id, name)
            )
        """)
        try db.execute("""
            CREATE TABLE secrets (
                id TEXT PRIMARY KEY,
                project_id TEXT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
                name TEXT NOT NULL,
                description TEXT,
                icon TEXT,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                UNIQUE (project_id, name)
            )
        """)
        try db.execute("""
            CREATE TABLE secret_values (
                id TEXT PRIMARY KEY,
                secret_id TEXT NOT NULL REFERENCES secrets(id) ON DELETE CASCADE,
                environment_id TEXT REFERENCES environments(id) ON DELETE CASCADE,
                encrypted_value BLOB NOT NULL,
                updated_at TEXT NOT NULL,
                UNIQUE (secret_id, environment_id)
            )
        """)
        try db.execute("""
            CREATE UNIQUE INDEX secret_values_unique_default_environment
            ON secret_values(secret_id)
            WHERE environment_id IS NULL
        """)
        try db.execute("""
            CREATE TABLE activity_log (
                id TEXT PRIMARY KEY,
                secret_name TEXT NOT NULL,
                project_name TEXT NOT NULL,
                environment_name TEXT NOT NULL,
                source TEXT NOT NULL,
                accessed_at TEXT NOT NULL,
                action TEXT NOT NULL DEFAULT 'read'
            )
        """)
    }

    /// Un projet « Default » avec ses deux environnements, actif sur Prod.
    private func seedDefaultProject() throws {
        let now = iso8601()
        let projectId = UUID().uuidString
        try db.execute("""
            INSERT INTO projects (id, name, path, active_environment, icon, created_at, updated_at)
            VALUES (?, 'Default', NULL, ?, 'folder', ?, ?)
        """, [projectId, StandardEnvironment.prod, now, now])
        for environment in StandardEnvironment.all {
            try db.execute(
                "INSERT INTO environments (id, project_id, name, color, created_at) VALUES (?, ?, ?, NULL, ?)",
                [UUID().uuidString, projectId, environment, now])
        }
        try db.execute("INSERT INTO config (key, value) VALUES ('active_project_id', ?)", [projectId])
    }
}
