# KeyVault — notes pour les agents

Gestionnaire personnel de secrets pour macOS (SwiftUI, barre des menus). Usage privé, jamais publié.

## Périmètre

- Projets > environnements > secrets, chiffrés (AES-256-GCM, clé dans le trousseau).
- Import : `.env`, `.txt`, `.md` (`EnvFileFormat.parse(content:fileExtension:)`).
- Export : `.env`, `.txt` (un environnement, en clair) et archive chiffrée du coffre entier.
- Sauvegardes automatiques (instantanés), journal d'activité, verrouillage Touch ID.
- Hors périmètre, supprimés : CLI `lokalite`, serveur MCP, accès des agents IA, release, Homebrew, mises à jour.

## Code

- `Sources/LokaliteCore` : coffre, stockage GRDB, crypto, formats d'import/export, sauvegardes.
- `Sources/LokaliteApp` : application SwiftUI.
- `Tests/LokaliteCoreTests` : tests du cœur (`swift test`, macOS uniquement).
- Les colonnes SQLite `agent_access`, `agent`, `peer_team` restent dans le schéma (migrations) mais ne sont plus lues.

## Contraintes

- Ne jamais écrire de valeur de secret dans les logs ni les messages d'erreur.
- Ne pas renommer l'identifiant de trousseau ni le dossier du coffre (`Lokalite`) : cela casserait le coffre existant.
- Le conteneur Linux ne compile pas ce projet (CryptoKit, Security, AppKit) : compiler et tester sur macOS.
