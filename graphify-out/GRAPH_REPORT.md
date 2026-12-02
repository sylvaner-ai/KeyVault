# Graph Report - KeyVault  (2026-12-02)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 895 nodes · 2270 edges · 49 communities (34 shown, 15 thin omitted)
- Extraction: 86% EXTRACTED · 14% INFERRED · 0% AMBIGUOUS · INFERRED: 307 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `8f415373`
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
- Community 32
- Community 33
- Community 34
- Community 36
- Community 37
- Community 38
- Community 39
- Community 40
- Community 41
- Community 42
- Community 44
- Community 45
- Community 46
- Community 47
- Community 48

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
- `VaultArchiveTests` --calls--> `ExportKDFParameters`  [INFERRED]
  Tests/KeyVaultCoreTests/VaultArchiveTests.swift → Sources/KeyVaultCore/Crypto/VaultCrypto.swift
- `.selectedSecret` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/MainWindow.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.filtered` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/VaultPopover.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.sections` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/VaultPopover.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.overwriteKeys` --references--> `ImportPlan`  [INFERRED]
  Sources/KeyVaultApp/Views/RestoreView.swift → Sources/KeyVaultCore/Backup/ImportPlan.swift

## Import Cycles
- None detected.

## Communities (49 total, 15 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.09
Nodes (22): ArchiveEnvironment, ArchiveError, corrupted, emptyPassphrase, .errorDescription, notAnArchive, snapshotUnreadable, unsafeParameters (+14 more)

### Community 1 - "Community 1"
Cohesion: 0.09
Nodes (8): EnvExportFormat, env, .fileExtension, txt, EnvFileFormat, EnvFileFormatTests, TextImportExportTests, VaultArchiveVaultTests

### Community 2 - "Community 2"
Cohesion: 0.09
Nodes (7): CryptoKit, SnapshotInfo, .id, SnapshotPolicy, SnapshotStore, AutomaticBackupVaultTests, SnapshotStoreTests

### Community 3 - "Community 3"
Cohesion: 0.09
Nodes (19): Data, .sqlValue, Int, .sqlValue, Optional, .sqlValue, SQLConvertible, SQLiteDatabase (+11 more)

### Community 4 - "Community 4"
Cohesion: 0.08
Nodes (26): MainSheet, export, .id, newProject, newSecret, restore, ProjectRow, .background (+18 more)

### Community 5 - "Community 5"
Cohesion: 0.06
Nodes (13): Foundation, Security, AppPreferences, .appearanceMode, .clipboardClearSeconds, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds (+5 more)

### Community 6 - "Community 6"
Cohesion: 0.09
Nodes (5): AtomicFileWriter, AtomicWriteError, .errorDescription, AtomicFileWriterTests, CriticalFlowTests

### Community 7 - "Community 7"
Cohesion: 0.09
Nodes (5): Carbon.HIToolbox, GlobalHotkeyManager, Shortcut, Notification.Name, AppDelegate

### Community 8 - "Community 8"
Cohesion: 0.12
Nodes (6): SecretValueRecord, ProjectModelTests, VaultConfigurationTests, VaultStoreDeletionTests, .timestamp, SQLiteDatabaseTests

### Community 9 - "Community 9"
Cohesion: 0.12
Nodes (5): EnvironmentRecord, ProjectRecord, .insertArguments, SecretRecord, VaultStore

### Community 10 - "Community 10"
Cohesion: 0.17
Nodes (5): argon2, ExportKDFParameters, VaultCrypto, KeychainStore, VaultCryptoTests

### Community 11 - "Community 11"
Cohesion: 0.16
Nodes (4): .body, .body, VaultEnvironment, Project

### Community 12 - "Community 12"
Cohesion: 0.17
Nodes (11): VaultPopover, .body, .filtered, .keyHints, .list, .searchBar, .sections, .selectedSecret (+3 more)

### Community 13 - "Community 13"
Cohesion: 0.16
Nodes (4): Vault, .isLocked, .key, .store

### Community 14 - "Community 14"
Cohesion: 0.09
Nodes (20): VaultError, databaseError, decryptionFailed, encryptionFailed, environmentAlreadyExists, environmentNotFound, .errorDescription, invalidSecretName (+12 more)

### Community 15 - "Community 15"
Cohesion: 0.14
Nodes (9): VaultViewModel, .appearanceMode, .clipboardClearSeconds, .colorScheme, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds, .form (+1 more)

### Community 16 - "Community 16"
Cohesion: 0.11
Nodes (18): GRAPHIFY_FORCE, jobs, update-graph, name, on, push, permissions, contents (+10 more)

### Community 18 - "Community 18"
Cohesion: 0.17
Nodes (8): MainWindow, .isSearching, HitGroup, HitRow, SearchResultsView, .content, SecretSearchHit, .id

### Community 19 - "Community 19"
Cohesion: 0.12
Nodes (15): Kind, archive, envFile, .id, projectTxt, txtFile, Mode, .id (+7 more)

### Community 20 - "Community 20"
Cohesion: 0.18
Nodes (9): NewSecretSheet, .canSubmit, .importForm, .statusByName, .submitTitle, ImportStatus, conflict, new (+1 more)

### Community 21 - "Community 21"
Cohesion: 0.18
Nodes (5): RestoreView, .body, .errorText, .openView, .overwriteKeys

### Community 22 - "Community 22"
Cohesion: 0.20
Nodes (10): BackupSettings, GeneralSettings, .appVersion, .body, SecuritySettings, .body, SettingsView, .body (+2 more)

### Community 23 - "Community 23"
Cohesion: 0.23
Nodes (5): AppKit, LocalAuthentication, NSView, SwiftUI, SymbolPicker

### Community 24 - "Community 24"
Cohesion: 0.14
Nodes (13): runs-on, steps, jobs, build-and-test, name, on, pull_request, push (+5 more)

### Community 25 - "Community 25"
Cohesion: 0.21
Nodes (3): .groups, StandardEnvironment, StandardEnvironmentTests

### Community 26 - "Community 26"
Cohesion: 0.17
Nodes (6): .header, .body, .singleForm, EnvironmentSwitch, .body, SoftButtonStyle

### Community 27 - "Community 27"
Cohesion: 0.26
Nodes (8): SecretsPane, .detailPanel, .environmentBinding, .footer, .listView, .moreMenu, .selectedSecret, .subtitle

### Community 29 - "Community 29"
Cohesion: 0.21
Nodes (10): .body, CopiedToast, .body, EnvironmentPill, .body, .isDev, Font, Mask (+2 more)

### Community 30 - "Community 30"
Cohesion: 0.26
Nodes (9): ImportItemKey, ImportPlan, .conflictCount, .conflictKeys, .conflicts, .newCount, .unchangedCount, ImportPlanItem (+1 more)

### Community 33 - "Community 33"
Cohesion: 0.29
Nodes (8): LockedView, .body, .body, .body, .body, .body, BrandButtonStyle, .lockedView

### Community 34 - "Community 34"
Cohesion: 0.24
Nodes (7): ExportView, .archiveSection, .body, .canExport, .envSection, .formView, .passphraseProblem

### Community 36 - "Community 36"
Cohesion: 0.25
Nodes (4): KeyVaultApp, .body, MenuBarIcon, .body

### Community 39 - "Community 39"
Cohesion: 0.33
Nodes (4): ServiceManagement, LoginItemController, .isEnabled, .launchAtLogin

### Community 45 - "Community 45"
Cohesion: 0.50
Nodes (4): CopyFormat, dotenvLine, exportLine, value

## Knowledge Gaps
- **122 isolated node(s):** `corrupted`, `emptyPassphrase`, `.errorDescription`, `notAnArchive`, `snapshotUnreadable` (+117 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 228 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **15 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `VaultViewModel` connect `Community 15` to `Community 33`, `Community 2`, `Community 34`, `Community 4`, `Community 5`, `Community 39`, `Community 40`, `Community 7`, `Community 41`, `Community 11`, `Community 12`, `Community 45`, `Community 23`, `Community 27`, `Community 31`?**
  _High betweenness centrality (0.179) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `VaultViewModel` (e.g. with `AppDelegate` and `AppPreferences`) actually correct?**
  _`VaultViewModel` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `corrupted`, `emptyPassphrase`, `.errorDescription` to the rest of the system?**
  _122 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.08888888888888889 - nodes in this community are weakly interconnected._
- **Why does `Vault` connect `Community 13` to `Community 1`, `Community 2`, `Community 35`, `Community 3`, `Community 5`, `Community 38`, `Community 37`, `Community 6`, `Community 9`, `Community 10`, `Community 43`, `Community 42`, `Community 44`, `Community 14`, `Community 15`, `Community 17`, `Community 25`, `Community 28`?**
  _High betweenness centrality (0.099) - this node is a cross-community bridge._
- **Are the 10 inferred relationships involving `VaultStore` (e.g. with `.makeVault()` and `.makeVault()`) actually correct?**
  _`VaultStore` has 10 INFERRED edges - model-reasoned connections that need verification._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.09019607843137255 - nodes in this community are weakly interconnected._