import Foundation

final class VaultStore {
    let db: SQLiteDatabase

    init(path: String) throws {
        db = try SQLiteDatabase(path: path)
        try migrate()
    }
}
