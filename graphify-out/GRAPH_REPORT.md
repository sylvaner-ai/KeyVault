# Graph Report - KeyVault  (2026-12-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 2056 nodes · 5503 edges · 120 communities (76 shown, 44 thin omitted)
- Extraction: 83% EXTRACTED · 17% INFERRED · 0% AMBIGUOUS · INFERRED: 910 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `35dadde2`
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
- Community 48
- Community 49
- Community 50
- Community 51
- Community 52
- Community 53
- Community 54
- Community 55
- Community 56
- Community 57
- Community 58
- Community 59
- Community 60
- Community 61
- Community 62
- Community 63
- Community 64
- Community 65
- Community 66
- Community 67
- Community 68
- Community 69
- Community 70
- Community 71
- Community 72
- Community 73
- Community 74
- Community 75
- Community 76
- Community 77
- Community 78
- Community 79
- Community 80
- Community 81
- Community 82
- Community 83
- Community 84
- Community 85
- Community 86
- Community 87
- Community 88
- Community 89
- Community 90
- Community 91
- Community 92
- Community 93
- Community 94
- Community 95
- Community 96
- Community 97
- Community 98
- Community 99
- Community 100
- Community 101
- Community 102
- Community 103
- Community 104
- Community 105
- Community 106
- Community 107
- Community 108
- Community 109
- Community 110
- Community 111
- Community 112
- Community 113
- Community 114
- Community 116
- Community 117
- Community 118

## God Nodes (most connected - your core abstractions)
1. `Vault` - 111 edges
2. `VaultViewModel` - 88 edges
3. `Secret` - 71 edges
4. `VaultError` - 64 edges
5. `Project` - 62 edges
6. `LokaliteCore` - 62 edges
7. `VaultStore` - 59 edges
8. `VaultRequest` - 51 edges
9. `SecretCategory` - 44 edges
10. `CallerContext` - 41 edges

## Surprising Connections (you probably didn't know these)
- `VaultArchiveTests` --calls--> `ExportKDFParameters`  [INFERRED]
  Tests/LokaliteCoreTests/VaultArchiveTests.swift → Sources/LokaliteCore/Crypto/VaultCrypto.swift
- `SpyVaultService` --references--> `Vault`  [EXTRACTED]
  Tests/LokaliteCoreTests/CallerIndependentApprovalTests.swift → Sources/LokaliteCore/Vault.swift
- `LockGatedVaultService` --references--> `Vault`  [EXTRACTED]
  Tests/LokaliteCoreTests/DaemonUnlockTests.swift → Sources/LokaliteCore/Vault.swift
- `StubVaultService` --inherits--> `VaultService`  [EXTRACTED]
  Tests/LokaliteCoreTests/MCPToolsTests.swift → Sources/LokaliteCore/VaultService.swift
- `.compactBody` --calls--> `RowButtonStyle`  [INFERRED]
  Sources/LokaliteApp/Views/SettingsDashboardViews.swift → Sources/LokaliteApp/Views/Interaction.swift

## Import Cycles
- None detected.

## Communities (120 total, 44 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.11
Nodes (4): ArchiveExportSummary, Vault, .isLocked, .key

### Community 1 - "Community 1"
Cohesion: 0.06
Nodes (22): CategoryIconTile, .body, .color, .systemImage, AddSecretView, .body, .detectedCategory, .isValid (+14 more)

### Community 2 - "Community 2"
Cohesion: 0.07
Nodes (21): EnvCommand, Add, Delete, List, Use, GetCommand, InitCommand, ProjectCommand (+13 more)

### Community 3 - "Community 3"
Cohesion: 0.15
Nodes (4): Secret, SynchronizedVaultService, VaultService, VaultRequestDispatcher

### Community 5 - "Community 5"
Cohesion: 0.05
Nodes (39): CodingKeys, accessedAt, agent, environmentName, id, peerTeam, projectName, secretName (+31 more)

### Community 6 - "Community 6"
Cohesion: 0.11
Nodes (10): AppKit, LocalAuthentication, lokalite, LokaliteCore, Notification.Name, Notification.Name, LokaliteLinks, SwiftUI (+2 more)

### Community 7 - "Community 7"
Cohesion: 0.06
Nodes (26): AgentAccessCommand, State, allow, approve, block, .policy, strict, .detailBadge (+18 more)

### Community 8 - "Community 8"
Cohesion: 0.12
Nodes (11): RunCommand, approvalTierSkipNotice(), CLIReveal, CLIWrite, enforceAgentRevealPolicy(), ensureNotAgentExfil(), importSummaryLine(), printApprovalTierSkipNotice() (+3 more)

### Community 9 - "Community 9"
Cohesion: 0.08
Nodes (26): CLIToolPanel, .body, CopyableCommandLine, .body, DashboardProjectRow, .body, .compactBody, .fullBody (+18 more)

### Community 10 - "Community 10"
Cohesion: 0.15
Nodes (5): CallerContext, .effectiveAgent, .isAgent, AgentAccessPolicyTests, ClientAgentContextTests

### Community 11 - "Community 11"
Cohesion: 0.09
Nodes (16): .environmentColors, ColorSwatches, .body, EnvironmentAppearanceView, .trimmedName, EnvironmentChip, .color, SecretsTab (+8 more)

### Community 12 - "Community 12"
Cohesion: 0.11
Nodes (20): DashboardSecretHeader, .body, DashboardSecretRow, .body, DashboardSecretsTable, .body, InfoLine, .body (+12 more)

### Community 13 - "Community 13"
Cohesion: 0.11
Nodes (9): main(), _parse_window(), _resolve_run(), _strip_internal(), analyze(), _pick_schema(), analyze(), _first_int() (+1 more)

### Community 14 - "Community 14"
Cohesion: 0.19
Nodes (8): ActivityLogRecord, ConfigRecord, EnvironmentRecord, ProjectRecord, SecretRecord, SecretValueRecord, VaultStoreDeletionTests, .timestamp

### Community 15 - "Community 15"
Cohesion: 0.18
Nodes (6): LokaliteMCPTools, .definitions, MCPToolCallResult, invalidArguments, success, unknownTool

### Community 16 - "Community 16"
Cohesion: 0.15
Nodes (4): .sessionTimeoutSeconds, .body, .body, environments

### Community 17 - "Community 17"
Cohesion: 0.15
Nodes (15): ChipButtonStyle, IconButtonStyle, InteractiveBody, .body, LinkButtonStyle, PressFeedbackStyle, RowButtonStyle, SelectionGlowBar (+7 more)

### Community 18 - "Community 18"
Cohesion: 0.10
Nodes (16): PopoverSecretRow, .secondaryText, VaultPopover, .body, .content, .copyHintBar, .emptyView, .filtered (+8 more)

### Community 19 - "Community 19"
Cohesion: 0.10
Nodes (10): PeerCodeSignature, .isVerified, Status, mismatch, unavailable, unsigned, verified, .verifiedTeamID (+2 more)

### Community 20 - "Community 20"
Cohesion: 0.07
Nodes (27): GH_TOKEN, HOMEBREW_PR_TOKEN, MACOS_CERT_P12_BASE64, MACOS_CERT_PASSWORD, MACOS_INSTALLER_CERT_P12_BASE64, MACOS_INSTALLER_CERT_PASSWORD, NOTARY_ISSUER_ID, NOTARY_KEY_ID (+19 more)

### Community 21 - "Community 21"
Cohesion: 0.13
Nodes (16): ImportEnvRequest, Mode, createProject, existingProject, ImportEnvView, .body, .canImport, .isCreate (+8 more)

### Community 22 - "Community 22"
Cohesion: 0.07
Nodes (23): .store, VaultError, databaseError, decryptionFailed, encryptionFailed, environmentAlreadyExists, environmentContainsSecrets, environmentNotFound (+15 more)

### Community 23 - "Community 23"
Cohesion: 0.18
Nodes (10): list_logs(), list_signposts(), _point_event(), _read_event_schema(), _read_interval_schema(), _str_of(), extract_process(), extract_thread() (+2 more)

### Community 24 - "Community 24"
Cohesion: 0.11
Nodes (6): Darwin, Foundation, GRDB, ImportCommand, ShellCommand, ClipboardController

### Community 25 - "Community 25"
Cohesion: 0.14
Nodes (10): makeUnixSockaddr(), VaultSocketClient, VaultSocketError, .errorDescription, noResponse, notRunning, pathTooLong, systemError (+2 more)

### Community 26 - "Community 26"
Cohesion: 0.23
Nodes (4): bulkRevealSecrets(), SecretWorkspace, SecretWorkspaceContext, .displayEnvironmentName

### Community 28 - "Community 28"
Cohesion: 0.12
Nodes (15): VaultRequest, add, delete, get, importEnv, list, listEnvironments, listInfo (+7 more)

### Community 29 - "Community 29"
Cohesion: 0.21
Nodes (4): argon2, ExportKDFParameters, VaultCrypto, VaultCryptoTests

### Community 30 - "Community 30"
Cohesion: 0.09
Nodes (7): ArgumentParser, AddCommand, DeleteCommand, ExportCommand, ListCommand, ReferencePolicyError, .errorDescription

### Community 31 - "Community 31"
Cohesion: 0.11
Nodes (12): LokaliteLogo, .body, MainProjectIcon, .body, .projectIcon, Theme, .body, .dangerZone (+4 more)

### Community 32 - "Community 32"
Cohesion: 0.18
Nodes (12): angle_grid(), blank(), composite(), dist_grid(), export_icns(), groove(), make_background(), make_icon() (+4 more)

### Community 33 - "Community 33"
Cohesion: 0.17
Nodes (4): AgentApprovalCoordinator, ApprovalGrantCache, ApprovalRequest, EnvPair

### Community 34 - "Community 34"
Cohesion: 0.15
Nodes (13): ImportItemKey, ImportPlan, .conflictCount, .conflictKeys, .conflicts, .newCount, .unchangedCount, ImportPlanItem (+5 more)

### Community 35 - "Community 35"
Cohesion: 0.10
Nodes (14): DashboardSearchField, .body, .focus, ThemedDropdown, .body, .selectedLabel, BorderedActionButton, .body (+6 more)

### Community 36 - "Community 36"
Cohesion: 0.20
Nodes (9): _build_xctrace_cmd(), _default_trace_name(), _describe_target(), _forward_sigint(), main(), _print_devices(), _print_templates(), _shell_quote() (+1 more)

### Community 38 - "Community 38"
Cohesion: 0.16
Nodes (14): .secretsContent, ActivityFilter, .isEmpty, ActivityLogEntry, AccessSource, app, cli, mcp (+6 more)

### Community 41 - "Community 41"
Cohesion: 0.18
Nodes (3): SnapshotInfo, .id, SnapshotStoreTests

### Community 42 - "Community 42"
Cohesion: 0.11
Nodes (18): GRAPHIFY_FORCE, jobs, update-graph, name, on, push, permissions, contents (+10 more)

### Community 43 - "Community 43"
Cohesion: 0.16
Nodes (4): AtomicFileWriter, AtomicWriteError, .errorDescription, AtomicFileWriterTests

### Community 44 - "Community 44"
Cohesion: 0.16
Nodes (9): URL, .abbreviatingWithTildeInPath, MCPClient, claude, claudeDesktop, cursor, .displayName, windsurf (+1 more)

### Community 45 - "Community 45"
Cohesion: 0.22
Nodes (9): DevBadge, .body, View, SettingsView, .dashboard, .filteredProjects, .mainDashboard, .onboardingView (+1 more)

### Community 46 - "Community 46"
Cohesion: 0.18
Nodes (9): _bytes_to_file(), _clean_process_name(), Column, extract_backtrace(), first_present(), fmt_attr(), _parse_columns(), _row_dict() (+1 more)

### Community 47 - "Community 47"
Cohesion: 0.16
Nodes (8): VaultViewModel, .activeEnvironmentName, .appearanceMode, .clipboardClearSeconds, .colorScheme, .hotkeyShortcutID, .recentSecretNames, .body

### Community 48 - "Community 48"
Cohesion: 0.28
Nodes (9): ArchiveEnvironment, ArchiveImportSummary, ArchiveProject, ArchiveSecret, ArchiveValue, VaultArchivePayload, .environmentCount, .projectCount (+1 more)

### Community 50 - "Community 50"
Cohesion: 0.19
Nodes (6): ProjectAppearanceView, .body, .isCreating, .body, Project, projects

### Community 52 - "Community 52"
Cohesion: 0.18
Nodes (7): export_schema(), _find_text(), _run_export(), RunInfo, toc(), TraceInfo, version()

### Community 57 - "Community 57"
Cohesion: 0.14
Nodes (6): LokaliteApp, .body, NSView, MenuBarIcon, .body, Sparkle

### Community 59 - "Community 59"
Cohesion: 0.20
Nodes (5): RestoreView, .body, .errorText, .openView, .overwriteKeys

### Community 61 - "Community 61"
Cohesion: 0.14
Nodes (13): runs-on, steps, jobs, build-and-test, name, on, pull_request, push (+5 more)

### Community 62 - "Community 62"
Cohesion: 0.19
Nodes (8): ExportReport, ExportView, .archiveSection, .body, .canExport, .envSection, .formView, .passphraseProblem

### Community 65 - "Community 65"
Cohesion: 0.19
Nodes (4): CryptoKit, SnapshotPolicy, SnapshotStore, .stampFormatter

### Community 66 - "Community 66"
Cohesion: 0.15
Nodes (12): ActivityRow, .actionColor, .actionLabel, .body, .relativeTime, .sourceColor, .sourceIcon, .sourceLabel (+4 more)

### Community 68 - "Community 68"
Cohesion: 0.42
Nodes (10): render(), _render_causes(), _render_correlations(), _render_hangs(), _render_hitches(), _render_swiftui(), _render_time_profiler(), _short_thread() (+2 more)

### Community 69 - "Community 69"
Cohesion: 0.18
Nodes (10): HandoffError, .errorDescription, writeFailed, ParseError, emptySegment, .errorDescription, notAReference, tooManySegments (+2 more)

### Community 70 - "Community 70"
Cohesion: 0.24
Nodes (3): MCPSecretHandoff, .root, MCPSecretHandoffTests

### Community 71 - "Community 71"
Cohesion: 0.17
Nodes (11): PresentedSheet, addSecret, appSettings, editSecret, environmentAppearance, export, .id, importEnv (+3 more)

### Community 73 - "Community 73"
Cohesion: 0.15
Nodes (9): VaultResponse, failure, importSummary, ok, project, secret, secretInfos, secrets (+1 more)

### Community 74 - "Community 74"
Cohesion: 0.26
Nodes (3): ProjectModelTests, VaultConfigurationTests, VaultImportCompositeTests

### Community 76 - "Community 76"
Cohesion: 0.25
Nodes (5): build(), _build_time_profile_index(), _correlate_event(), _swiftui_overlaps(), _time_profile_hot_symbols()

### Community 77 - "Community 77"
Cohesion: 0.20
Nodes (9): Kind, archive, envFile, .id, DuplicateStrategy, choose, .id, ignore (+1 more)

### Community 79 - "Community 79"
Cohesion: 0.20
Nodes (3): Security, ImportSummary, Notification.Name

### Community 80 - "Community 80"
Cohesion: 0.31
Nodes (4): InstallCommand, InstallError, .errorDescription, permissionDenied

### Community 81 - "Community 81"
Cohesion: 0.20
Nodes (6): AppPreferences, .appearanceMode, .clipboardClearSeconds, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds

### Community 82 - "Community 82"
Cohesion: 0.27
Nodes (5): analyze(), _bool_text(), _first_int(), _pick_schema(), event_overlaps_window()

### Community 83 - "Community 83"
Cohesion: 0.38
Nodes (3): ProjectSettingsTab, .body, .settingsSection

### Community 84 - "Community 84"
Cohesion: 0.22
Nodes (8): docs, lifetime, path, primary, sensitive, visibility, recipients_file, version

### Community 85 - "Community 85"
Cohesion: 0.22
Nodes (4): CopyFormat, dotenvLine, exportLine, value

### Community 86 - "Community 86"
Cohesion: 0.22
Nodes (9): ArchiveError, corrupted, emptyPassphrase, .errorDescription, notAnArchive, snapshotUnreadable, unsafeParameters, unsupportedSchema (+1 more)

### Community 88 - "Community 88"
Cohesion: 0.36
Nodes (4): analyze(), fanin_for(), _fmt(), in_window()

### Community 94 - "Community 94"
Cohesion: 0.33
Nodes (4): ServiceManagement, LoginItemController, .isEnabled, .launchAtLogin

### Community 98 - "Community 98"
Cohesion: 0.33
Nodes (3): analyze(), _pick_schema(), top_symbol()

### Community 106 - "Community 106"
Cohesion: 0.40
Nodes (5): Kind, destructive, ghost, primary, secondary

### Community 107 - "Community 107"
Cohesion: 0.40
Nodes (4): RemoteVaultError, daemon, .errorDescription, unexpectedResponse

### Community 108 - "Community 108"
Cohesion: 0.40
Nodes (4): VaultConfiguration, .applicationSupportDirectory, .daemonSocketURL, .vaultFileURL

### Community 111 - "Community 111"
Cohesion: 0.50
Nodes (4): Tone, brand, danger, muted

### Community 112 - "Community 112"
Cohesion: 0.50
Nodes (4): MainPane, activity, secrets, settings

## Knowledge Gaps
- **275 isolated node(s):** `.isLocked`, `.key`, `.color`, `.systemImage`, `.isValid` (+270 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 529 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **44 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `VaultViewModel` connect `Community 47` to `Community 3`, `Community 6`, `Community 11`, `Community 16`, `Community 18`, `Community 24`, `Community 26`, `Community 34`, `Community 35`, `Community 38`, `Community 41`, `Community 45`, `Community 49`, `Community 50`, `Community 62`, `Community 65`, `Community 81`, `Community 85`, `Community 93`, `Community 94`?**
  _High betweenness centrality (0.084) - this node is a cross-community bridge._
- **Are the 18 inferred relationships involving `VaultViewModel` (e.g. with `AppDelegate` and `AppPreferences`) actually correct?**
  _`VaultViewModel` has 18 INFERRED edges - model-reasoned connections that need verification._
- **What connects `.isLocked`, `.key`, `.color` to the rest of the system?**
  _275 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.11090225563909774 - nodes in this community are weakly interconnected._
- **Why does `Vault` connect `Community 0` to `Community 2`, `Community 3`, `Community 4`, `Community 10`, `Community 19`, `Community 22`, `Community 24`, `Community 27`, `Community 28`, `Community 29`, `Community 34`, `Community 39`, `Community 41`, `Community 47`, `Community 51`, `Community 53`, `Community 54`, `Community 58`, `Community 60`, `Community 64`, `Community 65`, `Community 67`, `Community 74`, `Community 75`, `Community 79`, `Community 87`, `Community 100`, `Community 101`?**
  _High betweenness centrality (0.081) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `Secret` (e.g. with `.copyEnvFile()` and `.exportEnvFile()`) actually correct?**
  _`Secret` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.05568627450980392 - nodes in this community are weakly interconnected._