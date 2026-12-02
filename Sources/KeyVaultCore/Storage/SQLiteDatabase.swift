import Foundation
import SQLite3

/// Une valeur SQL : ce que l'on lie à une requête ou lit dans une ligne.
enum SQLValue {
    case null
    case integer(Int)
    case text(String)
    case blob(Data)
}

protocol SQLConvertible {
    var sqlValue: SQLValue { get }
}

extension String: SQLConvertible { var sqlValue: SQLValue { .text(self) } }
extension Int: SQLConvertible { var sqlValue: SQLValue { .integer(self) } }
extension Data: SQLConvertible { var sqlValue: SQLValue { .blob(self) } }
extension Optional: SQLConvertible where Wrapped: SQLConvertible {
    var sqlValue: SQLValue {
        switch self {
        case .some(let value): return value.sqlValue
        case .none: return .null
        }
    }
}

/// Une ligne de résultat, lue par nom de colonne.
struct SQLRow {
    private let values: [String: SQLValue]

    init(values: [String: SQLValue]) {
        self.values = values
    }

    func text(_ column: String) throws -> String {
        guard case .text(let value)? = values[column] else {
            throw VaultError.databaseError("Colonne illisible : \(column)")
        }
        return value
    }

    func optionalText(_ column: String) -> String? {
        if case .text(let value)? = values[column] { return value }
        return nil
    }

    func blob(_ column: String) throws -> Data {
        guard case .blob(let value)? = values[column] else {
            throw VaultError.databaseError("Colonne illisible : \(column)")
        }
        return value
    }

    func integer(_ column: String) -> Int? {
        if case .integer(let value)? = values[column] { return value }
        return nil
    }
}

/// Accès minimal à SQLite (bibliothèque du système). Un seul fil à la fois : un verrou sérialise
/// les requêtes, comme le faisait la file de la bibliothèque précédente.
final class SQLiteDatabase {
    private var handle: OpaquePointer?
    private let lock = NSRecursiveLock()
    private var transactionDepth = 0

    private static let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

    init(path: String) throws {
        var opened: OpaquePointer?
        let flags = SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_FULLMUTEX
        guard sqlite3_open_v2(path, &opened, flags, nil) == SQLITE_OK, let opened else {
            let message = opened.map { String(cString: sqlite3_errmsg($0)) } ?? "ouverture impossible"
            sqlite3_close(opened)
            throw VaultError.databaseError(message)
        }
        handle = opened
        sqlite3_busy_timeout(opened, 5_000)
        try execute("PRAGMA journal_mode = WAL")
        try execute("PRAGMA foreign_keys = ON")
    }

    deinit {
        sqlite3_close_v2(handle)
    }

    // MARK: Requêtes

    /// Exécute une requête d'écriture. Renvoie le nombre de lignes modifiées.
    @discardableResult
    func execute(_ sql: String, _ arguments: [SQLConvertible] = []) throws -> Int {
        lock.lock()
        defer { lock.unlock() }
        _ = try run(sql, arguments, collect: false)
        return Int(sqlite3_changes(handle))
    }

    /// Exécute une requête de lecture et renvoie ses lignes.
    func query(_ sql: String, _ arguments: [SQLConvertible] = []) throws -> [SQLRow] {
        lock.lock()
        defer { lock.unlock() }
        return try run(sql, arguments, collect: true)
    }

    /// Regroupe des écritures : tout est enregistré, ou rien. Les appels imbriqués rejoignent la transaction en cours.
    func transaction(_ body: () throws -> Void) throws {
        lock.lock()
        defer { lock.unlock() }
        if transactionDepth > 0 {
            try body()
            return
        }
        try execute("BEGIN IMMEDIATE")
        transactionDepth += 1
        defer { transactionDepth -= 1 }
        do {
            try body()
            try execute("COMMIT")
        } catch {
            _ = try? execute("ROLLBACK")
            throw error
        }
    }

    var userVersion: Int {
        get throws {
            try query("PRAGMA user_version").first?.integer("user_version") ?? 0
        }
    }

    // MARK: Interne

    private func run(_ sql: String, _ arguments: [SQLConvertible], collect: Bool) throws -> [SQLRow] {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(handle, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            throw databaseError()
        }
        defer { sqlite3_finalize(statement) }

        for (offset, argument) in arguments.enumerated() {
            let index = Int32(offset + 1)
            let status: Int32
            switch argument.sqlValue {
            case .null:
                status = sqlite3_bind_null(statement, index)
            case .integer(let value):
                status = sqlite3_bind_int64(statement, index, Int64(value))
            case .text(let value):
                status = sqlite3_bind_text(statement, index, value, -1, Self.transient)
            case .blob(let value):
                if value.isEmpty {
                    status = sqlite3_bind_zeroblob(statement, index, 0)
                } else {
                    status = value.withUnsafeBytes {
                        sqlite3_bind_blob(statement, index, $0.baseAddress, Int32(value.count), Self.transient)
                    }
                }
            }
            guard status == SQLITE_OK else { throw databaseError() }
        }

        var rows: [SQLRow] = []
        let columnCount = sqlite3_column_count(statement)
        while true {
            let status = sqlite3_step(statement)
            if status == SQLITE_DONE { break }
            guard status == SQLITE_ROW else { throw databaseError() }
            guard collect else { continue }

            var values: [String: SQLValue] = [:]
            for column in 0..<columnCount {
                let name = String(cString: sqlite3_column_name(statement, column))
                switch sqlite3_column_type(statement, column) {
                case SQLITE_INTEGER:
                    values[name] = .integer(Int(sqlite3_column_int64(statement, column)))
                case SQLITE_TEXT:
                    values[name] = .text(String(cString: sqlite3_column_text(statement, column)))
                case SQLITE_BLOB:
                    let count = Int(sqlite3_column_bytes(statement, column))
                    if let bytes = sqlite3_column_blob(statement, column), count > 0 {
                        values[name] = .blob(Data(bytes: bytes, count: count))
                    } else {
                        values[name] = .blob(Data())
                    }
                default:
                    values[name] = .null
                }
            }
            rows.append(SQLRow(values: values))
        }
        return rows
    }

    /// Le message de SQLite décrit la contrainte ou la syntaxe en cause, jamais une valeur de secret.
    private func databaseError() -> VaultError {
        VaultError.databaseError(String(cString: sqlite3_errmsg(handle)))
    }
}
