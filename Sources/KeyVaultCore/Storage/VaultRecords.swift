import Foundation

// MARK: - Records
//
// Une structure par table. `init(row:)` lit une ligne, `arguments` donne les valeurs à écrire.
// Les colonnes que l'interface n'utilise plus (anciens accès d'agents, par exemple) sont ignorées.

struct ProjectRecord {
    var id: String
    var name: String
    var path: String?
    var activeEnvironment: String?
    var icon: String?
    var createdAt: String
    var updatedAt: String
}

extension ProjectRecord {
    init(row: SQLRow) throws {
        self.init(
            id: try row.text("id"), name: try row.text("name"), path: row.optionalText("path"),
            activeEnvironment: row.optionalText("active_environment"), icon: row.optionalText("icon"),
            createdAt: try row.text("created_at"), updatedAt: try row.text("updated_at"))
    }

    var insertArguments: [SQLConvertible] {
        [id, name, path, activeEnvironment, icon, createdAt, updatedAt]
    }
}

struct EnvironmentRecord {
    var id: String
    var projectId: String
    var name: String
    var color: String?
    var createdAt: String
}

extension EnvironmentRecord {
    init(row: SQLRow) throws {
        self.init(
            id: try row.text("id"), projectId: try row.text("project_id"), name: try row.text("name"),
            color: row.optionalText("color"), createdAt: try row.text("created_at"))
    }
}

struct SecretRecord {
    var id: String
    var projectId: String
    var name: String
    var description: String?
    var icon: String?
    var createdAt: String
    var updatedAt: String
}

extension SecretRecord {
    init(row: SQLRow) throws {
        self.init(
            id: try row.text("id"), projectId: try row.text("project_id"), name: try row.text("name"),
            description: row.optionalText("description"), icon: row.optionalText("icon"),
            createdAt: try row.text("created_at"), updatedAt: try row.text("updated_at"))
    }
}

struct SecretValueRecord {
    var id: String
    var secretId: String
    var environmentId: String?
    var encryptedValue: Data
    var updatedAt: String
}

extension SecretValueRecord {
    init(row: SQLRow) throws {
        self.init(
            id: try row.text("id"), secretId: try row.text("secret_id"),
            environmentId: row.optionalText("environment_id"),
            encryptedValue: try row.blob("encrypted_value"), updatedAt: try row.text("updated_at"))
    }
}

struct ActivityLogRecord {
    var id: String
    var secretName: String
    var projectName: String
    var environmentName: String
    var source: String
    var accessedAt: String
    var action: String
}

extension ActivityLogRecord {
    init(row: SQLRow) throws {
        self.init(
            id: try row.text("id"), secretName: try row.text("secret_name"),
            projectName: try row.text("project_name"), environmentName: try row.text("environment_name"),
            source: try row.text("source"), accessedAt: try row.text("accessed_at"),
            action: row.optionalText("action") ?? "read")
    }
}
