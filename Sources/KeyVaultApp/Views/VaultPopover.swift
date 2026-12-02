import AppKit
import SwiftUI
import KeyVaultCore

/// Liste rapide de la barre des menus : trouver un secret, le copier.
struct VaultPopover: View {
    @Environment(VaultViewModel.self) private var vault
    @Environment(\.openWindow) private var openWindow
    @State private var query = ""
    @State private var selectedIndex = 0
    @State private var revealedID: SecretSummary.ID?
    @State private var revealedValue: String?
    @State private var envCopied = false
    @FocusState private var searchFocused: Bool

    // MARK: Données

    private var filtered: [SecretSummary] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return vault.secrets }
        return vault.secrets.filter {
            $0.name.lowercased().contains(q) || ($0.description?.lowercased().contains(q) ?? false)
        }
    }

    private var sections: [(title: String, secrets: [SecretSummary])] {
        guard query.trimmingCharacters(in: .whitespaces).isEmpty else {
            return [("Résultats", filtered)]
        }
        let recents = vault.recentSecretNames.compactMap { name in
            vault.secrets.first { $0.name == name }
        }
        guard !recents.isEmpty else { return [("Tous", vault.secrets)] }
        let recentNames = Set(recents.map(\.name))
        let others = vault.secrets.filter { !recentNames.contains($0.name) }
        var result = [("Récents", recents)]
        if !others.isEmpty { result.append(("Tous", others)) }
        return result
    }

    private var visibleSecrets: [SecretSummary] { sections.flatMap(\.secrets) }

    private var selectedSecret: SecretSummary? {
        let list = visibleSecrets
        guard !list.isEmpty else { return nil }
        return list[min(max(selectedIndex, 0), list.count - 1)]
    }

    // MARK: Corps

    var body: some View {
        VStack(spacing: 0) {
            if let message = vault.errorMessage {
                errorBanner(message)
                Divider()
            }
            if vault.isLocked {
                lockedView
            } else {
                unlockedView
            }
        }
        .frame(width: 360, height: 440, alignment: .top)
        .background(Color.canvasWash)
        .tint(.brand)
        .preferredColorScheme(vault.colorScheme)
        .onAppear {
            revealedID = nil
            revealedValue = nil
            selectedIndex = 0
            vault.unlock()
            if !vault.isLocked { Task { @MainActor in searchFocused = true } }
        }
        .onChange(of: vault.isLocked) { _, locked in
            if !locked { Task { @MainActor in searchFocused = true } }
        }
        .onDisappear {
            revealedID = nil
            revealedValue = nil
        }
    }

    // Les erreurs s'affichent dans le popover : une alerte le fermerait aussitôt.
    private func errorBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.red)
            Text(message)
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                vault.errorMessage = nil
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("Fermer l'erreur")
        }
        .padding(12)
        .background(Color.red.opacity(0.1))
    }

    private var lockedView: some View {
        VStack(spacing: 14) {
            Image(systemName: "lock.fill")
                .font(.system(size: 34))
                .foregroundStyle(.secondary)
            Text("KeyVault est verrouillé")
                .font(.headline)
            Button("Déverrouiller") { vault.unlock() }
                .buttonStyle(BrandButtonStyle())
                .keyboardShortcut(.defaultAction)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var unlockedView: some View {
        VStack(spacing: 0) {
            header
            searchBar
            Divider()
            list
            Divider()
            keyHints
            Divider()
            footer
        }
    }

    // MARK: En-tête

    private var header: some View {
        HStack(spacing: 8) {
            Menu {
                ForEach(vault.projects) { project in
                    Button {
                        vault.selectProject(project)
                    } label: {
                        Label(project.name, systemImage: project.icon ?? "folder")
                    }
                }
            } label: {
                Label(vault.selectedProject?.name ?? "Aucun projet",
                      systemImage: vault.selectedProject?.icon ?? "folder")
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.primary)
                    .lineLimit(1)
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
            .help("Changer de projet")

            Spacer(minLength: 8)

            EnvironmentSwitch(selection: Binding(
                get: { vault.selectedEnvironment?.name ?? StandardEnvironment.prod },
                set: { name in
                    if let env = vault.environments.first(where: { $0.name == name }) {
                        vault.makeEnvironmentActive(env)
                    }
                }
            ))
            .frame(width: 112)
            .help("Environnement affiché")

            Button {
                openManageWindow()
            } label: {
                Image(systemName: "arrow.up.forward.app")
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .help("Ouvrir la fenêtre KeyVault (⌘O)")
            .keyboardShortcut("o", modifiers: .command)

            Button {
                vault.lock()
            } label: {
                Image(systemName: "lock")
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .help("Verrouiller (⌘L)")
            .keyboardShortcut("l", modifiers: .command)
        }
        .padding(.horizontal, 10)
        .padding(.top, 10)
        .padding(.bottom, 2)
    }

    private var searchBar: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Rechercher un secret", text: $query)
                .textFieldStyle(.plain)
                .focused($searchFocused)
                .onKeyPress(.downArrow) {
                    moveSelection(1)
                    return .handled
                }
                .onKeyPress(.upArrow) {
                    moveSelection(-1)
                    return .handled
                }
                .onKeyPress(keys: [.return], phases: .down) { press in
                    guard let secret = selectedSecret else { return .ignored }
                    if press.modifiers.contains(.command) {
                        toggleReveal(secret)
                        return .handled
                    }
                    let format: VaultViewModel.CopyFormat = if press.modifiers.contains(.option) {
                        .dotenvLine
                    } else if press.modifiers.contains(.control) {
                        .exportLine
                    } else {
                        .value
                    }
                    vault.copyToClipboard(secret, format: format)
                    closePopover()
                    return .handled
                }
                .onKeyPress(.space) {
                    guard query.isEmpty, let secret = selectedSecret else { return .ignored }
                    toggleReveal(secret)
                    return .handled
                }
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
                .help("Effacer la recherche")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8))
        .padding(10)
        .onChange(of: query) { _, _ in selectedIndex = 0 }
    }

    // MARK: Liste

    @ViewBuilder
    private var list: some View {
        if vault.secrets.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "key")
                    .font(.system(size: 28))
                    .foregroundStyle(.secondary)
                Text("Aucun secret en \(vault.selectedEnvironment?.name ?? StandardEnvironment.prod)")
                    .foregroundStyle(.secondary)
                Button("Ajouter un secret") { openManageWindow(addingSecret: true) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if filtered.isEmpty {
            Text("Aucun résultat pour « \(query) »")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            let current = selectedSecret?.id
            let sectionList = sections
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 2, pinnedViews: []) {
                        ForEach(Array(sectionList.enumerated()), id: \.offset) { _, section in
                            Text(section.title.uppercased())
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 16)
                                .padding(.top, 8)
                                .padding(.bottom, 2)
                            ForEach(section.secrets) { secret in
                                row(secret, isSelected: secret.id == current)
                                    .id(secret.id)
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 8)
                }
                .onChange(of: selectedIndex) { _, _ in
                    if let id = selectedSecret?.id { proxy.scrollTo(id) }
                }
            }
        }
    }

    private func row(_ secret: SecretSummary, isSelected: Bool) -> some View {
        let isRevealed = revealedID == secret.id
        return HStack(spacing: 10) {
            Image(systemName: "key.fill")
                .font(.caption)
                .foregroundStyle(isSelected ? Color.white : Color.brand)
                .frame(width: 22, height: 22)
                .background((isSelected ? Color.white : Color.brand).opacity(0.18), in: RoundedRectangle(cornerRadius: 6))
            VStack(alignment: .leading, spacing: 1) {
                Text(secret.name)
                    .font(.secretNameCompact)
                    .lineLimit(1)
                if isRevealed {
                    Text(revealedValue ?? "")
                        .font(.secretValueCompact)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .opacity(0.8)
                } else if let note = secret.description, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .lineLimit(1)
                        .opacity(0.75)
                }
            }
            Spacer(minLength: 4)
            if isSelected {
                Button {
                    toggleReveal(secret)
                } label: {
                    Image(systemName: isRevealed ? "eye.slash" : "eye")
                }
                .buttonStyle(.borderless)
                .help(isRevealed ? "Masquer la valeur" : "Afficher la valeur")
                Text("⏎ Copier")
                    .font(.caption)
                    .opacity(0.85)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .foregroundStyle(isSelected ? Color.white : Color.primary)
        .background(isSelected ? Color.brand : Color.clear, in: RoundedRectangle(cornerRadius: 8))
        .contentShape(Rectangle())
        .onHover { hovering in
            if hovering, let index = visibleSecrets.firstIndex(where: { $0.id == secret.id }) {
                selectedIndex = index
            }
        }
        .onTapGesture { copyFromClick(secret) }
    }

    // MARK: Pied

    private var keyHints: some View {
        HStack(spacing: 14) {
            hint("⏎", "Copier")
            hint("⌥⏎", "NOM=valeur")
            hint("⌘⏎", "Afficher")
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity)
    }

    private func hint(_ keys: String, _ label: String) -> some View {
        HStack(spacing: 4) {
            Text(keys)
                .padding(.horizontal, 4)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 4))
            Text(label)
        }
        .fixedSize()
    }

    private var footer: some View {
        HStack {
            Button {
                vault.copyEnvFile()
                envCopied = true
                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(1.4))
                    envCopied = false
                }
            } label: {
                Text(envCopied ? "Copié" : "Copier tout en .env")
            }
            .buttonStyle(.borderless)
            .disabled(vault.secrets.isEmpty)
            Spacer()
            Button("Ouvrir KeyVault") { openManageWindow() }
                .buttonStyle(.borderless)
        }
        .foregroundStyle(Color.brand)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
    }

    // MARK: Actions

    private func moveSelection(_ delta: Int) {
        let count = visibleSecrets.count
        guard count > 0 else { return }
        selectedIndex = min(max(selectedIndex + delta, 0), count - 1)
    }

    private func toggleReveal(_ secret: SecretSummary) {
        if revealedID == secret.id {
            revealedID = nil
            revealedValue = nil
        } else if let value = vault.value(of: secret) {
            revealedID = secret.id
            revealedValue = value
        }
    }

    private func copyFromClick(_ secret: SecretSummary) {
        let flags = NSApp.currentEvent?.modifierFlags ?? []
        let format: VaultViewModel.CopyFormat
        if flags.contains(.option) {
            format = .dotenvLine
        } else if flags.contains(.control) {
            format = .exportLine
        } else {
            format = .value
        }
        vault.copyToClipboard(secret, format: format)
        closePopover()
    }

    private func closePopover() {
        NSApp.windows
            .filter { $0.isVisible && !$0.styleMask.contains(.titled) }
            .forEach { $0.orderOut(nil) }
    }

    // La demande est posée avant d'ouvrir la fenêtre : une fenêtre neuve la lit à son
    // apparition, une fenêtre déjà ouverte réagit au changement.
    private func openManageWindow(addingSecret: Bool = false) {
        if addingSecret { vault.pendingAddSecret = true }
        closePopover()
        NSApp.activate(ignoringOtherApps: true)
        openWindow(id: "main")
    }
}
