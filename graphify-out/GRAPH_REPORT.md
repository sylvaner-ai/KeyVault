# Graph Report - KeyVault  (2026-12-03)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 915 nodes · 2349 edges · 41 communities (31 shown, 10 thin omitted)
- Extraction: 86% EXTRACTED · 14% INFERRED · 0% AMBIGUOUS · INFERRED: 325 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `524f9fc2`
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
- Community 35
- Community 36
- Community 37
- Community 38
- Community 39
- Community 40

## God Nodes (most connected - your core abstractions)
1. `Vault` - 77 edges
2. `VaultViewModel` - 75 edges
3. `VaultError` - 54 edges
4. `VaultStore` - 51 edges
5. `VaultArchivePayload` - 33 edges
6. `VaultPopover` - 26 edges
7. `SecretSummary` - 26 edges
8. `Project` - 26 edges
9. `RestoreView` - 24 edges
10. `SecretsPane` - 23 edges

## Surprising Connections (you probably didn't know these)
- `VaultArchiveTests` --calls--> `ExportKDFParameters`  [INFERRED]
  Tests/KeyVaultCoreTests/VaultArchiveTests.swift → Sources/KeyVaultCore/Crypto/VaultCrypto.swift
- `.selectedSecret` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/MainWindow.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.filtered` --references--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/Views/VaultPopover.swift → Sources/KeyVaultApp/VaultViewModel.swift
- `.overwriteKeys` --references--> `ImportPlan`  [INFERRED]
  Sources/KeyVaultApp/Views/RestoreView.swift → Sources/KeyVaultCore/Backup/ImportPlan.swift
- `AppDelegate` --calls--> `VaultViewModel`  [INFERRED]
  Sources/KeyVaultApp/KeyVaultApp.swift → Sources/KeyVaultApp/VaultViewModel.swift

## Import Cycles
- None detected.

## Communities (41 total, 10 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.06
Nodes (24): Kind, allTxt, archive, envFile, .id, projectTxt, txtFile, Mode (+16 more)

### Community 1 - "Community 1"
Cohesion: 0.09
Nodes (21): ArchiveEnvironment, ArchiveError, corrupted, emptyPassphrase, .errorDescription, notAnArchive, snapshotUnreadable, unsafeParameters (+13 more)

### Community 2 - "Community 2"
Cohesion: 0.05
Nodes (24): HitGroup, HitRow, .body, SearchResultsView, .body, .content, .groups, .singleForm (+16 more)

### Community 3 - "Community 3"
Cohesion: 0.07
Nodes (20): AppKit, CryptoKit, KeyVaultCore, LocalAuthentication, KeyVaultApp, .body, NSView, MenuBarIcon (+12 more)

### Community 4 - "Community 4"
Cohesion: 0.09
Nodes (6): SnapshotInfo, .id, SnapshotPolicy, SnapshotStore, AutomaticBackupVaultTests, SnapshotStoreTests

### Community 5 - "Community 5"
Cohesion: 0.06
Nodes (11): Carbon.HIToolbox, AppPreferences, .appearanceMode, .clipboardClearSeconds, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds, GlobalHotkeyManager (+3 more)

### Community 6 - "Community 6"
Cohesion: 0.10
Nodes (18): Data, .sqlValue, Int, .sqlValue, Optional, .sqlValue, SQLConvertible, SQLiteDatabase (+10 more)

### Community 7 - "Community 7"
Cohesion: 0.09
Nodes (19): NewSecretSheet, .canSubmit, .importForm, .statusByName, .submitTitle, ImportItemKey, ImportPlan, .conflictCount (+11 more)

### Community 8 - "Community 8"
Cohesion: 0.09
Nodes (5): AtomicFileWriter, AtomicWriteError, .errorDescription, AtomicFileWriterTests, CriticalFlowTests

### Community 9 - "Community 9"
Cohesion: 0.09
Nodes (6): VaultConfigurationTests, VaultStoreDeletionTests, .timestamp, SecretListingTests, SQLiteDatabaseTests, VaultWriteValidationTests

### Community 10 - "Community 10"
Cohesion: 0.13
Nodes (11): VaultViewModel, .appearanceMode, .clipboardClearSeconds, .colorScheme, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds, .body (+3 more)

### Community 11 - "Community 11"
Cohesion: 0.12
Nodes (4): Vault, .isLocked, .key, .store

### Community 12 - "Community 12"
Cohesion: 0.17
Nodes (5): argon2, ExportKDFParameters, VaultCrypto, KeychainStore, VaultCryptoTests

### Community 13 - "Community 13"
Cohesion: 0.11
Nodes (5): Foundation, Security, VaultStore, iso8601(), Notification.Name

### Community 14 - "Community 14"
Cohesion: 0.17
Nodes (11): VaultPopover, .body, .filtered, .keyHints, .list, .searchBar, .sections, .selectedSecret (+3 more)

### Community 15 - "Community 15"
Cohesion: 0.09
Nodes (20): VaultError, databaseError, decryptionFailed, encryptionFailed, environmentAlreadyExists, environmentNotFound, .errorDescription, invalidSecretName (+12 more)

### Community 16 - "Community 16"
Cohesion: 0.16
Nodes (4): .body, .environmentBinding, VaultEnvironment, Project

### Community 17 - "Community 17"
Cohesion: 0.11
Nodes (18): GRAPHIFY_FORCE, jobs, update-graph, name, on, push, permissions, contents (+10 more)

### Community 18 - "Community 18"
Cohesion: 0.17
Nodes (13): LockedView, .body, MainSheet, export, .id, newProject, newSecret, restore (+5 more)

### Community 19 - "Community 19"
Cohesion: 0.19
Nodes (11): Field, note, value, SecretsPane, .content, .detailPanel, .footer, .listView (+3 more)

### Community 20 - "Community 20"
Cohesion: 0.18
Nodes (6): RestoreView, .body, .errorText, .isTextFile, .openView, .overwriteKeys

### Community 22 - "Community 22"
Cohesion: 0.16
Nodes (12): ExportView, .allProjectsSection, .archiveSection, .body, .canExport, .envSection, .formView, .passphraseProblem (+4 more)

### Community 23 - "Community 23"
Cohesion: 0.14
Nodes (13): runs-on, steps, jobs, build-and-test, name, on, pull_request, push (+5 more)

### Community 25 - "Community 25"
Cohesion: 0.19
Nodes (8): ProjectSidebar, .searchField, SecretRow, .body, .isRevealed, .nameView, .rowBackground, .showActions

### Community 26 - "Community 26"
Cohesion: 0.21
Nodes (4): EnvironmentRecord, ProjectRecord, .insertArguments, SecretValueRecord

### Community 27 - "Community 27"
Cohesion: 0.20
Nodes (6): ProjectRow, .background, .body, .rowContent, Color, .brandGradient

### Community 28 - "Community 28"
Cohesion: 0.17
Nodes (3): SessionPolicy, .header, .header

### Community 32 - "Community 32"
Cohesion: 0.33
Nodes (4): ServiceManagement, LoginItemController, .isEnabled, .launchAtLogin

### Community 35 - "Community 35"
Cohesion: 0.67
Nodes (3): SecretInspector, .body, .isRevealed

### Community 36 - "Community 36"
Cohesion: 0.40
Nodes (3): VaultConfiguration, .applicationSupportDirectory, .vaultFileURL

### Community 37 - "Community 37"
Cohesion: 0.50
Nodes (4): CopyFormat, dotenvLine, exportLine, value

## Knowledge Gaps
- **124 isolated node(s):** `allTxt`, `archive`, `envFile`, `.id`, `projectTxt` (+119 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 231 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **10 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `VaultViewModel` connect `Community 10` to `Community 32`, `Community 33`, `Community 3`, `Community 4`, `Community 5`, `Community 37`, `Community 7`, `Community 35`, `Community 14`, `Community 16`, `Community 19`, `Community 22`, `Community 25`, `Community 28`, `Community 29`?**
  _High betweenness centrality (0.181) - this node is a cross-community bridge._
- **Are the 13 inferred relationships involving `VaultViewModel` (e.g. with `AppDelegate` and `AppPreferences`) actually correct?**
  _`VaultViewModel` has 13 INFERRED edges - model-reasoned connections that need verification._
- **What connects `allTxt`, `archive`, `envFile` to the rest of the system?**
  _124 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.05714285714285714 - nodes in this community are weakly interconnected._
- **Why does `Vault` connect `Community 11` to `Community 0`, `Community 34`, `Community 2`, `Community 4`, `Community 7`, `Community 8`, `Community 9`, `Community 12`, `Community 13`, `Community 15`, `Community 21`, `Community 24`, `Community 26`, `Community 28`, `Community 30`, `Community 31`?**
  _High betweenness centrality (0.098) - this node is a cross-community bridge._
- **Are the 10 inferred relationships involving `VaultStore` (e.g. with `.makeVault()` and `.makeVault()`) actually correct?**
  _`VaultStore` has 10 INFERRED edges - model-reasoned connections that need verification._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.09220779220779221 - nodes in this community are weakly interconnected._