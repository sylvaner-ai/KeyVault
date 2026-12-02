import Foundation

/// Error raised when a file cannot be written atomically.
/// The message never contains file contents.
public struct AtomicWriteError: Error, LocalizedError, Equatable {
    public let operation: String
    public let code: Int32

    public var errorDescription: String? {
        let reason = String(cString: strerror(code))
        return "Écriture du fichier impossible (\(operation)) : \(reason)."
    }
}

/// Writes data so that readers see either the old file or the complete new file,
/// never a partial one. Used for every export and backup.
///
/// The data goes to a hidden temporary file in the same directory (created with
/// owner-only permissions), is flushed to disk, then renamed over the target.
/// On any failure the temporary file is removed and the target is left untouched.
public enum AtomicFileWriter {
    public static func write(_ data: Data, to url: URL, permissions: mode_t = 0o600) throws {
        let directory = url.deletingLastPathComponent()
        let tempURL = directory.appendingPathComponent(".\(url.lastPathComponent).tmp-\(UUID().uuidString)")
        let tempPath = tempURL.path

        let fd = open(tempPath, O_WRONLY | O_CREAT | O_EXCL, permissions)
        guard fd >= 0 else { throw AtomicWriteError(operation: "create", code: errno) }

        var succeeded = false
        defer {
            if !succeeded { unlink(tempPath) }
        }

        do {
            try writeAll(data, to: fd)
            // Force the final permissions even if the umask removed bits.
            guard fchmod(fd, permissions) == 0 else { throw AtomicWriteError(operation: "chmod", code: errno) }
            guard fsync(fd) == 0 else { throw AtomicWriteError(operation: "sync", code: errno) }
        } catch {
            close(fd)
            throw error
        }
        guard close(fd) == 0 else { throw AtomicWriteError(operation: "close", code: errno) }

        guard rename(tempPath, url.path) == 0 else { throw AtomicWriteError(operation: "rename", code: errno) }
        succeeded = true

        // Best effort: persist the directory entry.
        let dirFD = open(directory.path, O_RDONLY)
        if dirFD >= 0 {
            fsync(dirFD)
            close(dirFD)
        }
    }

    private static func writeAll(_ data: Data, to fd: Int32) throws {
        try data.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) in
            guard var pointer = buffer.baseAddress else { return }
            var remaining = buffer.count
            while remaining > 0 {
                let written = Foundation.write(fd, pointer, remaining)
                if written < 0 {
                    if errno == EINTR { continue }
                    throw AtomicWriteError(operation: "write", code: errno)
                }
                pointer += written
                remaining -= written
            }
        }
    }
}
