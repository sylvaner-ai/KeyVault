import SwiftUI
import KeyVaultCore

/// Réglages de l'application (⌘,), en trois onglets.
struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralSettings()
                .tabItem { Label("Général", systemImage: "gearshape") }
            SecuritySettings()
                .tabItem { Label("Sécurité", systemImage: "lock") }
            BackupSettings()
                .tabItem { Label("Sauvegardes", systemImage: "clock.arrow.circlepath") }
        }
        .frame(width: 520, height: 440)
        .tint(.brand)
    }
}

// MARK: - Général

private struct GeneralSettings: View {
    @Environment(VaultViewModel.self) private var vault

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    }

    var body: some View {
        Form {
            Section {
                Toggle("Ouvrir au démarrage", isOn: Binding(
                    get: { vault.launchAtLogin },
                    set: { vault.launchAtLogin = $0 }
                ))
                Picker("Apparence", selection: Binding(
                    get: { vault.appearanceMode },
                    set: { vault.appearanceMode = $0 }
                )) {
                    Text("Système").tag("system")
                    Text("Clair").tag("light")
                    Text("Sombre").tag("dark")
                }
                Picker("Raccourci global", selection: Binding(
                    get: { vault.hotkeyShortcutID },
                    set: { vault.hotkeyShortcutID = $0 }
                )) {
                    ForEach(GlobalHotkeyManager.Shortcut.allOptions, id: \.id) { shortcut in
                        Text(shortcut.id == "disabled" ? "Désactivé" : shortcut.displayName).tag(shortcut.id)
                    }
                }
            } footer: {
                Text("Le raccourci ouvre la liste des secrets depuis n'importe quelle application.")
            }

            Section("À propos") {
                LabeledContent("Version", value: appVersion)
                if VaultConfiguration.isDevelopmentBuild {
                    Text("Version de développement : elle utilise un coffre distinct de l'application de production.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Sécurité

private struct SecuritySettings: View {
    @Environment(VaultViewModel.self) private var vault
    @State private var sessionTimeoutSeconds: Double = 300
    @State private var clipboardClearSeconds: Double = 30

    var body: some View {
        Form {
            Section {
                Picker("Verrouillage automatique", selection: $sessionTimeoutSeconds) {
                    Text("1 minute").tag(60.0)
                    Text("5 minutes").tag(300.0)
                    Text("15 minutes").tag(900.0)
                    Text("1 heure").tag(3600.0)
                    Text("Jamais").tag(0.0)
                }
                Picker("Vider le presse-papiers après", selection: $clipboardClearSeconds) {
                    Text("15 secondes").tag(15.0)
                    Text("30 secondes").tag(30.0)
                    Text("1 minute").tag(60.0)
                    Text("5 minutes").tag(300.0)
                }
            } footer: {
                Text(sessionTimeoutSeconds == 0
                     ? "Le coffre reste déverrouillé tant que KeyVault est ouvert."
                     : "Le coffre se verrouille après une période d'inactivité. Les valeurs ne sont jamais écrites dans les journaux.")
            }

            Section {
                Button {
                    vault.lock()
                } label: {
                    Label("Verrouiller maintenant", systemImage: "lock")
                }
                .disabled(vault.isLocked)
            }
        }
        .formStyle(.grouped)
        .onAppear {
            sessionTimeoutSeconds = vault.sessionTimeoutSeconds
            clipboardClearSeconds = vault.clipboardClearSeconds
        }
        .onChange(of: sessionTimeoutSeconds) { _, newValue in vault.sessionTimeoutSeconds = newValue }
        .onChange(of: clipboardClearSeconds) { _, newValue in vault.clipboardClearSeconds = newValue }
    }
}

// MARK: - Sauvegardes

private struct BackupSettings: View {
    @Environment(VaultViewModel.self) private var vault
    @State private var restoringBackup: VaultArchivePayload?
    @State private var showingExport = false
    @State private var showingRestoreFile = false

    var body: some View {
        Group {
            if vault.isLocked {
                ContentUnavailableView {
                    Label("Coffre verrouillé", systemImage: "lock")
                } description: {
                    Text("Déverrouillez KeyVault pour gérer les sauvegardes.")
                } actions: {
                    Button("Déverrouiller") { vault.unlock() }
                        .buttonStyle(BrandButtonStyle())
                }
            } else {
                form
            }
        }
        .onAppear { vault.reloadBackups() }
        .onChange(of: vault.isLocked) { _, locked in if !locked { vault.reloadBackups() } }
        .sheet(isPresented: Binding(
            get: { restoringBackup != nil },
            set: { if !$0 { restoringBackup = nil } }
        )) {
            if let restoringBackup {
                RestoreView(preloaded: restoringBackup).environment(vault)
            }
        }
        .sheet(isPresented: $showingExport) { ArchiveExportView().environment(vault) }
        .sheet(isPresented: $showingRestoreFile) { RestoreView().environment(vault) }
    }

    private var form: some View {
        Form {
            Section {
                Toggle("Sauvegarder avant toute suppression", isOn: Binding(
                    get: { vault.backupPolicy.enabled },
                    set: { vault.updateBackupPolicy(enabled: $0, retention: vault.backupPolicy.retention) }
                ))
                Stepper(value: Binding(
                    get: { vault.backupPolicy.retention },
                    set: { vault.updateBackupPolicy(enabled: vault.backupPolicy.enabled, retention: $0) }
                ), in: SnapshotPolicy.retentionRange) {
                    Text("Conserver les \(vault.backupPolicy.retention) dernières versions")
                }
                LabeledContent {
                    Button("Sauvegarder maintenant") { vault.backupNow() }
                } label: {
                    Text("Dernière sauvegarde")
                    Text(vault.backups.first.map {
                        $0.createdAt.formatted(date: .abbreviated, time: .shortened)
                    } ?? "Aucune")
                }
            } footer: {
                Text("Chiffrées avec la clé du coffre de ce Mac et stockées uniquement ici. Pour changer de Mac, exportez le coffre entier.")
            }

            if !vault.backups.isEmpty {
                Section("Versions") {
                    ForEach(vault.backups.prefix(vault.backupPolicy.retention)) { backup in
                        LabeledContent {
                            Button("Restaurer…") { restoringBackup = vault.readBackup(backup) }
                        } label: {
                            Text(backup.createdAt.formatted(date: .abbreviated, time: .standard))
                            Text(backup.reason.replacingOccurrences(of: "-", with: " "))
                        }
                    }
                }
            }

            Section("Archive complète") {
                LabeledContent {
                    Button("Exporter…") { showingExport = true }
                } label: {
                    Text("Exporter le coffre entier")
                    Text("Archive chiffrée par mot de passe.")
                }
                LabeledContent {
                    Button("Restaurer…") { showingRestoreFile = true }
                } label: {
                    Text("Restaurer une archive")
                    Text("Choisissez un fichier .keyvault.")
                }
            }
        }
        .formStyle(.grouped)
    }
}
