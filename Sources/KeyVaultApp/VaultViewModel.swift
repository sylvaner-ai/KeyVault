import AppKit
import LocalAuthentication
import SwiftUI
import KeyVaultCore

@Observable
@MainActor
final class VaultViewModel {
    var projects: [Project] = []
    var selectedProject: Project?
    /// Projets cochés dans la barre latérale (⌘-clic, ⇧-clic). Contient toujours le projet affiché.
    var projectSelection: Set<String> = []

    /// Les projets visés par Exporter et Supprimer : la sélection, dans l'ordre de la liste.
    var targetProjects: [Project] {
        let marked = projects.filter { projectSelection.contains($0.id) }
        if !marked.isEmpty { return marked }
        return selectedProject.map { [$0] } ?? []
    }
    var environments: [VaultEnvironment] = []
    var selectedEnvironment: VaultEnvironment?  // Dev ou Prod
    /// Noms et notes seulement : les valeurs sont déchiffrées à la demande (`value(of:)`).
    var secrets: [SecretSummary] = []
    var isLocked = true
    var errorMessage: String?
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

    private var isUnlocking = false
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
        // Une seule demande à la fois : l'ouverture du menu peut la déclencher plusieurs fois.
        guard !isUnlocking else { return }
        isUnlocking = true
        Task { [weak self] in
            defer { self?.isUnlocking = false }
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
        projectSelection = []
        selectedEnvironment = nil
        secrets = []
        environments = []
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

    /// Affiche un projet et en fait la seule sélection.
    func selectProject(_ project: Project?) {
        openProject(project)
        projectSelection = project.map { [$0.id] } ?? []
    }

    /// ⌘-clic : ajoute ou retire un projet de la sélection. Le dernier ajouté s'affiche.
    func toggleProjectSelection(_ project: Project) {
        var selection = projectSelection
        if selection.contains(project.id) {
            guard selection.count > 1 else { return }
            selection.remove(project.id)
            if selectedProject?.id == project.id, let other = projects.first(where: { selection.contains($0.id) }) {
                openProject(other)
            }
        } else {
            selection.insert(project.id)
            openProject(project)
        }
        projectSelection = selection
    }

    /// ⇧-clic : sélectionne tous les projets entre le projet affiché et celui-ci.
    func extendProjectSelection(to project: Project) {
        guard let current = selectedProject,
              let from = projects.firstIndex(where: { $0.id == current.id }),
              let to = projects.firstIndex(where: { $0.id == project.id }) else {
            selectProject(project)
            return
        }
        let range = projects[min(from, to)...max(from, to)]
        openProject(project)
        projectSelection = Set(range.map(\.id))
    }

    private func openProject(_ project: Project?) {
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
            var updated = project
            updated.activeEnvironment = env.name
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
            projectSelection = projectSelection.intersection(projects.map(\.id))
            if let id = selectedProject?.id { projectSelection.insert(id) }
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
            var renamed = project
            renamed.name = newName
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
            var updated = project
            updated.icon = icon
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

    /// Renomme un secret (dans tous les environnements du projet). Renvoie `true` si c'est fait.
    @discardableResult
    func renameSecret(_ secret: SecretSummary, to newName: String) -> Bool {
        renewSession()
        guard let project = selectedProject else { return false }
        do {
            try Vault.shared.renameSecret(name: secret.name, to: newName, projectId: project.id)
            reloadSecrets()
            return true
        } catch VaultError.secretAlreadyExists {
            errorMessage = "Un secret nommé « \(newName) » existe déjà dans ce projet."
            return false
        } catch VaultError.invalidSecretName {
            errorMessage = "Nom invalide : lettres, chiffres et _ seulement, sans commencer par un chiffre."
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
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
        delete([secret])
    }

    /// Supprime plusieurs secrets d'un coup (une seule sauvegarde automatique, tout ou rien).
    func delete(_ secretsToDelete: [SecretSummary]) {
        renewSession()
        guard let project = selectedProject, !secretsToDelete.isEmpty else { return }
        do {
            try Vault.shared.deleteSecrets(names: secretsToDelete.map(\.name), projectId: project.id)
            let removed = Set(secretsToDelete.map(\.id))
            secrets.removeAll { removed.contains($0.id) }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Supprime plusieurs projets avec tous leurs secrets (une seule sauvegarde, tout ou rien).
    func deleteProjects(_ projectsToDelete: [Project]) {
        renewSession()
        guard !projectsToDelete.isEmpty else { return }
        do {
            try Vault.shared.deleteProjectsIncludingContents(ids: projectsToDelete.map(\.id))
            let removed = Set(projectsToDelete.map(\.id))
            projects.removeAll { removed.contains($0.id) }
            projectSelection.subtract(removed)
            if let selected = selectedProject, removed.contains(selected.id) {
                selectProject(projects.first)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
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

    enum ExportError: LocalizedError {
        case noSecrets

        var errorDescription: String? {
            "Aucun secret à exporter : les projets choisis sont vides."
        }
    }

    /// Écrit le `.env` d'un projet (Dev et Prod, en sections), en clair, accès réservé au propriétaire.
    func exportProjectEnv(_ project: Project, to url: URL) throws -> ExportReport {
        renewSession()
        let result = try Vault.shared.exportProjectEnvFile(projectId: project.id)
        guard result.count > 0 else { throw ExportError.noSecrets }
        try AtomicFileWriter.write(result.data, to: url)
        return ExportReport(
            destination: url, itemCount: result.count,
            detail: "\(project.name) · \(result.environmentCount) environnement\(result.environmentCount > 1 ? "s" : "") · fichier .env en clair"
        )
    }

    /// Écrit un `.env` par projet dans `directory`. Les projets vides sont ignorés
    /// et aucun fichier existant n'est remplacé (le nom prend un numéro).
    func exportProjectsEnv(_ projectsToExport: [Project], toDirectory directory: URL) throws -> ExportReport {
        renewSession()
        var fileCount = 0
        var secretCount = 0
        for project in projectsToExport {
            let result = try Vault.shared.exportProjectEnvFile(projectId: project.id)
            guard result.count > 0 else { continue }
            let url = Self.availableURL(for: EnvFileFormat.fileName(forProject: project.name), in: directory)
            try AtomicFileWriter.write(result.data, to: url)
            fileCount += 1
            secretCount += result.count
        }
        guard fileCount > 0 else { throw ExportError.noSecrets }
        let skipped = projectsToExport.count - fileCount
        return ExportReport(
            destination: directory, itemCount: secretCount,
            detail: "\(fileCount) fichier\(fileCount > 1 ? "s" : "") .env en clair"
                + (skipped > 0 ? " · \(skipped) projet\(skipped > 1 ? "s" : "") vide\(skipped > 1 ? "s" : "") ignoré\(skipped > 1 ? "s" : "")" : "")
        )
    }

    private static func availableURL(for fileName: String, in directory: URL) -> URL {
        var candidate = directory.appendingPathComponent(fileName)
        let base = (fileName as NSString).deletingPathExtension
        var index = 2
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = directory.appendingPathComponent("\(base) \(index).env")
            index += 1
        }
        return candidate
    }

    // MARK: - Import de fichiers .env

    /// Un fichier .env lu pour un import. Ne garde que les noms de secrets valides.
    struct EnvFileContent {
        let url: URL
        let sections: [(environment: String?, pairs: [(name: String, value: String)])]
        /// Lignes écartées : nom de secret invalide.
        let ignoredCount: Int

        var secretCount: Int { sections.reduce(0) { $0 + $1.pairs.count } }

        /// `nil` si le fichier n'est pas du texte UTF-8.
        static func read(_ url: URL) -> EnvFileContent? {
            guard let text = try? String(contentsOf: url, encoding: .utf8) else { return nil }
            var ignored = 0
            var sections: [(environment: String?, pairs: [(name: String, value: String)])] = []
            for section in EnvFileFormat.parseSections(text, fileExtension: url.pathExtension) {
                let valid = section.pairs.filter { $0.name.isValidSecretName }
                ignored += section.pairs.count - valid.count
                if !valid.isEmpty { sections.append((environment: section.environment, pairs: valid)) }
            }
            return EnvFileContent(url: url, sections: sections, ignoredCount: ignored)
        }
    }

    /// Aperçu de l'import d'un fichier .env dans le projet `name`. N'écrit rien.
    func planEnvProjectImport(name: String, file: EnvFileContent) -> (projectExists: Bool, plan: ImportPlan)? {
        renewSession()
        do {
            return try Vault.shared.planEnvProjectImport(name: name, sections: file.sections)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    /// Importe un fichier .env dans le projet `name`, créé s'il n'existe pas.
    /// Seuls les noms de `overwriteNames` remplacent une valeur existante.
    @discardableResult
    func importEnvProject(name: String, file: EnvFileContent,
                          overwriteNames: Set<String> = []) -> (project: Project, created: Bool, summary: ImportSummary)? {
        renewSession()
        do {
            let result = try Vault.shared.importEnvProject(name: name, sections: file.sections,
                                                           overwriteNames: overwriteNames)
            refresh()
            return result
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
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

    private func recordRecent(_ secret: SecretSummary) {
        var recents = recentSecretNames
        recents.removeAll { $0 == secret.name }
        recents.insert(secret.name, at: 0)
        recentSecretNames = Array(recents.prefix(5))
    }
}
