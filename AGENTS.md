# KeyVault — notes pour les agents

Gestionnaire personnel de secrets pour macOS (SwiftUI, barre des menus). Usage privé, jamais publié.

## Périmètre

- Projets > environnements > secrets, chiffrés (AES-256-GCM, clé dans le trousseau).
- Deux environnements par projet : `Dev` et `Prod` (`StandardEnvironment`). À l'import, un nom contenant sandbox, dev, test, local, staging, debug ou demo va en `Dev`, le reste en `Prod`.
- Pas de catégories de secrets, pas de dossier lié : l'interface ne les montre plus.
- Les listes ne contiennent que des `SecretSummary` (nom, note) : la valeur est déchiffrée à la demande (`Vault.get`, `VaultViewModel.value(of:)`), jamais gardée en mémoire dans les listes.
- Interface en français uniquement (textes écrits directement dans le code, pas de `Localizable.strings`).
- Import : `.env`, `.txt`, `.md` (`EnvFileFormat.parse(content:fileExtension:)`).
- Export : `.env`, `.txt` (un environnement, en clair) et archive chiffrée du coffre entier.
- Sauvegardes automatiques (instantanés), verrouillage Touch ID.
- Hors périmètre, supprimés : CLI `keyvault`, serveur MCP, accès des agents IA, release, Homebrew, mises à jour.

## Code

- `Sources/KeyVaultCore` : coffre, stockage SQLite direct (`Storage/SQLiteDatabase.swift`, aucune dépendance), crypto, formats d'import/export, sauvegardes.
- `Sources/KeyVaultApp` : application SwiftUI.
- `Tests/KeyVaultCoreTests` : tests du cœur (`swift test`, macOS uniquement).
- Schéma versionné par `PRAGMA user_version` (`VaultStoreMigrations`). Les colonnes SQLite `agent_access`, `agent`, `peer_team` et `projects.path` restent dans le schéma mais ne sont plus lues par l'interface.
- `Sources/KeyVaultApp/Views` : `MainWindow` (fenêtre à trois zones), `VaultPopover` (barre des menus), `SettingsView` (⌘,), `SearchResultsView` (recherche dans tous les projets), `Sheets` (ajout, projet).

## Contraintes

- Ne jamais écrire de valeur de secret dans les logs ni les messages d'erreur.
- Identifiant de trousseau `com.keyvault.vault` et dossier du coffre `KeyVault` : ne pas les renommer sans migration.
- Le conteneur Linux ne compile pas ce projet (CryptoKit, Security, AppKit) : compiler et tester sur macOS.
