import CryptoKit
import Foundation

// MARK: - Payload

/// One value of a secret in one environment.
public struct ArchiveValue: Codable, Equatable {
    public var environment: String
    public var value: String

    public init(environment: String, value: String) {
        self.environment = environment
        self.value = value
    }
}

public struct ArchiveSecret: Codable, Equatable {
    public var name: String
    public var description: String?
    public var icon: String?
    public var category: String
    public var agentAccess: String
    public var values: [ArchiveValue]

    public init(name: String, description: String? = nil, icon: String? = nil,
                category: String, agentAccess: String, values: [ArchiveValue]) {
        self.name = name
        self.description = description
        self.icon = icon
        self.category = category
        self.agentAccess = agentAccess
        self.values = values
    }
}

public struct ArchiveEnvironment: Codable, Equatable {
    public var name: String
    public var color: String?

    public init(name: String, color: String? = nil) {
        self.name = name
        self.color = color
    }
}

public struct ArchiveProject: Codable, Equatable {
    public var name: String
    public var path: String?
    public var icon: String?
    public var activeEnvironment: String?
    public var environments: [ArchiveEnvironment]
    public var secrets: [ArchiveSecret]

    public init(name: String, path: String? = nil, icon: String? = nil, activeEnvironment: String? = nil,
                environments: [ArchiveEnvironment], secrets: [ArchiveSecret]) {
        self.name = name
        self.path = path
        self.icon = icon
        self.activeEnvironment = activeEnvironment
        self.environments = environments
        self.secrets = secrets
    }
}

/// Decrypted content of a full-vault archive.
public struct VaultArchivePayload: Codable, Equatable {
    public static let currentSchema = 1

    public var schema: Int
    public var createdAt: String
    public var projects: [ArchiveProject]

    public init(schema: Int = VaultArchivePayload.currentSchema, createdAt: String, projects: [ArchiveProject]) {
        self.schema = schema
        self.createdAt = createdAt
        self.projects = projects
    }

    public var projectCount: Int { projects.count }
    public var environmentCount: Int { projects.reduce(0) { $0 + $1.environments.count } }
    public var secretCount: Int { projects.reduce(0) { $0 + $1.secrets.count } }
}

/// What a full-vault export contains, for display. Never holds values.
public struct ArchiveExportSummary: Equatable {
    public var projectCount: Int
    public var environmentCount: Int
    public var secretCount: Int
    /// `Project/NAME` of approval-tier secrets left out on purpose (ADR 0018).
    public var skippedNames: [String]
}

/// What a full-vault import changed. Never holds values.
public struct ArchiveImportSummary: Equatable {
    public var projectsCreated = 0
    public var environmentsCreated = 0
    public var added = 0
    public var updated = 0
    public var skipped = 0
    /// `Project/NAME` of entries that could not be imported (for example an invalid name).
    public var failedNames: [String] = []
}

// MARK: - Errors

public enum ArchiveError: Error, LocalizedError, Equatable {
    case emptyPassphrase
    case notAnArchive
    case corrupted
    case unsafeParameters
    case wrongPassphraseOrTampered
    case unsupportedSchema(Int)
    case snapshotUnreadable

    public var errorDescription: String? {
        switch self {
        case .emptyPassphrase:
            return "The passphrase cannot be empty."
        case .notAnArchive:
            return "This file is not a KeyVault full-vault archive."
        case .corrupted:
            return "The archive is truncated or damaged."
        case .unsafeParameters:
            return "The archive declares key-derivation settings that are out of the accepted range."
        case .wrongPassphraseOrTampered:
            return "Wrong passphrase, or the archive was modified."
        case .unsupportedSchema(let version):
            return "This archive uses a newer format (schema \(version)). Update the app to read it."
        case .snapshotUnreadable:
            return "This automatic backup cannot be decrypted with this Mac's vault key, or it was modified."
        }
    }
}

// MARK: - Envelope

/// Encrypted full-vault archive, envelope version `0x03`.
///
/// Layout: `0x03 | iterations u32 | memoryKiB u32 | parallelism u32 | salt (32) | AES-GCM combined`.
/// The key comes from Argon2id over the passphrase. The 45-byte header is
/// authenticated as AES-GCM additional data, so changing any header byte,
/// including the KDF settings, makes decryption fail.
public enum VaultArchive {
    public static let version: UInt8 = 0x03
    static let headerLength = 1 + 12 + 32
    static let minimumSealedLength = 12 + 16 // nonce + tag

    // Bounds applied when reading, so a hostile file cannot demand huge memory.
    static let iterationRange: ClosedRange<UInt32> = 1...10
    static let memoryRangeKiB: ClosedRange<UInt32> = 8...(1 << 20)
    static let parallelismRange: ClosedRange<UInt32> = 1...16

    public static func isArchive(_ data: Data) -> Bool {
        data.first == version
    }

    public static func seal(_ payload: VaultArchivePayload, passphrase: String) throws -> Data {
        try seal(payload, passphrase: passphrase, parameters: .current)
    }

    static func seal(_ payload: VaultArchivePayload, passphrase: String,
                     parameters: ExportKDFParameters) throws -> Data {
        guard !passphrase.isEmpty else { throw ArchiveError.emptyPassphrase }

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let json = try encoder.encode(payload)

        let salt = try VaultCrypto.generateSalt()
        let key = try VaultCrypto.deriveExportKey(from: passphrase, salt: salt, parameters: parameters)

        var header = Data([version])
        header.appendBigEndian(parameters.iterations)
        header.appendBigEndian(parameters.memoryKiB)
        header.appendBigEndian(parameters.parallelism)
        header.append(salt)

        let box = try AES.GCM.seal(json, using: key, authenticating: header)
        guard let combined = box.combined else { throw VaultError.encryptionFailed }
        return header + combined
    }

    public static func open(_ archive: Data, passphrase: String) throws -> VaultArchivePayload {
        guard !passphrase.isEmpty else { throw ArchiveError.emptyPassphrase }
        let data = Data(archive) // normalize indices to start at 0
        guard data.first == version else { throw ArchiveError.notAnArchive }
        guard data.count >= headerLength + minimumSealedLength else { throw ArchiveError.corrupted }

        let parameters = ExportKDFParameters(
            iterations: data.readBigEndianUInt32(at: 1),
            memoryKiB: data.readBigEndianUInt32(at: 5),
            parallelism: data.readBigEndianUInt32(at: 9)
        )
        guard iterationRange.contains(parameters.iterations),
              memoryRangeKiB.contains(parameters.memoryKiB),
              parallelismRange.contains(parameters.parallelism) else {
            throw ArchiveError.unsafeParameters
        }

        let header = data.prefix(headerLength)
        let salt = data.subdata(in: 13..<headerLength)
        let combined = data.subdata(in: headerLength..<data.count)

        let json: Data
        do {
            let key = try VaultCrypto.deriveExportKey(from: passphrase, salt: salt, parameters: parameters)
            let box = try AES.GCM.SealedBox(combined: combined)
            json = try AES.GCM.open(box, using: key, authenticating: header)
        } catch let error as VaultError {
            throw error
        } catch {
            throw ArchiveError.wrongPassphraseOrTampered
        }

        let payload: VaultArchivePayload
        do {
            payload = try JSONDecoder().decode(VaultArchivePayload.self, from: json)
        } catch {
            throw ArchiveError.corrupted
        }
        guard payload.schema <= VaultArchivePayload.currentSchema else {
            throw ArchiveError.unsupportedSchema(payload.schema)
        }
        return payload
    }
}

private extension Data {
    mutating func appendBigEndian(_ value: UInt32) {
        var bigEndian = value.bigEndian
        Swift.withUnsafeBytes(of: &bigEndian) { append(contentsOf: $0) }
    }

    func readBigEndianUInt32(at offset: Int) -> UInt32 {
        self[offset..<(offset + 4)].reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
    }
}
