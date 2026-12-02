import CryptoKit
import Foundation

/// A local automatic backup on disk.
public struct SnapshotInfo: Equatable, Identifiable {
    public var id: String { fileName }
    public let fileName: String
    public let url: URL
    public let createdAt: Date
    /// Why it was taken, for example `delete-secret`.
    public let reason: String
    public let sizeBytes: Int
}

/// Settings of the automatic backups. Kept in the vault's own config table, so
/// the app and the CLI share them.
public struct SnapshotPolicy: Equatable {
    public static let defaultRetention = 10
    public static let retentionRange = 1...50

    public var enabled: Bool
    public var retention: Int

    public init(enabled: Bool = true, retention: Int = SnapshotPolicy.defaultRetention) {
        self.enabled = enabled
        self.retention = min(max(retention, Self.retentionRange.lowerBound), Self.retentionRange.upperBound)
    }
}

/// Encrypted local snapshots of the whole vault (envelope `0x04`).
///
/// A snapshot is the archive payload sealed with the vault key (AES-256-GCM, the
/// version byte is authenticated). It never leaves the Mac and cannot be read on
/// another one: for moving to a new Mac, use a passphrase archive (`backup --all`).
/// Unlike that archive, a snapshot keeps approval-tier secrets, because it is
/// protected by the same key as the vault itself and never handed to a caller.
public final class SnapshotStore {
    public static let version: UInt8 = 0x04
    static let fileExtension = "kvsnap"

    public let directory: URL

    public init(directory: URL) {
        self.directory = directory
    }

    // MARK: Write

    /// Writes a snapshot, then keeps only the newest `retention` ones. When the
    /// vault is unchanged since the latest snapshot, no new file is written and
    /// that one is returned.
    @discardableResult
    public func write(_ payload: VaultArchivePayload, key: SymmetricKey, reason: String,
                      retention: Int, now: Date = Date()) throws -> SnapshotInfo {
        if let latest = list().first,
           let previous = try? read(latest, key: key),
           previous.projects == payload.projects {
            return latest
        }

        try FileManager.default.createDirectory(
            at: directory, withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700]
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let json = try encoder.encode(payload)
        let header = Data([Self.version])
        let box = try AES.GCM.seal(json, using: key, authenticating: header)
        guard let combined = box.combined else { throw VaultError.encryptionFailed }

        let slug = Self.slug(reason)
        let name = "snapshot_\(Self.stamp(for: now))_\(slug).\(Self.fileExtension)"
        let url = directory.appendingPathComponent(name)
        let data = header + combined
        try AtomicFileWriter.write(data, to: url)

        prune(retention: retention)
        // Return what `list()` reports (same URL spelling, for example /private/var vs /var).
        return list().first { $0.fileName == name }
            ?? SnapshotInfo(fileName: name, url: url, createdAt: now, reason: slug, sizeBytes: data.count)
    }

    // MARK: Read

    /// Newest first.
    public func list() -> [SnapshotInfo] {
        let urls = (try? FileManager.default.contentsOfDirectory(
            at: directory, includingPropertiesForKeys: [.fileSizeKey])) ?? []
        return urls.compactMap(Self.info(for:)).sorted { $0.fileName > $1.fileName }
    }

    public func read(_ info: SnapshotInfo, key: SymmetricKey) throws -> VaultArchivePayload {
        let data = try Data(contentsOf: info.url)
        guard data.first == Self.version else { throw ArchiveError.notAnArchive }
        guard data.count > 1 + 12 + 16 else { throw ArchiveError.corrupted }
        let json: Data
        do {
            let box = try AES.GCM.SealedBox(combined: data.dropFirst())
            json = try AES.GCM.open(box, using: key, authenticating: Data([Self.version]))
        } catch {
            throw ArchiveError.snapshotUnreadable
        }
        guard let payload = try? JSONDecoder().decode(VaultArchivePayload.self, from: json) else {
            throw ArchiveError.corrupted
        }
        guard payload.schema <= VaultArchivePayload.currentSchema else {
            throw ArchiveError.unsupportedSchema(payload.schema)
        }
        return payload
    }

    // MARK: Retention

    public func prune(retention: Int) {
        let keep = max(retention, SnapshotPolicy.retentionRange.lowerBound)
        for old in list().dropFirst(keep) {
            try? FileManager.default.removeItem(at: old.url)
        }
    }

    // MARK: Names

    /// Milliseconds since 1970, zero-padded so file names sort by time.
    static func stamp(for date: Date) -> String {
        let milliseconds = Int((date.timeIntervalSince1970 * 1000).rounded())
        let digits = String(max(milliseconds, 0))
        return String(repeating: "0", count: max(0, 15 - digits.count)) + digits
    }

    static func slug(_ reason: String) -> String {
        let mapped = reason.lowercased().map { character -> Character in
            character.isASCII && (character.isLetter || character.isNumber) ? character : "-"
        }
        let slug = String(mapped.prefix(32))
        return slug.isEmpty ? "manual" : slug
    }

    private static func info(for url: URL) -> SnapshotInfo? {
        guard url.pathExtension == fileExtension else { return nil }
        let parts = url.deletingPathExtension().lastPathComponent.components(separatedBy: "_")
        guard parts.count == 3, parts[0] == "snapshot",
              let milliseconds = Double(parts[1]) else { return nil }
        let date = Date(timeIntervalSince1970: milliseconds / 1000)
        let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        return SnapshotInfo(fileName: url.lastPathComponent, url: url, createdAt: date,
                            reason: parts[2], sizeBytes: size)
    }
}
