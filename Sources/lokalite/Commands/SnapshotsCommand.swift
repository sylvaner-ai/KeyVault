import ArgumentParser
import Foundation
import LokaliteCore

struct SnapshotsCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "snapshots",
        abstract: "Automatic local backups, taken before destructive changes.",
        discussion: """
        Snapshots are encrypted with this Mac's vault key and stay on this Mac. \
        To move secrets to another Mac, use `lokalite backup --all` instead.
        """,
        subcommands: [List.self, Create.self, Restore.self, Config.self],
        defaultSubcommand: List.self
    )

    struct List: ParsableCommand {
        static let configuration = CommandConfiguration(abstract: "List automatic backups, newest first.")

        func run() throws {
            let snapshots = try withVault { $0.listSnapshots() }
            guard !snapshots.isEmpty else {
                print("No automatic backups yet.")
                return
            }
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .medium
            for snapshot in snapshots {
                print("\(snapshot.fileName)  \(formatter.string(from: snapshot.createdAt))  \(snapshot.reason)  \(snapshot.sizeBytes) bytes")
            }
        }
    }

    struct Create: ParsableCommand {
        static let configuration = CommandConfiguration(abstract: "Take an automatic backup now.")

        func run() throws {
            let info = try withVault { try $0.createSnapshot(reason: "manual") }
            if let info {
                print("Backup saved: \(info.fileName)")
            } else {
                print("Automatic backups are not available.")
            }
        }
    }

    struct Restore: ParsableCommand {
        static let configuration = CommandConfiguration(
            abstract: "Restore an automatic backup.",
            discussion: "Values that changed since the backup are put back; deleted secrets come back; newer secrets are kept."
        )

        @Argument(help: "File name (or its beginning) from `lokalite snapshots list`.")
        var name: String

        @Flag(name: .long, help: "Show what would change without writing anything.")
        var dryRun = false

        func run() throws {
            let result: (plan: ImportPlan, payload: VaultArchivePayload)? = try withVault { vault in
                let matches = vault.listSnapshots().filter { $0.fileName.hasPrefix(name) }
                guard matches.count == 1, let snapshot = matches.first else { return nil }
                let payload = try vault.readSnapshot(snapshot)
                return (try vault.planArchiveImport(payload), payload)
            }
            guard let result else {
                print("No single backup matches '\(name)'. Run `lokalite snapshots list`.")
                throw ExitCode.failure
            }

            let plan = result.plan
            print("Preview: \(plan.newCount) to restore, \(plan.unchangedCount) identical, \(plan.conflictCount) to put back to an earlier value.")
            for item in plan.conflicts {
                print("  will change: \(item.project) / \(item.environment) / \(item.name)")
            }
            if dryRun {
                print("Dry run: nothing was written.")
                return
            }
            if plan.conflictCount > 0 {
                print("This replaces \(plan.conflictCount) current values. Type 'yes' to continue: ", terminator: "")
                guard readLine() == "yes" else {
                    print("Cancelled. Nothing was written.")
                    return
                }
            }
            let summary = try withVault { try $0.importArchive(result.payload, overwriteKeys: plan.conflictKeys) }
            print("Restored: \(summary.added) added, \(summary.updated) replaced, \(summary.skipped) unchanged.")
        }
    }

    struct Config: ParsableCommand {
        static let configuration = CommandConfiguration(abstract: "Show or change the automatic backup settings.")

        @Flag(name: .long, help: "Turn automatic backups on.")
        var on = false

        @Flag(name: .long, help: "Turn automatic backups off.")
        var off = false

        @Option(name: .long, help: "How many backups to keep (1-50).")
        var keep: Int?

        func validate() throws {
            if on && off { throw ValidationError("Use either --on or --off, not both.") }
            if let keep, !SnapshotPolicy.retentionRange.contains(keep) {
                throw ValidationError("--keep must be between 1 and 50.")
            }
        }

        func run() throws {
            let policy = try withVault { vault -> SnapshotPolicy in
                var policy = vault.autoBackupPolicy()
                if on { policy.enabled = true }
                if off { policy.enabled = false }
                if let keep { policy = SnapshotPolicy(enabled: policy.enabled, retention: keep) }
                if on || off || keep != nil { try vault.setAutoBackupPolicy(policy) }
                return policy
            }
            print("Automatic backups: \(policy.enabled ? "on" : "off"), keeping the last \(policy.retention).")
        }
    }
}
