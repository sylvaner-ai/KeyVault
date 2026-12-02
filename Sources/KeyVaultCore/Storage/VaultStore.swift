import Foundation

final class VaultStore {
    let db: SQLiteDatabase

    init(path: String) throws {
        db = try SQLiteDatabase(path: path)
        try migrate()
        // Le coffre n'est lisible que par son propriétaire. SQLite recopie ces droits sur les fichiers -wal et -shm.
        chmod(path, 0o600)
    }
}
