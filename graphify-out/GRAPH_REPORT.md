# Graph Report - KeyVault  (2026-12-02)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 956 nodes · 2611 edges · 35 communities (27 shown, 8 thin omitted)
- Extraction: 85% EXTRACTED · 15% INFERRED · 0% AMBIGUOUS · INFERRED: 380 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `5542b10c`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Community 0
- Community 1
- Community 2
- Community 3
- Community 4
- Community 5
- Community 6
- Community 7
- Community 8
- Community 9
- Community 10
- Community 11
- Community 12
- Community 13
- Community 14
- Community 15
- Community 16
- Community 17
- Community 18
- Community 19
- Community 20
- Community 21
- Community 22
- Community 23
- Community 25
- Community 27
- Community 28
- Community 29
- Community 30
- Community 31
- Community 32
- Community 33
- Community 34

## God Nodes (most connected - your core abstractions)
1. `Vault` - 97 edges
2. `VaultViewModel` - 86 edges
3. `VaultError` - 58 edges
4. `VaultStore` - 54 edges
5. `Secret` - 40 edges
6. `Project` - 39 edges
7. `VaultArchivePayload` - 30 edges
8. `VaultPopover` - 26 edges
9. `SecretsPane` - 25 edges
10. `SecretValueRecord` - 25 edges

## Surprising Connections (you probably didn't know these)
- `VaultArchiveTests` --calls--> `ExportKDFParameters`  [INFERRED]
  Tests/KeyVaultCoreTests/VaultArchiveTests.swift → Sources/KeyVaultCore/Crypto/VaultCrypto.swift
- `.filtered` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/MainWindow.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.selectedSecret` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/MainWindow.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.filtered` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/VaultPopover.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.sections` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/VaultPopover.swift → Sources/KeyVaultApp/VaultViewModel.swift

## Import Cycles
- None detected.

## Communities (35 total, 8 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.06
Nodes (21): ServiceManagement, LoginItemController, .isEnabled, SessionPolicy, VaultViewModel, .activeEnvironmentName, .appearanceMode, .clipboardClearSeconds (+13 more)

### Community 1 - "Community 1"
Cohesion: 0.06
Nodes (27): RestoreView, .body, .errorText, .openView, .overwriteKeys, ArchiveEnvironment, ArchiveError, corrupted (+19 more)

### Community 2 - "Community 2"
Cohesion: 0.07
Nodes (17): Foundation, GRDB, Security, ActivityLogRecord, ConfigRecord, EnvironmentRecord, SecretRecord, SecretValueRecord (+9 more)

### Community 3 - "Community 3"
Cohesion: 0.06
Nodes (17): ActivityFilter, .isEmpty, ActivityLogEntry, AccessSource, app, Action, created, deleted (+9 more)

### Community 4 - "Community 4"
Cohesion: 0.06
Nodes (12): argon2, CryptoKit, KeyVaultCore, ExportKDFParameters, VaultCrypto, KeychainStore, ProjectModelTests, VaultConfigurationTests (+4 more)

### Community 5 - "Community 5"
Cohesion: 0.09
Nodes (6): SnapshotInfo, .id, SnapshotPolicy, SnapshotStore, AutomaticBackupVaultTests, SnapshotStoreTests

### Community 6 - "Community 6"
Cohesion: 0.09
Nodes (8): EnvExportFormat, env, .fileExtension, txt, EnvFileFormat, EnvFileFormatTests, TextImportExportTests, VaultArchiveVaultTests

### Community 7 - "Community 7"
Cohesion: 0.07
Nodes (11): Carbon.HIToolbox, AppPreferences, .appearanceMode, .clipboardClearSeconds, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds, GlobalHotkeyManager (+3 more)

### Community 8 - "Community 8"
Cohesion: 0.08
Nodes (22): NewSecretSheet, .canSubmit, .importForm, .pairs, .singleForm, .statusByName, .submitTitle, ImportItemKey (+14 more)

### Community 9 - "Community 9"
Cohesion: 0.05
Nodes (36): CodingKeys, accessedAt, action, environmentName, id, projectName, secretName, source (+28 more)

### Community 10 - "Community 10"
Cohesion: 0.10
Nodes (5): AtomicFileWriter, AtomicWriteError, .errorDescription, AtomicFileWriterTests, CriticalFlowTests

### Community 11 - "Community 11"
Cohesion: 0.09
Nodes (19): Kind, archive, envFile, .id, projectTxt, txtFile, Mode, .id (+11 more)

### Community 12 - "Community 12"
Cohesion: 0.11
Nodes (16): .body, .header, .body, .body, BrandButtonStyle, CopiedToast, .body, EnvironmentPill (+8 more)

### Community 14 - "Community 14"
Cohesion: 0.09
Nodes (22): VaultError, databaseError, decryptionFailed, encryptionFailed, environmentAlreadyExists, environmentContainsSecrets, environmentNotFound, .errorDescription (+14 more)

### Community 15 - "Community 15"
Cohesion: 0.16
Nodes (10): VaultPopover, .body, .filtered, .keyHints, .list, .searchBar, .sections, .selectedSecret (+2 more)

### Community 16 - "Community 16"
Cohesion: 0.16
Nodes (4): Vault, .isLocked, .key, .store

### Community 17 - "Community 17"
Cohesion: 0.11
Nodes (18): GRAPHIFY_FORCE, jobs, update-graph, name, on, push, permissions, contents (+10 more)

### Community 18 - "Community 18"
Cohesion: 0.16
Nodes (8): AppKit, LocalAuthentication, NSView, ProjectSheet, .body, .trimmedName, SwiftUI, SymbolPicker

### Community 19 - "Community 19"
Cohesion: 0.16
Nodes (10): SecretsPane, .content, .detailPanel, .filtered, .listView, .moreMenu, .searchField, .selectedSecret (+2 more)

### Community 20 - "Community 20"
Cohesion: 0.19
Nodes (11): ProjectRow, .background, .body, ProjectSidebar, .body, SecretInspector, .body, SecretRow (+3 more)

### Community 21 - "Community 21"
Cohesion: 0.16
Nodes (13): LockedView, .body, MainSheet, activity, editProject, editSecret, export, .id (+5 more)

### Community 22 - "Community 22"
Cohesion: 0.14
Nodes (13): runs-on, steps, jobs, build-and-test, name, on, pull_request, push (+5 more)

### Community 23 - "Community 23"
Cohesion: 0.16
Nodes (7): ClipboardController, CopyFormat, dotenvLine, exportLine, value, EditSecretSheet, Secret

### Community 27 - "Community 27"
Cohesion: 0.24
Nodes (4): ActivitySheet, .body, Color, .brandGradient

### Community 28 - "Community 28"
Cohesion: 0.25
Nodes (4): KeyVaultApp, .body, MenuBarIcon, .body

### Community 29 - "Community 29"
Cohesion: 0.25
Nodes (7): ExportView, .archiveSection, .body, .canExport, .envSection, .formView, .passphraseProblem

### Community 30 - "Community 30"
Cohesion: 0.28
Nodes (7): GeneralSettings, .appVersion, .body, SecuritySettings, .body, SettingsView, .body

## Knowledge Gaps
- **151 isolated node(s):** `ServiceManagement`, `.isEnabled`, `.activeEnvironmentName`, `.appearanceMode`, `.clipboardClearSeconds` (+146 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 249 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `String` connect `Community 13` to `Community 0`, `Community 1`, `Community 2`, `Community 3`, `Community 4`, `Community 5`, `Community 6`, `Community 7`, `Community 8`, `Community 9`, `Community 10`, `Community 11`, `Community 12`, `Community 14`, `Community 15`, `Community 16`, `Community 18`, `Community 19`, `Community 20`, `Community 21`, `Community 23`, `Community 24`, `Community 25`, `Community 26`, `Community 27`, `Community 29`, `Community 30`, `Community 31`, `Community 32`?**
  _High betweenness centrality (0.533) - this node is a cross-community bridge._
- **Are the 17 inferred relationships involving `VaultViewModel` (e.g. with `AppDelegate` and `AppPreferences`) actually correct?**
  _`VaultViewModel` has 17 INFERRED edges - model-reasoned connections that need verification._
- **What connects `ServiceManagement`, `.isEnabled`, `.activeEnvironmentName` to the rest of the system?**
  _151 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.05995410212277682 - nodes in this community are weakly interconnected._
- **Why does `VaultViewModel` connect `Community 0` to `Community 1`, `Community 3`, `Community 5`, `Community 7`, `Community 11`, `Community 13`, `Community 15`, `Community 18`, `Community 19`, `Community 20`, `Community 23`, `Community 29`?**
  _High betweenness centrality (0.133) - this node is a cross-community bridge._
- **Are the 9 inferred relationships involving `VaultStore` (e.g. with `.makeVault()` and `.makeVault()`) actually correct?**
  _`VaultStore` has 9 INFERRED edges - model-reasoned connections that need verification._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.06 - nodes in this community are weakly interconnected._