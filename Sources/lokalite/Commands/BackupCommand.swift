import ArgumentParser
import Foundation
import LokaliteCore

struct BackupCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "backup",
        abstract: "Create an encrypted backup of the vault.",
        discussion: """
        Writes a passphrase-encrypted backup of a project's active environment. \
        The backup is always encrypted; restore it with `lokalite restore`. Scope \
        is limited to a single project's active environment — switch environments \
        with `lokalite env use` or back up other projects separately with --project. \
        Use --all to back up every project, environment and secret in one archive.
        """
    )

    @Option(name: .shortAndLong, help: "Output file path. Defaults to a timestamped file in the current directory.")
    var output: String?

    @Option(name: .shortAndLong, help: "Project name. Defaults to the active project.")
    var project: String?

    @Flag(name: .long, help: "Back up the whole vault (all projects and environments) in one encrypted archive.")
    var all = false

    func run() throws {
        if all {
            try runFullBackup()
            return
        }
        let ctx = try resolveContext(projectFlag: project, envFlag: nil)

        print("Enter passphrase to encrypt the backup: ", terminator: "")
        let passphrase = readPassphrase()
        guard !passphrase.isEmpty else {
            print("Passphrase cannot be empty.")
            throw ExitCode.failure
        }

        // The backup omits approval-tier secrets (ADR 0018) — a restore of this
        // file will not contain them; the skip notice is the warning.
        let result = try withVault { try $0.exportExcludingApprovalTier(projectId: ctx.project.id, passphrase: passphrase) }
        printApprovalTierSkipNotice(result.skippedNames)

        let outputPath = output ?? defaultBackupPath()
        try AtomicFileWriter.write(result.data, to: URL(fileURLWithPath: outputPath))
        print("Encrypted backup of project '\(ctx.project.name)' written to \(outputPath).")
    }

    private func runFullBackup() throws {
        guard project == nil else {
            print("--all backs up every project; remove --project.")
            throw ExitCode.failure
        }

        print("Enter passphrase to encrypt the archive: ", terminator: "")
        let passphrase = readPassphrase()
        guard !passphrase.isEmpty else {
            print("Passphrase cannot be empty.")
            throw ExitCode.failure
        }
        print("Repeat the passphrase: ", terminator: "")
        guard readPassphrase() == passphrase else {
            print("The passphrases do not match. Nothing was written.")
            throw ExitCode.failure
        }
        if passphrase.count < 12 {
            FileHandle.standardError.write(Data("Warning: a passphrase of 12 characters or more is recommended.\n".utf8))
        }

        let result = try withVault { try $0.exportArchive(passphrase: passphrase) }
        let outputPath = output ?? defaultBackupPath()
        try AtomicFileWriter.write(result.data, to: URL(fileURLWithPath: outputPath))

        printApprovalTierSkipNotice(result.summary.skippedNames)
        print("Encrypted archive written to \(outputPath).")
        print("Contents: \(result.summary.projectCount) projects, \(result.summary.environmentCount) environments, \(result.summary.secretCount) secrets.")
        print("Keep the passphrase safe: without it the archive cannot be restored.")
    }

    private func defaultBackupPath() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let stamp = formatter.string(from: Date())
        let dir = FileManager.default.currentDirectoryPath
        return (dir as NSString).appendingPathComponent("lokalite-backup-\(stamp).lokalite")
    }

    private func readPassphrase() -> String {
        var term = termios()
        tcgetattr(STDIN_FILENO, &term)
        var noEcho = term
        noEcho.c_lflag &= ~tcflag_t(ECHO)
        tcsetattr(STDIN_FILENO, TCSANOW, &noEcho)
        let passphrase = readLine() ?? ""
        tcsetattr(STDIN_FILENO, TCSANOW, &term)
        print()
        return passphrase
    }
}
