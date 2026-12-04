# Graph Report - KeyVault  (2026-12-04)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1006 nodes · 2657 edges · 48 communities (36 shown, 12 thin omitted)
- Extraction: 86% EXTRACTED · 14% INFERRED · 0% AMBIGUOUS · INFERRED: 360 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `582c2905`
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
- Community 24
- Community 25
- Community 26
- Community 27
- Community 28
- Community 29
- Community 30
- Community 31
- Community 32
- Community 33
- Community 34
- Community 35
- Community 36
- Community 37
- Community 38
- Community 39
- Community 40
- Community 41
- Community 42
- Community 43
- Community 44
- Community 45
- Community 46
- Community 47

## God Nodes (most connected - your core abstractions)
1. `VaultViewModel` - 95 edges
2. `Vault` - 84 edges
3. `VaultError` - 54 edges
4. `VaultStore` - 54 edges
5. `Project` - 42 edges
6. `VaultArchivePayload` - 33 edges
7. `SecretSummary` - 30 edges
8. `SecretsPane` - 30 edges
9. `ImportPlan` - 27 edges
10. `VaultPopover` - 26 edges

## Surprising Connections (you probably didn't know these)
- `VaultArchiveTests` --calls--> `ExportKDFParameters`  [INFERRED]
  Tests/KeyVaultCoreTests/VaultArchiveTests.swift → Sources/KeyVaultCore/Crypto/VaultCrypto.swift
- `.selectedSecret` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/MainWindow.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.selectedSecrets` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/MainWindow.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.filtered` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/VaultPopover.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.targetProjects` --references--> `Project`  [INFERRED]
  Sources/KeyVaultApp/VaultViewModel.swift → Sources/KeyVaultCore/Models/Project.swift

## Import Cycles
- None detected.

## Communities (48 total, 12 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.06
Nodes (10): .sections, EnvExportFormat, env, .fileExtension, txt, EnvFileFormat, EnvFileFormatTests, ProjectEnvFileTests (+2 more)

### Community 1 - "Community 1"
Cohesion: 0.05
Nodes (27): AppKit, CryptoKit, KeyVaultCore, LocalAuthentication, KeyVaultApp, .body, NSView, ArchiveExportView (+19 more)

### Community 2 - "Community 2"
Cohesion: 0.09
Nodes (21): ArchiveEnvironment, ArchiveError, corrupted, emptyPassphrase, .errorDescription, notAnArchive, snapshotUnreadable, unsafeParameters (+13 more)

### Community 3 - "Community 3"
Cohesion: 0.05
Nodes (24): HitGroup, HitRow, .body, SearchResultsView, .body, .content, .groups, .singleForm (+16 more)

### Community 4 - "Community 4"
Cohesion: 0.08
Nodes (6): SnapshotInfo, .id, SnapshotPolicy, SnapshotStore, AutomaticBackupVaultTests, SnapshotStoreTests

### Community 5 - "Community 5"
Cohesion: 0.10
Nodes (18): Data, .sqlValue, Int, .sqlValue, Optional, .sqlValue, SQLConvertible, SQLiteDatabase (+10 more)

### Community 6 - "Community 6"
Cohesion: 0.10
Nodes (5): EnvironmentRecord, ProjectRecord, .insertArguments, SecretRecord, VaultStore

### Community 7 - "Community 7"
Cohesion: 0.09
Nodes (7): SecretValueRecord, ProjectModelTests, VaultConfigurationTests, VaultStoreDeletionTests, .timestamp, SecretListingTests, SQLiteDatabaseTests

### Community 8 - "Community 8"
Cohesion: 0.14
Nodes (6): argon2, ExportKDFParameters, VaultCrypto, KeychainStore, VaultCryptoTests, VaultWriteValidationTests

### Community 9 - "Community 9"
Cohesion: 0.17
Nodes (4): ArchiveExportSummary, Vault, .isLocked, .key

### Community 10 - "Community 10"
Cohesion: 0.15
Nodes (16): LockedView, MainSheet, export, .id, importProjects, newProject, newSecret, MainWindow (+8 more)

### Community 11 - "Community 11"
Cohesion: 0.15
Nodes (9): VaultViewModel, .appearanceMode, .clipboardClearSeconds, .colorScheme, EnvFileContent, .secretCount, .hotkeyShortcutID, .recentSecretNames (+1 more)

### Community 12 - "Community 12"
Cohesion: 0.08
Nodes (21): .store, VaultError, databaseError, decryptionFailed, encryptionFailed, environmentAlreadyExists, environmentNotFound, .errorDescription (+13 more)

### Community 13 - "Community 13"
Cohesion: 0.11
Nodes (7): ExportError, .errorDescription, noSecrets, AtomicFileWriter, AtomicWriteError, .errorDescription, AtomicFileWriterTests

### Community 14 - "Community 14"
Cohesion: 0.16
Nodes (11): VaultPopover, .body, .filtered, .footer, .keyHints, .list, .searchBar, .selectedSecret (+3 more)

### Community 15 - "Community 15"
Cohesion: 0.15
Nodes (11): ImportProjectsView, .body, .conflictCount, Entry, .conflictNames, .isImportable, .trimmedName, .formView (+3 more)

### Community 16 - "Community 16"
Cohesion: 0.17
Nodes (3): ImportSummary, Notification.Name, ImportPlanTests

### Community 17 - "Community 17"
Cohesion: 0.13
Nodes (10): ExportReport, ExportView, .body, .canExport, .formView, .projectNames, Scope, all (+2 more)

### Community 18 - "Community 18"
Cohesion: 0.14
Nodes (10): .body, RestoreView, .body, .errorText, .isTextFile, .openView, .overwriteKeys, .body (+2 more)

### Community 20 - "Community 20"
Cohesion: 0.11
Nodes (18): GRAPHIFY_FORCE, jobs, update-graph, name, on, push, permissions, contents (+10 more)

### Community 21 - "Community 21"
Cohesion: 0.20
Nodes (9): SecretsPane, .body, .detailPanel, .footer, .listView, .multiSelectionPanel, .selectedSecret, .selectedSecrets (+1 more)

### Community 22 - "Community 22"
Cohesion: 0.24
Nodes (3): .projects, .body, Project

### Community 23 - "Community 23"
Cohesion: 0.18
Nodes (9): NewSecretSheet, .canSubmit, .importForm, .statusByName, .submitTitle, ImportStatus, conflict, new (+1 more)

### Community 24 - "Community 24"
Cohesion: 0.20
Nodes (4): .sessionTimeoutSeconds, BackupSettings, .body, .form

### Community 27 - "Community 27"
Cohesion: 0.14
Nodes (13): runs-on, steps, jobs, build-and-test, name, on, pull_request, push (+5 more)

### Community 29 - "Community 29"
Cohesion: 0.20
Nodes (6): ProjectRow, .background, .body, .rowContent, Color, .brandGradient

### Community 30 - "Community 30"
Cohesion: 0.17
Nodes (3): SessionPolicy, .header, .header

### Community 31 - "Community 31"
Cohesion: 0.26
Nodes (9): ImportItemKey, ImportPlan, .conflictCount, .conflictKeys, .conflicts, .newCount, .unchangedCount, ImportPlanItem (+1 more)

### Community 32 - "Community 32"
Cohesion: 0.20
Nodes (6): AppPreferences, .appearanceMode, .clipboardClearSeconds, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds

### Community 33 - "Community 33"
Cohesion: 0.24
Nodes (3): Carbon.HIToolbox, GlobalHotkeyManager, Notification.Name

### Community 34 - "Community 34"
Cohesion: 0.20
Nodes (9): Mode, .id, importEnv, single, DuplicateStrategy, choose, .id, ignore (+1 more)

### Community 35 - "Community 35"
Cohesion: 0.31
Nodes (7): SecretInspector, .body, Field, note, value, .isRevealed, .content

### Community 36 - "Community 36"
Cohesion: 0.24
Nodes (6): SecretRow, .body, .isRevealed, .nameView, .rowBackground, .showActions

### Community 38 - "Community 38"
Cohesion: 0.33
Nodes (4): ServiceManagement, LoginItemController, .isEnabled, .launchAtLogin

### Community 42 - "Community 42"
Cohesion: 0.40
Nodes (3): VaultConfiguration, .applicationSupportDirectory, .vaultFileURL

### Community 44 - "Community 44"
Cohesion: 0.50
Nodes (4): CopyFormat, dotenvLine, exportLine, value

## Knowledge Gaps
- **125 isolated node(s):** `env`, `.fileExtension`, `txt`, `LocalAuthentication`, `.canExport` (+120 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 240 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **12 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `VaultViewModel` connect `Community 11` to `Community 0`, `Community 1`, `Community 4`, `Community 10`, `Community 13`, `Community 14`, `Community 15`, `Community 17`, `Community 19`, `Community 21`, `Community 22`, `Community 24`, `Community 30`, `Community 32`, `Community 35`, `Community 36`, `Community 37`, `Community 38`, `Community 41`, `Community 44`?**
  _High betweenness centrality (0.182) - this node is a cross-community bridge._
- **Are the 18 inferred relationships involving `VaultViewModel` (e.g. with `AppDelegate` and `AppPreferences`) actually correct?**
  _`VaultViewModel` has 18 INFERRED edges - model-reasoned connections that need verification._
- **What connects `env`, `.fileExtension`, `txt` to the rest of the system?**
  _125 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.06278538812785388 - nodes in this community are weakly interconnected._
- **Why does `Vault` connect `Community 9` to `Community 0`, `Community 3`, `Community 4`, `Community 6`, `Community 39`, `Community 40`, `Community 8`, `Community 7`, `Community 12`, `Community 16`, `Community 25`, `Community 26`, `Community 30`?**
  _High betweenness centrality (0.087) - this node is a cross-community bridge._
- **Are the 11 inferred relationships involving `VaultStore` (e.g. with `.makeVault()` and `.makeVault()`) actually correct?**
  _`VaultStore` has 11 INFERRED edges - model-reasoned connections that need verification._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.05182443151771549 - nodes in this community are weakly interconnected._