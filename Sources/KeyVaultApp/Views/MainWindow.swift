import AppKit
import SwiftUI
import KeyVaultCore

/// Ce que la fenêtre principale peut présenter en feuille.
enum MainSheet: Identifiable {
    case newSecret(importMode: Bool)
    case newProject
    case editProject(Project)
    case editSecret(SecretSummary)
    case export
    case restore
    case activity

    var id: String {
        switch self {
        case .newSecret(let importMode): return importMode ? "import" : "newSecret"
        case .newProject: return "newProject"
        case .editProject(let project): return "editProject-\(project.id)"
        case .editSecret(let secret): return "editSecret-\(secret.id)"
        case .export: return "export"
        case .restore: return "restore"
        case .activity: return "activity"
        }
    }
}

/// Fenêtre principale : projets à gauche, secrets au centre, détail du secret à droite.
struct MainWindow: View {
    @Environment(VaultViewModel.self) private var vault
    @State private var sheet: MainSheet?
    @State private var projectToDelete: Project?

    var body: some View {
        Group {
            if vault.isLocked {
                LockedView()
            } else {
                HStack(spacing: 0) {
                    ProjectSidebar(sheet: $sheet, projectToDelete: $projectToDelete)
                        .frame(width: 220)
                    Divider()
                    if vault.selectedProject != nil {
                        SecretsPane(sheet: $sheet)
                    } else {
                        ContentUnavailableView {
                            Label("Aucun projet", systemImage: "folder.badge.plus")
                        } description: {
                            Text("Créez un projet pour y ranger vos secrets.")
                        } actions: {
                            Button("Nouveau projet") { sheet = .newProject }
                                .buttonStyle(BrandButtonStyle())
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.canvasWash.ignoresSafeArea())
                    }
                }
            }
        }
        .ignoresSafeArea(.container, edges: .top)
        .tint(.brand)
        .frame(minWidth: 900, minHeight: 540)
        .preferredColorScheme(vault.colorScheme)
        .onAppear {
            if vault.isLocked { vault.unlock() }
            consumePendingAddSecret()
        }
        .onChange(of: vault.pendingAddSecret) { _, _ in consumePendingAddSecret() }
        .onChange(of: vault.isLocked) { _, locked in
            if locked {
                sheet = nil
                projectToDelete = nil
            }
        }
        .sheet(item: $sheet) { sheet in
            sheetContent(sheet)
                .environment(vault)
                .tint(.brand)
        }
        .confirmationDialog(
            "Supprimer le projet « \(projectToDelete?.name ?? "") » ?",
            isPresented: Binding(
                get: { projectToDelete != nil },
                set: { if !$0 { projectToDelete = nil } }
            ),
            titleVisibility: .visible,
            presenting: projectToDelete
        ) { project in
            Button("Supprimer le projet et ses secrets", role: .destructive) {
                vault.deleteProject(project, includingContents: true)
            }
            Button("Annuler", role: .cancel) {}
        } message: { _ in
            Text("Cette action est irréversible. Une sauvegarde automatique est créée si elle est activée.")
        }
        .alert(
            "Une erreur est survenue",
            isPresented: Binding(
                get: { vault.errorMessage != nil },
                set: { if !$0 { vault.errorMessage = nil } }
            )
        ) {
            Button("OK") { vault.errorMessage = nil }
        } message: {
            Text(vault.errorMessage ?? "")
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: MainSheet) -> some View {
        switch sheet {
        case .newSecret(let importMode): NewSecretSheet(importMode: importMode)
        case .newProject: ProjectSheet(project: nil)
        case .editProject(let project): ProjectSheet(project: project)
        case .editSecret(let secret): EditSecretSheet(secret: secret)
        case .export: ExportView()
        case .restore: RestoreView()
        case .activity: ActivitySheet()
        }
    }

    /// Le popover demande l'ajout d'un secret : la fenêtre s'en charge, car un popover
    /// de barre des menus se ferme dès qu'une feuille prend le focus.
    private func consumePendingAddSecret() {
        guard vault.pendingAddSecret, !vault.isLocked else { return }
        vault.pendingAddSecret = false
        sheet = .newSecret(importMode: false)
    }
}

// MARK: - Verrouillé

struct LockedView: View {
    @Environment(VaultViewModel.self) private var vault

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "lock.fill")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("KeyVault est verrouillé")
                .font(.title2.weight(.semibold))
            Text("Déverrouillez avec Touch ID ou le mot de passe de votre session.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Déverrouiller") { vault.unlock() }
                .buttonStyle(BrandButtonStyle())
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Barre latérale

struct ProjectSidebar: View {
    /// Même hauteur que le pied de la liste : les deux filets du bas sont alignés.
    static let footerHeight: CGFloat = 38

    @Environment(VaultViewModel.self) private var vault
    @Binding var sheet: MainSheet?
    @Binding var projectToDelete: Project?

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 2) {
                    ForEach(vault.projects) { project in
                        ProjectRow(
                            project: project,
                            isSelected: vault.selectedProject?.id == project.id,
                            onSelect: { vault.selectProject(project) },
                            onEdit: { sheet = .editProject(project) },
                            onDelete: { projectToDelete = project }
                        )
                    }
                }
                .padding(.horizontal, 10)
                .padding(.top, 44)
            }
            Divider()
            Button {
                sheet = .newProject
            } label: {
                Label("Nouveau projet", systemImage: "plus")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.brand)
            .keyboardShortcut("n", modifiers: [.command, .shift])
            .padding(.horizontal, 18)
            .frame(height: Self.footerHeight)
        }
        .background(Color.sidebarWash.ignoresSafeArea())
    }
}

private struct ProjectRow: View {
    let project: Project
    let isSelected: Bool
    let onSelect: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var hovering = false

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 9) {
                Image(systemName: project.icon ?? "folder")
                    .foregroundStyle(Color.brand)
                    .frame(width: 20)
                Text(project.name)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundStyle(Color.primary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(background, in: RoundedRectangle(cornerRadius: 8))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .contextMenu {
            Button("Modifier le projet…", action: onEdit)
            Divider()
            Button("Supprimer le projet…", role: .destructive, action: onDelete)
        }
    }

    private var background: Color {
        if isSelected { return Color.brand.opacity(0.18) }
        return hovering ? Color.primary.opacity(0.05) : Color.clear
    }
}

// MARK: - Liste des secrets

struct SecretsPane: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.openSettings) private var openSettings
    @Binding var sheet: MainSheet?

    @State private var query = ""
    @State private var selection: SecretSummary.ID?
    /// Valeurs affichées, déchiffrées à la demande. Vidées dès qu'une feuille s'ouvre ou que la sélection change.
    @State private var revealed: [SecretSummary.ID: String] = [:]
    @State private var secretToDelete: SecretSummary?
    @State private var toast: String?
    @FocusState private var listFocused: Bool
    @FocusState private var searchFocused: Bool

    private static let nameColumnWidth: CGFloat = 230
    private static let detailWidth: CGFloat = 300

    private var filtered: [SecretSummary] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return vault.secrets }
        return vault.secrets.filter {
            $0.name.lowercased().contains(q) || ($0.description?.lowercased().contains(q) ?? false)
        }
    }

    private var selectedSecret: SecretSummary? {
        vault.secrets.first { $0.id == selection }
    }

    private var subtitle: String {
        let count = vault.secrets.count
        return "\(count) secret\(count > 1 ? "s" : "")"
    }

    // Le panneau de détail est toujours là : l'ouvrir et le fermer ferait bouger toute la zone centrale.
    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                header
                Divider()
                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                Divider()
                Group {
                    if vault.secrets.isEmpty {
                        Color.clear
                    } else {
                        Text("Entrée : copier · Espace : afficher · Suppr : supprimer")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
                .frame(height: ProjectSidebar.footerHeight)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            detailPanel
                .frame(width: Self.detailWidth)
                .frame(maxHeight: .infinity)
                .background(Color.cardWash)
        }
        .background(Color.canvasWash.ignoresSafeArea())
        .onAppear {
            // Évite que le champ de recherche prenne le focus tout seul au lancement.
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(150))
                searchFocused = false
                NSApp.keyWindow?.makeFirstResponder(nil)
            }
        }
        .background {
            Button("") { searchFocused = true }
                .keyboardShortcut("f", modifiers: .command)
                .frame(width: 0, height: 0)
                .opacity(0)
                .accessibilityHidden(true)
        }
        .overlay(alignment: .bottom) {
            ZStack {
                if let toast { CopiedToast(message: toast) }
            }
            .animation(.easeInOut(duration: 0.2), value: toast)
        }
        .onChange(of: vault.selectedProject?.id) { _, _ in
            selection = nil
            revealed = [:]
            query = ""
        }
        .onChange(of: vault.selectedEnvironment?.id) { _, _ in
            selection = nil
            revealed = [:]
        }
        .onChange(of: sheet?.id) { _, _ in revealed = [:] }
        .confirmationDialog(
            "Supprimer « \(secretToDelete?.name ?? "") » ?",
            isPresented: Binding(
                get: { secretToDelete != nil },
                set: { if !$0 { secretToDelete = nil } }
            ),
            titleVisibility: .visible,
            presenting: secretToDelete
        ) { secret in
            Button("Supprimer le secret", role: .destructive) {
                vault.delete(secret)
                selection = nil
            }
            Button("Annuler", role: .cancel) {}
        } message: { _ in
            Text("Cette action est irréversible. Une sauvegarde automatique est créée si elle est activée.")
        }
    }

    // MARK: En-tête

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: vault.selectedProject?.icon ?? "folder")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.brandGradient, in: RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 1) {
                    Text(vault.selectedProject?.name ?? "KeyVault")
                        .font(.title2.weight(.semibold))
                        .lineLimit(1)
                    Text(subtitle)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 12)
                EnvironmentSwitch(selection: environmentBinding)
                    .frame(width: 132)
                    .help("Environnement affiché")
                moreMenu
                Button {
                    vault.lock()
                } label: {
                    Image(systemName: "lock")
                        .frame(width: 24, height: 24)
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
                .keyboardShortcut("l", modifiers: .command)
                .help("Verrouiller (⌘L)")
            }
            HStack(spacing: 10) {
                searchField
                Button {
                    sheet = .newSecret(importMode: false)
                } label: {
                    Label("Nouveau secret", systemImage: "plus")
                }
                .buttonStyle(BrandButtonStyle())
                .keyboardShortcut("n", modifiers: .command)
                .help("Nouveau secret (⌘N)")
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 26)
        .padding(.bottom, 14)
    }

    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Rechercher un secret", text: $query)
                .textFieldStyle(.plain)
                .focused($searchFocused)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .help("Effacer la recherche")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.cardWash, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(searchFocused ? Color.brand : Color.primary.opacity(0.12),
                                                          lineWidth: searchFocused ? 1.5 : 1))
    }

    private var environmentBinding: Binding<String> {
        Binding(
            get: { vault.selectedEnvironment?.name ?? StandardEnvironment.prod },
            set: { name in
                if let env = vault.environments.first(where: { $0.name == name }) {
                    vault.makeEnvironmentActive(env)
                }
            }
        )
    }

    // MARK: Liste

    @ViewBuilder
    private var content: some View {
        if vault.secrets.isEmpty {
            ContentUnavailableView {
                Label {
                    Text("Aucun secret en \(vault.selectedEnvironment?.name ?? StandardEnvironment.prod)")
                } icon: {
                    Image(systemName: "key").foregroundStyle(Color.brand.opacity(0.6))
                }
            } description: {
                Text("Ajoutez une clé, ou importez un fichier .env.")
            } actions: {
                Button("Importer un .env…") { sheet = .newSecret(importMode: true) }
            }
        } else if filtered.isEmpty {
            ContentUnavailableView.search(text: query)
        } else {
            listView
        }
    }

    private var listView: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Text("Nom").frame(width: Self.nameColumnWidth, alignment: .leading)
                Text("Valeur").frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 30)
            .padding(.vertical, 6)
            Divider()
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 1) {
                        ForEach(filtered) { secret in
                            SecretRow(
                                secret: secret,
                                nameWidth: Self.nameColumnWidth,
                                isSelected: selection == secret.id,
                                revealedValue: revealed[secret.id],
                                onSelect: {
                                    selection = secret.id
                                    listFocused = true
                                },
                                onToggleReveal: { toggleReveal(secret) },
                                onCopy: { copy(secret, $0) },
                                onEdit: { sheet = .editSecret(secret) },
                                onDelete: { secretToDelete = secret }
                            )
                            .id(secret.id)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 6)
                }
                .onChange(of: selection) { _, id in
                    if let id { proxy.scrollTo(id) }
                }
            }
        }
        .focusable()
        .focused($listFocused)
        .focusEffectDisabled()
        .onKeyPress(.downArrow) {
            moveSelection(1)
            return .handled
        }
        .onKeyPress(.upArrow) {
            moveSelection(-1)
            return .handled
        }
        .onKeyPress(.return) {
            guard let secret = selectedSecret else { return .ignored }
            copy(secret, .value)
            return .handled
        }
        .onKeyPress(.space) {
            guard let secret = selectedSecret else { return .ignored }
            toggleReveal(secret)
            return .handled
        }
        .onDeleteCommand {
            if let secret = selectedSecret { secretToDelete = secret }
        }
    }

    // MARK: Détail

    @ViewBuilder
    private var detailPanel: some View {
        if let secret = selectedSecret {
            SecretInspector(
                secret: secret,
                revealedValue: revealed[secret.id],
                onToggleReveal: { toggleReveal(secret) },
                onCopy: { copy(secret, $0) },
                onEdit: { sheet = .editSecret(secret) },
                onDelete: { secretToDelete = secret },
                onMoved: { selection = nil }
            )
        } else if !vault.secrets.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "key")
                    .font(.system(size: 30))
                    .foregroundStyle(Color.brand.opacity(0.5))
                Text("Sélectionnez un secret")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Color.clear
        }
    }

    // MARK: Barre d'outils

    private var moreMenu: some View {
        Menu {
            Button("Importer un fichier .env…") { sheet = .newSecret(importMode: true) }
            Button("Exporter…") { sheet = .export }
                .keyboardShortcut("e", modifiers: [.command, .shift])
            Button("Restaurer une archive…") { sheet = .restore }
            Divider()
            Button("Copier tout en .env") {
                vault.copyEnvFile()
                flash("Copié · effacé du presse-papiers dans \(Int(vault.clipboardClearSeconds)) s")
            }
            Button("Historique d'activité…") { sheet = .activity }
            Divider()
            Button("Réglages…") {
                NSApp.activate(ignoringOtherApps: true)
                openSettings()
            }
        } label: {
            Image(systemName: "ellipsis.circle")
                .frame(width: 24, height: 24)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .foregroundStyle(.secondary)
        .fixedSize()
        .help("Importer, exporter, historique, réglages")
    }

    // MARK: Actions

    private func toggleReveal(_ secret: SecretSummary) {
        if revealed[secret.id] != nil {
            revealed[secret.id] = nil
        } else if let value = vault.value(of: secret) {
            revealed[secret.id] = value
        }
    }

    private func moveSelection(_ delta: Int) {
        let list = filtered
        guard !list.isEmpty else { return }
        guard let current = list.firstIndex(where: { $0.id == selection }) else {
            selection = (delta > 0 ? list.first : list.last)?.id
            return
        }
        selection = list[min(max(current + delta, 0), list.count - 1)].id
    }

    private func copy(_ secret: SecretSummary, _ format: VaultViewModel.CopyFormat) {
        vault.copyToClipboard(secret, format: format)
        flash("Copié · effacé du presse-papiers dans \(Int(vault.clipboardClearSeconds)) s")
    }

    private func flash(_ message: String) {
        toast = message
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.8))
            if toast == message { toast = nil }
        }
    }
}

// MARK: - Ligne de secret

private struct SecretRow: View {
    let secret: SecretSummary
    let nameWidth: CGFloat
    let isSelected: Bool
    let revealedValue: String?
    let onSelect: () -> Void
    let onToggleReveal: () -> Void
    let onCopy: (VaultViewModel.CopyFormat) -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var hovering = false

    private var isRevealed: Bool { revealedValue != nil }

    var body: some View {
        HStack(spacing: 10) {
            Text(secret.name)
                .font(.secretNameCompact)
                .lineLimit(1)
                .frame(width: nameWidth, alignment: .leading)
            Text(revealedValue ?? Mask.text)
                .font(.secretValueCompact)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) {
                Button(action: onToggleReveal) {
                    Image(systemName: isRevealed ? "eye.slash" : "eye")
                }
                .help(isRevealed ? "Masquer la valeur" : "Afficher la valeur")
                Button {
                    onCopy(.value)
                } label: {
                    Image(systemName: "doc.on.doc")
                }
                .help("Copier la valeur")
            }
            .buttonStyle(.borderless)
            .foregroundStyle(isSelected ? Color.brand : Color.secondary)
            .opacity(showActions ? 1 : 0)
            .allowsHitTesting(showActions)
        }
        .padding(.horizontal, 12)
        .frame(height: 30)
        .background(rowBackground, in: RoundedRectangle(cornerRadius: 6))
        .help(secret.description ?? "")
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .onTapGesture(perform: onSelect)
        .contextMenu {
            Button("Copier la valeur") { onCopy(.value) }
            Button("Copier NOM=valeur") { onCopy(.dotenvLine) }
            Button(isRevealed ? "Masquer la valeur" : "Afficher la valeur", action: onToggleReveal)
            Button("Modifier…", action: onEdit)
            Divider()
            Button("Supprimer…", role: .destructive, action: onDelete)
        }
    }

    private var showActions: Bool { isSelected || hovering || isRevealed }

    private var rowBackground: Color {
        if isSelected { return Color.brand.opacity(0.16) }
        return hovering ? Color.primary.opacity(0.05) : Color.clear
    }
}

// MARK: - Détail d'un secret

struct SecretInspector: View {
    @Environment(VaultViewModel.self) private var vault
    let secret: SecretSummary
    let revealedValue: String?
    let onToggleReveal: () -> Void
    let onCopy: (VaultViewModel.CopyFormat) -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onMoved: () -> Void

    private var isRevealed: Bool { revealedValue != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(secret.name)
                .font(.system(.headline, design: .monospaced))
                .textSelection(.enabled)
                .lineLimit(2)

            field("Valeur") {
                HStack(alignment: .top, spacing: 6) {
                    Text(revealedValue ?? Mask.text)
                        .font(.secretValue)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button(action: onToggleReveal) {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(Color.brand)
                    .help(isRevealed ? "Masquer la valeur" : "Afficher la valeur")
                }
                .padding(8)
                .background(Color.brand.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
            }

            field("Environnement") {
                EnvironmentSwitch(selection: Binding(
                    get: { vault.selectedEnvironment?.name ?? StandardEnvironment.prod },
                    set: { name in
                        guard name != vault.selectedEnvironment?.name else { return }
                        vault.moveSecret(secret, toEnvironmentName: name)
                        onMoved()
                    }
                ))
            }

            field("Note") {
                Text(secret.description?.isEmpty == false ? secret.description! : "Aucune note")
                    .foregroundStyle(secret.description?.isEmpty == false ? .primary : .secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer(minLength: 8)

            VStack(spacing: 8) {
                Button { onCopy(.value) } label: {
                    Label("Copier la valeur", systemImage: "doc.on.doc")
                }
                .buttonStyle(BrandButtonStyle(fullWidth: true))
                Button { onCopy(.dotenvLine) } label: {
                    Label("Copier NOM=valeur", systemImage: "text.alignleft")
                }
                .buttonStyle(SoftButtonStyle())
                Button(action: onEdit) {
                    Label("Modifier…", systemImage: "pencil")
                }
                .buttonStyle(SoftButtonStyle())
                Divider().padding(.vertical, 2)
                Button(role: .destructive, action: onDelete) {
                    Label("Supprimer le secret", systemImage: "trash")
                }
                .buttonStyle(SoftButtonStyle(role: .destructive))
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 28)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func field<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            content()
        }
    }
}
