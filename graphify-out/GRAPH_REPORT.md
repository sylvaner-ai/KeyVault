# Graph Report - KeyVault  (2026-12-02)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 896 nodes · 2274 edges · 36 communities (30 shown, 6 thin omitted)
- Extraction: 86% EXTRACTED · 14% INFERRED · 0% AMBIGUOUS · INFERRED: 307 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `b38ecc62`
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
- Community 33
- Community 34
- Community 35

## God Nodes (most connected - your core abstractions)
1. `Vault` - 75 edges
2. `VaultViewModel` - 73 edges
3. `VaultError` - 53 edges
4. `VaultStore` - 51 edges
5. `VaultArchivePayload` - 30 edges
6. `Project` - 26 edges
7. `VaultPopover` - 26 edges
8. `SecretSummary` - 25 edges
9. `SecretsPane` - 23 edges
10. `ImportPlan` - 23 edges

## Surprising Connections (you probably didn't know these)
- `.selectedSecret` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/MainWindow.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.filtered` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/VaultPopover.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.sections` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/VaultPopover.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `VaultArchiveTests` --calls--> `ExportKDFParameters`  [INFERRED]
  Tests/KeyVaultCoreTests/VaultArchiveTests.swift → Sources/KeyVaultCore/Crypto/VaultCrypto.swift
- `.overwriteKeys` --references--> `ImportPlan`  [INFERRED]
  Sources/KeyVaultApp/Views/RestoreView.swift → Sources/KeyVaultCore/Backup/ImportPlan.swift

## Import Cycles
- None detected.

## Communities (36 total, 6 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.06
Nodes (20): ServiceManagement, LoginItemController, .isEnabled, SessionPolicy, VaultViewModel, .appearanceMode, .clipboardClearSeconds, .colorScheme (+12 more)

### Community 1 - "Community 1"
Cohesion: 0.07
Nodes (27): SnapshotInfo, .id, SnapshotPolicy, SnapshotStore, ArchiveEnvironment, ArchiveError, corrupted, emptyPassphrase (+19 more)

### Community 2 - "Community 2"
Cohesion: 0.08
Nodes (8): argon2, Data, VaultArchive, ExportKDFParameters, VaultCrypto, KeychainStore, VaultCryptoTests, VaultArchiveTests

### Community 3 - "Community 3"
Cohesion: 0.08
Nodes (17): Data, .sqlValue, Optional, .sqlValue, SQLConvertible, SQLiteDatabase, .userVersion, SQLRow (+9 more)

### Community 4 - "Community 4"
Cohesion: 0.07
Nodes (20): AppKit, CryptoKit, KeyVaultCore, LocalAuthentication, KeyVaultApp, .body, NSView, MenuBarIcon (+12 more)

### Community 5 - "Community 5"
Cohesion: 0.10
Nodes (8): EnvExportFormat, env, .fileExtension, txt, EnvFileFormat, EnvFileFormatTests, TextImportExportTests, VaultArchiveVaultTests

### Community 6 - "Community 6"
Cohesion: 0.09
Nodes (6): EnvironmentRecord, ProjectRecord, .insertArguments, SecretRecord, VaultStore, iso8601()

### Community 7 - "Community 7"
Cohesion: 0.08
Nodes (19): HitGroup, HitRow, .body, SearchResultsView, .body, .content, .groups, CopiedToast (+11 more)

### Community 8 - "Community 8"
Cohesion: 0.09
Nodes (5): AtomicFileWriter, AtomicWriteError, .errorDescription, AtomicFileWriterTests, CriticalFlowTests

### Community 9 - "Community 9"
Cohesion: 0.09
Nodes (5): Carbon.HIToolbox, GlobalHotkeyManager, Shortcut, Notification.Name, AppDelegate

### Community 10 - "Community 10"
Cohesion: 0.07
Nodes (20): VaultError, databaseError, decryptionFailed, encryptionFailed, environmentAlreadyExists, environmentNotFound, .errorDescription, invalidSecretName (+12 more)

### Community 11 - "Community 11"
Cohesion: 0.07
Nodes (13): Foundation, Security, AppPreferences, .appearanceMode, .clipboardClearSeconds, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds (+5 more)

### Community 12 - "Community 12"
Cohesion: 0.14
Nodes (4): Vault, .isLocked, .key, .store

### Community 13 - "Community 13"
Cohesion: 0.15
Nodes (12): VaultPopover, .body, .filtered, .footer, .keyHints, .list, .searchBar, .sections (+4 more)

### Community 14 - "Community 14"
Cohesion: 0.13
Nodes (18): ExportView, .archiveSection, .body, .canExport, .envSection, .formView, .passphraseProblem, LockedView (+10 more)

### Community 15 - "Community 15"
Cohesion: 0.12
Nodes (5): ProjectModelTests, VaultConfigurationTests, SecretListingTests, SQLiteDatabaseTests, VaultWriteValidationTests

### Community 16 - "Community 16"
Cohesion: 0.12
Nodes (17): MainSheet, export, .id, newProject, newSecret, restore, ProjectSidebar, .searchField (+9 more)

### Community 17 - "Community 17"
Cohesion: 0.11
Nodes (18): GRAPHIFY_FORCE, jobs, update-graph, name, on, push, permissions, contents (+10 more)

### Community 19 - "Community 19"
Cohesion: 0.18
Nodes (5): RestoreView, .body, .errorText, .openView, .overwriteKeys

### Community 20 - "Community 20"
Cohesion: 0.19
Nodes (7): SecretsPane, .detailPanel, .footer, .listView, .moreMenu, .selectedSecret, .subtitle

### Community 21 - "Community 21"
Cohesion: 0.29
Nodes (3): SecretValueRecord, VaultStoreDeletionTests, .timestamp

### Community 22 - "Community 22"
Cohesion: 0.14
Nodes (13): runs-on, steps, jobs, build-and-test, name, on, pull_request, push (+5 more)

### Community 24 - "Community 24"
Cohesion: 0.23
Nodes (3): .singleForm, StandardEnvironment, StandardEnvironmentTests

### Community 25 - "Community 25"
Cohesion: 0.18
Nodes (10): Kind, archive, envFile, .id, projectTxt, txtFile, Mode, .id (+2 more)

### Community 26 - "Community 26"
Cohesion: 0.20
Nodes (6): ProjectRow, .background, .body, .rowContent, Color, .brandGradient

### Community 27 - "Community 27"
Cohesion: 0.26
Nodes (6): NewSecretSheet, .body, .canSubmit, .importForm, .statusByName, .submitTitle

### Community 28 - "Community 28"
Cohesion: 0.26
Nodes (9): ImportItemKey, ImportPlan, .conflictCount, .conflictKeys, .conflicts, .newCount, .unchangedCount, ImportPlanItem (+1 more)

### Community 29 - "Community 29"
Cohesion: 0.20
Nodes (9): DuplicateStrategy, choose, .id, ignore, overwrite, ImportStatus, conflict, new (+1 more)

### Community 30 - "Community 30"
Cohesion: 0.31
Nodes (6): SecretInspector, .body, .isRevealed, .header, EnvironmentSwitch, .body

### Community 33 - "Community 33"
Cohesion: 0.50
Nodes (4): CopyFormat, dotenvLine, exportLine, value

## Knowledge Gaps
- **122 isolated node(s):** `ServiceManagement`, `.isEnabled`, `.appearanceMode`, `.clipboardClearSeconds`, `.colorScheme` (+117 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 228 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `VaultViewModel` connect `Community 0` to `Community 33`, `Community 1`, `Community 4`, `Community 9`, `Community 11`, `Community 13`, `Community 14`, `Community 16`, `Community 20`, `Community 30`?**
  _High betweenness centrality (0.180) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `VaultViewModel` (e.g. with `AppDelegate` and `AppPreferences`) actually correct?**
  _`VaultViewModel` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `ServiceManagement`, `.isEnabled`, `.appearanceMode` to the rest of the system?**
  _122 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.06037000973709834 - nodes in this community are weakly interconnected._
- **Why does `Vault` connect `Community 12` to `Community 32`, `Community 1`, `Community 0`, `Community 2`, `Community 3`, `Community 5`, `Community 6`, `Community 8`, `Community 10`, `Community 11`, `Community 15`, `Community 18`, `Community 23`, `Community 24`, `Community 31`?**
  _High betweenness centrality (0.099) - this node is a cross-community bridge._
- **Are the 9 inferred relationships involving `VaultStore` (e.g. with `.makeVault()` and `.makeVault()`) actually correct?**
  _`VaultStore` has 9 INFERRED edges - model-reasoned connections that need verification._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.07236544549977386 - nodes in this community are weakly interconnected._