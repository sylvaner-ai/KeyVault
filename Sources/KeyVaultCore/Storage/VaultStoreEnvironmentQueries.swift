import Foundation
import GRDB

extension VaultStore {
    // MARK: - Environments

    func insertEnvironment(_ record: EnvironmentRecord) throws {
        try db.write { db in
            guard try EnvironmentRecord
                .filter(Column("project_id") == record.projectId && Column("name") == record.name)
                .fetchCount(db) == 0 else {
                throw VaultError.environmentAlreadyExists(record.name)
            }
            try record.insert(db)
        }
    }

    func fetchAllEnvironments(projectId: String) throws -> [EnvironmentRecord] {
        try db.read { db in
            try EnvironmentRecord
                .filter(Column("project_id") == projectId)
                .order(Column("name"))
                .fetchAll(db)
        }
    }

    func fetchEnvironment(name: String, projectId: String) throws -> EnvironmentRecord? {
        try db.read { db in
            try EnvironmentRecord
                .filter(Column("project_id") == projectId && Column("name") == name)
                .fetchOne(db)
        }
    }

    func fetchEnvironment(id: String) throws -> EnvironmentRecord? {
        try db.read { db in
            try EnvironmentRecord.filter(Column("id") == id).fetchOne(db)
        }
    }

    func renameProject(id: String, newName: String) throws {
        try db.write { db in
            guard try ProjectRecord.filter(Column("name") == newName).fetchCount(db) == 0 else {
                throw VaultError.projectAlreadyExists(newName)
            }
            try db.execute(sql: "UPDATE projects SET name = ?, updated_at = ? WHERE id = ?",
                          arguments: [newName, iso8601(), id])
        }
    }

    func moveSecretValue(secretId: String, fromEnvironmentId: String?, toEnvironmentId: String?) throws {
        guard fromEnvironmentId != toEnvironmentId else { return }
        try db.write { db in
            let source: SecretValueRecord?
            if let fromId = fromEnvironmentId {
                source = try SecretValueRecord
                    .filter(Column("secret_id") == secretId && Column("environment_id") == fromId)
                    .fetchOne(db)
            } else {
                source = try SecretValueRecord
                    .filter(Column("secret_id") == secretId && Column("environment_id") == nil)
                    .fetchOne(db)
            }
            guard var record = source else { return }

            if let toId = toEnvironmentId {
                try SecretValueRecord
                    .filter(Column("secret_id") == secretId && Column("environment_id") == toId)
                    .deleteAll(db)
            } else {
                try SecretValueRecord
                    .filter(Column("secret_id") == secretId && Column("environment_id") == nil)
                    .deleteAll(db)
            }

            record.environmentId = toEnvironmentId
            record.updatedAt = iso8601()
            try record.update(db)
        }
    }
}
