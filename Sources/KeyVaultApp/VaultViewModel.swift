import AppKit
import LocalAuthentication
import SwiftUI
import KeyVaultCore

@Observable
@MainActor
final class VaultViewModel {
    var projects: [Project] = []
    var selectedProject: Project?
    var environments: [VaultEnvironment] = []
    var selectedEnvironment: VaultEnvironment?  // Dev ou Prod
    /// Noms et notes seulement : les valeurs sont déchiffrées à la demande (`value(of:)`).
    var secrets: [SecretSummary] = []
    var isLocked = true
    var errorMessage: String?
    var activityEntries: [ActivityLogEntry] = []
    /// Kept on the model so background reloads (a copy from the popover, a
    /// secret edit) don't drop the filters the Activity pane is showing.
    var activityFilter = ActivityFilter()
    /// Set by the popover to hand the "new secret" action over to the manager
    /// window: a `MenuBarExtra(.window)` popover closes as soon as a sheet takes
    /// key focus, so the add form can't live there. The manager consumes and
    /// clears this on appear (window opening) or on change (window already open).
    var pendingAddSecret = false

    var sessionTimeoutSeconds: Double {
        get {
            preferences.sessionTimeoutSeconds
        }
        set {
            preferences.sessionTimeoutSeconds = newValue
            if !isLocked { renewSession() }
        }
    }

    var launchAtLogin: Bool {
        get { loginItem.isEnabled }
        set {
            do {
                try loginItem.setEnabled(newValue)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    var clipboardClearSeconds: Double {
        get {
            preferences.clipboardClearSeconds
        }
        set { preferences.clipboardClearSeconds = newValue }
    }

    // Stored (not computed) so @Observable tracks it and the UI re-renders on change.
    var appearanceMode: String = AppPreferences().appearanceMode {
        didSet { preferences.appearanceMode = appearanceMode }
    }

    var hotkeyShortcutID: String {
        get { preferences.hotkeyShortcutID }
        set { preferences.hotkeyShortcutID = newValue }
    }

    var recentSecretNames: [String] {
        get { preferences.recentSecretNames }
        set { preferences.recentSecretNames = newValue }
    }

    var colorScheme: ColorScheme? {
        switch appearanceMode {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    private let preferences = AppPreferences()
    private let loginItem = LoginItemController()
    private let sessionPolicy = SessionPolicy()
    private let clipboard = ClipboardController()

    // MARK: - Lock / Unlock

    func unlock() {
        guard isLocked else {
            renewSession()
            return
        }
        Task { [weak self] in
            let context = LAContext()
            var authError: NSError?
            guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) else {
                self?.errorMessage = authError?.localizedDescription
                    ?? "L'authentification de l'appareil est indisponible. Définissez un mot de passe de session pour déverrouiller le coffre."
                return
            }
            do {
                try await context.evaluatePolicy(.deviceOwnerAuthentication,
                                                 localizedReason: "Déverrouiller KeyVault")
                self?.performUnlock()
            } catch {
                let code = (error as NSError).code
                if code != LAError.userCancel.rawValue && code != LAError.systemCancel.rawValue {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }

    func lock() {
        sessionPolicy.cancel()
        Vault.shared.lock()
        projects = []
        selectedProject = nil
        selectedEnvironment = nil
        secrets = []
        environments = []
        activityEntries = []
        isLocked = true
        closeVisibleSurfaces()
    }

    private func closeVisibleSurfaces() {
        DispatchQueue.main.async {
            NSApp.windows
                .filter(\.isVisible)
                .forEach { window in
                    if window.styleMask.contains(.titled) {
                        window.close()
                    } else {
                        window.orderOut(nil)
                    }
                }
        }
    }

    @MainActor
    private func performUnlock() {
        do {
            try Vault.shared.unlock()
            isLocked = false
            refresh()
            renewSession()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func renewSession() {
        guard !isLocked else { return }
        sessionPolicy.renew(timeout: sessionTimeoutSeconds) { [weak self] in
            self?.lock()
        }
    }

    // MARK: - Selection

    func selectProject(_ project: Project?) {
        renewSession()
        selectedProject = project
        selectedEnvironment = nil
        reloadEnvironments()
        selectedEnvironment = environments.first { $0.name == project?.activeEnvironment } ?? environments.first
        reloadSecrets()
        // Persist the selection as the vault's active project, so the app reopens
        // to it by default (the last-resort
        // context, after an explicit flag or a linked-directory match).
        if let id = project?.id {
            do {
                try Vault.shared.setActiveProject(id: id)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    func selectEnvironment(_ env: VaultEnvironment?) {
        renewSession()
        selectedEnvironment = env
        reloadSecrets()
    }

    /// Promote an environment to the project's active environment, as the default. Also switches the app's view to match.
    func makeEnvironmentActive(_ env: VaultEnvironment) {
        renewSession()
        guard let project = selectedProject else { return }
        do {
            try Vault.shared.setActiveEnvironment(name: env.name, projectId: project.id)
            let updated = Project(id: project.id, name: project.name, path: project.path,
                                  activeEnvironment: env.name, icon: project.icon,
                                  createdAt: project.createdAt)
            if let idx = projects.firstIndex(where: { $0.id == project.id }) { projects[idx] = updated }
            selectedProject = updated
            selectEnvironment(env)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Data loading

    func refresh() {
        guard !isLocked else { return }
        renewSession()
        do {
            projects = try Vault.shared.listProjects()
            if selectedProject == nil || !projects.contains(where: { $0.id == selectedProject?.id }) {
                if let activeId = try Vault.shared.activeProjectId() {
                    selectedProject = projects.first { $0.id == activeId }
                } else {
                    selectedProject = projects.first
                }
                selectedEnvironment = nil
            }
            reloadEnvironments()
            selectedEnvironment = environments.first { $0.name == selectedProject?.activeEnvironment } ?? environments.first
            reloadSecrets()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func reloadEnvironments() {
        guard let project = selectedProject else { environments = []; return }
        do {
            environments = try Vault.shared.listEnvironments(projectId: project.id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func reloadSecrets() {
        guard let project = selectedProject else { secrets = []; return }
        do {
            secrets = try Vault.shared.listSummaries(projectId: project.id,
                                                     environmentName: selectedEnvironment?.name)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Project CRUD

    func addProject(name: String, icon: String? = "folder") {
        renewSession()
        do {
            let project = try Vault.shared.addProject(name: name, icon: icon)
            projects.append(project)
            selectProject(project)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    @discardableResult
    func deleteProject(_ project: Project, includingContents: Bool = false) -> Bool {
        renewSession()
        do {
            if includingContents {
                try Vault.shared.deleteProjectIncludingContents(id: project.id)
            } else {
                try Vault.shared.deleteProject(id: project.id)
            }
            projects.removeAll { $0.id == project.id }
            if selectedProject?.id == project.id {
                selectProject(projects.first)
            }
            return true
        } catch VaultError.projectContainsSecrets {
            return false
        } catch {
            errorMessage = error.localizedDescription
            return true
        }
    }

    // MARK: - Environment CRUD

    func renameProject(_ project: Project, newName: String) {
        renewSession()
        do {
            try Vault.shared.renameProject(id: project.id, newName: newName)
            let renamed = Project(id: project.id, name: newName, path: project.path,
                                  activeEnvironment: project.activeEnvironment, icon: project.icon)
            if let idx = projects.firstIndex(where: { $0.id == project.id }) { projects[idx] = renamed }
            if selectedProject?.id == project.id { selectedProject = renamed }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func moveSecret(_ secret: SecretSummary, toEnvironmentName: String?) {
        renewSession()
        guard let project = selectedProject else { return }
        do {
            try Vault.shared.moveSecretToEnvironment(
                name: secret.name, projectId: project.id,
                fromEnvironmentName: selectedEnvironment?.name,
                toEnvironmentName: toEnvironmentName)
            reloadSecrets()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Secret CRUD

    func setProjectIcon(_ project: Project, icon: String?) {
        renewSession()
        do {
            try Vault.shared.setProjectIcon(id: project.id, icon: icon)
            let updated = Project(id: project.id, name: project.name, path: project.path,
                                  activeEnvironment: project.activeEnvironment, icon: icon)
            if let idx = projects.firstIndex(where: { $0.id == project.id }) { projects[idx] = updated }
            if selectedProject?.id == project.id { selectedProject = updated }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Ajoute un secret dans l'environnement `environmentName` (par défaut : celui qui est affiché).
    /// Renvoie `true` si le secret a été enregistré.
    @discardableResult
    func add(
        name: String,
        value: String,
        description: String?,
        environmentName: String? = nil
    ) -> Bool {
        renewSession()
        guard let project = selectedProject else {
            errorMessage = "Créez ou sélectionnez un projet avant d'ajouter un secret."
            return false
        }
        let target = environmentName ?? selectedEnvironment?.name ?? StandardEnvironment.prod
        do {
            _ = try Vault.shared.add(name: name, value: value, description: description,
                                     projectId: project.id, environmentName: target)
            logActivity(name, project: project, environment: target, action: .created)
            reloadSecrets()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Importe des paires `.env` : chaque nom va dans l'environnement que son nom désigne
    /// (Dev pour sandbox, dev, test… ; Prod sinon). Seuls les noms de `overwriteNames`
    /// remplacent une valeur existante.
    @discardableResult
    func importEnv(pairs: [(name: String, value: String)], projectId: String,
                   overwriteNames: Set<String> = []) -> ImportSummary? {
        renewSession()
        do {
            let summary = try Vault.shared.importEnvAutoAssigning(
                pairs: pairs, projectId: projectId, overwriteNames: overwriteNames)
            reloadSecrets()
                return summary
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    /// Aperçu d'un import dans un projet existant. N'écrit rien.
    func planEnvImport(pairs: [(name: String, value: String)], projectId: String) -> ImportPlan? {
        renewSession()
        do {
            return try Vault.shared.planEnvImportAutoAssigning(pairs: pairs, projectId: projectId)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    /// Preview of restoring a decrypted archive. Writes nothing.
    func planArchiveImport(_ payload: VaultArchivePayload) -> ImportPlan? {
        renewSession()
        do {
            return try Vault.shared.planArchiveImport(payload)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    /// Applies a decrypted archive; only the conflicts in `overwriteKeys` are replaced.
    func restoreArchive(_ payload: VaultArchivePayload, overwriteKeys: Set<String>) -> ArchiveImportSummary? {
        renewSession()
        do {
            let summary = try Vault.shared.importArchive(payload, overwriteKeys: overwriteKeys)
            refresh()
            reloadBackups()
            return summary
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    /// Remplace la valeur d'un secret dans l'environnement affiché.
    @discardableResult
    func setValue(of secret: SecretSummary, to value: String) -> Bool {
        renewSession()
        guard let project = selectedProject, !value.isEmpty else { return false }
        do {
            let target = selectedEnvironment?.name
            _ = try Vault.shared.set(name: secret.name, value: value, projectId: project.id, environmentName: target)
            logActivity(secret.name, project: project, environment: target, action: .updated)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// Change la note d'un secret. Une note vide l'efface.
    func setNote(of secret: SecretSummary, to note: String) {
        renewSession()
        guard let project = selectedProject else { return }
        do {
            let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
            try Vault.shared.setDescription(name: secret.name, description: trimmed.isEmpty ? nil : trimmed,
                                            projectId: project.id)
            reloadSecrets()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Recherche dans tous les projets

    /// Secrets dont le nom ou la note correspond, dans tous les projets. Aucune valeur n'est lue.
    func searchAllProjects(_ query: String) -> [SecretSearchHit] {
        guard !isLocked else { return [] }
        renewSession()
        return (try? Vault.shared.searchSecrets(query: query)) ?? []
    }

    /// Affiche le projet et l'environnement d'un résultat de recherche.
    func open(_ hit: SecretSearchHit) {
        renewSession()
        if selectedProject?.id != hit.projectId, let project = projects.first(where: { $0.id == hit.projectId }) {
            selectProject(project)
        }
        if selectedEnvironment?.name != hit.environment,
           let environment = environments.first(where: { $0.name == hit.environment }) {
            makeEnvironmentActive(environment)
        }
    }

    func delete(_ secret: SecretSummary) {
        renewSession()
        guard let project = selectedProject else { return }
        do {
            try Vault.shared.delete(name: secret.name, projectId: project.id)
            logActivity(secret.name, project: project, environment: selectedEnvironment?.name, action: .deleted)
            secrets.removeAll { $0.id == secret.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Écrit une ligne dans l'historique d'activité (jamais de valeur de secret).
    private func logActivity(_ name: String, project: Project, environment: String?, action: ActivityLogEntry.Action) {
        Vault.shared.logAccess(secretName: name, projectName: project.name,
                               environmentName: environment ?? StandardEnvironment.prod,
                               source: .app, action: action)
    }

    // MARK: - Automatic backups

    var backupPolicy = SnapshotPolicy()
    var backups: [SnapshotInfo] = []

    func reloadBackups() {
        guard !isLocked else { return }
        backupPolicy = Vault.shared.autoBackupPolicy()
        backups = Vault.shared.listSnapshots()
    }

    func updateBackupPolicy(enabled: Bool, retention: Int) {
        renewSession()
        do {
            try Vault.shared.setAutoBackupPolicy(SnapshotPolicy(enabled: enabled, retention: retention))
        } catch {
            errorMessage = error.localizedDescription
        }
        reloadBackups()
    }

    func backupNow() {
        renewSession()
        do {
            try Vault.shared.createSnapshot(reason: "manual")
        } catch {
            errorMessage = error.localizedDescription
        }
        reloadBackups()
    }

    func readBackup(_ info: SnapshotInfo) -> VaultArchivePayload? {
        renewSession()
        do {
            return try Vault.shared.readSnapshot(info)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    // MARK: - Export

    /// Outcome of an export, shown to the user. Never contains secret values.
    struct ExportReport {
        let destination: URL
        let itemCount: Int
        let detail: String
    }

    /// Writes the selected environment as a plaintext `.env` or `.txt` file (owner-only, atomic).
    func exportSelectedEnvironment(to url: URL, format: EnvExportFormat = .env) throws -> ExportReport {
        renewSession()
        guard let project = selectedProject else { throw VaultError.noActiveProject }
        let environmentName = selectedEnvironment?.name ?? project.activeEnvironment
        let result = try Vault.shared.exportEnvFile(projectId: project.id, environmentName: environmentName,
                                                  format: format)
        try AtomicFileWriter.write(result.data, to: url)
        return ExportReport(
            destination: url, itemCount: result.count,
            detail: "\(project.name) · \(environmentName ?? StandardEnvironment.prod) · texte brut .\(format.fileExtension)"
        )
    }

    /// Writes every environment of the selected project as one plaintext `.txt` (owner-only, atomic).
    func exportSelectedProject(to url: URL) throws -> ExportReport {
        renewSession()
        guard let project = selectedProject else { throw VaultError.noActiveProject }
        let result = try Vault.shared.exportProjectTextFile(projectId: project.id)
        try AtomicFileWriter.write(result.data, to: url)
        return ExportReport(
            destination: url, itemCount: result.count,
            detail: "\(project.name) · \(result.environmentCount) environnements · texte brut .txt"
        )
    }

    /// Writes every project, environment and secret as a passphrase-encrypted archive.
    /// Argon2 est volontairement lent : le calcul se fait hors du fil principal, l'interface reste fluide.
    func exportFullArchive(passphrase: String, to url: URL) async throws -> ExportReport {
        renewSession()
        let result = try await Task.detached(priority: .userInitiated) {
            try Vault.shared.exportArchive(passphrase: passphrase)
        }.value
        try AtomicFileWriter.write(result.data, to: url)
        let summary = result.summary
        return ExportReport(
            destination: url, itemCount: summary.secretCount,
            detail: "\(summary.projectCount) projets · \(summary.environmentCount) environnements · archive chiffrée"
        )
    }

    // MARK: - Clipboard

    enum CopyFormat {
        case value
        case dotenvLine
        case exportLine
    }

    func copyToClipboard(_ secret: SecretSummary) {
        copyToClipboard(secret, format: .value)
    }

    func copyToClipboard(_ secret: SecretSummary, format: CopyFormat) {
        renewSession()
        guard let value = value(of: secret) else { return }
        recordRecent(secret)
        if let selectedProject {
            logActivity(secret.name, project: selectedProject, environment: selectedEnvironment?.name, action: .read)
        }
        let text: String
        switch format {
        case .value:
            text = value
        case .dotenvLine:
            text = EnvFileFormat.line(name: secret.name, value: value)
        case .exportLine:
            text = "export " + EnvFileFormat.line(name: secret.name, value: value)
        }
        clipboard.copy(text, clearAfter: clipboardClearSeconds)
    }

    /// Déchiffre la valeur d'un secret, au moment où l'on en a besoin.
    func value(of secret: SecretSummary) -> String? {
        renewSession()
        guard let project = selectedProject else { return nil }
        do {
            return try Vault.shared.get(name: secret.name, projectId: project.id,
                                        environmentName: selectedEnvironment?.name).value
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    func copyEnvFile() {
        renewSession()
        guard let project = selectedProject, !secrets.isEmpty else { return }
        do {
            let all = try Vault.shared.list(projectId: project.id, environmentName: selectedEnvironment?.name)
            let lines = all.map { EnvFileFormat.line(name: $0.name, value: $0.value) }
            clipboard.copy(lines.joined(separator: "\n") + "\n", clearAfter: clipboardClearSeconds)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Charge l'historique : appelé seulement quand la feuille d'historique est ouverte.
    func reloadActivity() {
        activityEntries = (try? Vault.shared.listActivity(limit: 500, filter: activityFilter)) ?? []
    }

    private func recordRecent(_ secret: SecretSummary) {
        var recents = recentSecretNames
        recents.removeAll { $0 == secret.name }
        recents.insert(secret.name, at: 0)
        recentSecretNames = Array(recents.prefix(5))
    }
}
