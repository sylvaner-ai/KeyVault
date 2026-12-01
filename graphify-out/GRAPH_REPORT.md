# Graph Report - KeyVault  (2026-12-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 2078 nodes · 5615 edges · 104 communities (71 shown, 33 thin omitted)
- Extraction: 83% EXTRACTED · 17% INFERRED · 0% AMBIGUOUS · INFERRED: 942 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `bc139f59`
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

## God Nodes (most connected - your core abstractions)
1. `Vault` - 117 edges
2. `VaultViewModel` - 90 edges
3. `Secret` - 71 edges
4. `VaultError` - 64 edges
5. `LokaliteCore` - 63 edges
6. `Project` - 62 edges
7. `VaultStore` - 61 edges
8. `VaultRequest` - 51 edges
9. `SecretCategory` - 45 edges
10. `CallerContext` - 41 edges

## Surprising Connections (you probably didn't know these)
- `VaultArchiveTests` --calls--> `ExportKDFParameters`  [INFERRED]
  Tests/LokaliteCoreTests/VaultArchiveTests.swift → Sources/LokaliteCore/Crypto/VaultCrypto.swift
- `.body` --calls--> `SurfaceButtonStyle`  [INFERRED]
  Sources/LokaliteApp/Views/SettingsDashboardViews.swift → Sources/LokaliteApp/Views/Interaction.swift
- `SnapshotStoreTests` --references--> `URL`  [EXTRACTED]
  Tests/LokaliteCoreTests/SnapshotStoreTests.swift → Sources/lokalite/Commands/InstallCommand.swift
- `AtomicFileWriterTests` --references--> `URL`  [EXTRACTED]
  Tests/LokaliteCoreTests/AtomicFileWriterTests.swift → Sources/lokalite/Commands/InstallCommand.swift
- `CriticalFlowTests` --references--> `URL`  [EXTRACTED]
  Tests/LokaliteCoreTests/CriticalFlowTests.swift → Sources/lokalite/Commands/InstallCommand.swift

## Import Cycles
- None detected.

## Communities (104 total, 33 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.06
Nodes (28): RestoreView, .body, .errorText, .openView, .overwriteKeys, ArchiveEnvironment, ArchiveError, corrupted (+20 more)

### Community 1 - "Community 1"
Cohesion: 0.07
Nodes (18): RemoteVaultError, daemon, .errorDescription, unexpectedResponse, RemoteVaultService, makeUnixSockaddr(), SocketIO, VaultSocketClient (+10 more)

### Community 2 - "Community 2"
Cohesion: 0.06
Nodes (17): MCPSecretHandoff, HandoffError, .errorDescription, writeFailed, .root, SecretReference, ParseError, emptySegment (+9 more)

### Community 3 - "Community 3"
Cohesion: 0.06
Nodes (12): Carbon.HIToolbox, AppPreferences, .appearanceMode, .clipboardClearSeconds, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds, GlobalHotkeyManager (+4 more)

### Community 4 - "Community 4"
Cohesion: 0.11
Nodes (4): Vault, .isLocked, .key, .store

### Community 5 - "Community 5"
Cohesion: 0.09
Nodes (30): .body, CopyableCommandLine, .body, DashboardSearchField, .focus, DashboardSecretHeader, .body, DashboardSecretRow (+22 more)

### Community 6 - "Community 6"
Cohesion: 0.11
Nodes (11): VaultViewModel, .activeEnvironmentName, .appearanceMode, .clipboardClearSeconds, .colorScheme, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds (+3 more)

### Community 7 - "Community 7"
Cohesion: 0.11
Nodes (18): list_logs(), list_signposts(), _point_event(), _read_event_schema(), _read_interval_schema(), _str_of(), _bytes_to_file(), _clean_process_name() (+10 more)

### Community 8 - "Community 8"
Cohesion: 0.05
Nodes (39): CodingKeys, accessedAt, agent, environmentName, id, peerTeam, projectName, secretName (+31 more)

### Community 9 - "Community 9"
Cohesion: 0.06
Nodes (23): iso8601(), VaultError, databaseError, decryptionFailed, encryptionFailed, environmentAlreadyExists, environmentContainsSecrets, environmentNotFound (+15 more)

### Community 10 - "Community 10"
Cohesion: 0.11
Nodes (22): ChipButtonStyle, IconButtonStyle, InteractiveBody, .body, LinkButtonStyle, Tone, brand, danger (+14 more)

### Community 11 - "Community 11"
Cohesion: 0.06
Nodes (26): AgentAccessCommand, State, allow, approve, block, .policy, strict, .detailBadge (+18 more)

### Community 12 - "Community 12"
Cohesion: 0.09
Nodes (16): EnvCommand, Add, Delete, List, Use, ImportCommand, InitCommand, ProjectCommand (+8 more)

### Community 13 - "Community 13"
Cohesion: 0.09
Nodes (15): main(), _parse_window(), _resolve_run(), _strip_internal(), analyze(), _pick_schema(), analyze(), _bool_text() (+7 more)

### Community 14 - "Community 14"
Cohesion: 0.14
Nodes (7): LokaliteMCPTools, .definitions, MCPToolCallResult, invalidArguments, success, unknownTool, MCPToolDefinitionsTests

### Community 15 - "Community 15"
Cohesion: 0.15
Nodes (5): CallerContext, .effectiveAgent, .isAgent, AgentAccessPolicyTests, ClientAgentContextTests

### Community 16 - "Community 16"
Cohesion: 0.17
Nodes (8): ActivityLogRecord, ConfigRecord, EnvironmentRecord, ProjectRecord, SecretRecord, SecretValueRecord, VaultStoreDeletionTests, .timestamp

### Community 17 - "Community 17"
Cohesion: 0.09
Nodes (16): PopoverSecretRow, .secondaryText, VaultPopover, .body, .content, .copyHintBar, .emptyView, .filtered (+8 more)

### Community 18 - "Community 18"
Cohesion: 0.09
Nodes (12): AppKit, ClipboardController, LokaliteApp, .body, NSView, DevBadge, .body, MenuBarIcon (+4 more)

### Community 19 - "Community 19"
Cohesion: 0.10
Nodes (9): CryptoKit, Darwin, Foundation, GRDB, LocalAuthentication, Security, Notification.Name, Notification.Name (+1 more)

### Community 20 - "Community 20"
Cohesion: 0.10
Nodes (11): .environmentColors, EnvironmentChip, .color, SecretsTab, .environmentChips, .filteredSecrets, .selectedEnvironmentName, .trimmedNewEnvironmentName (+3 more)

### Community 21 - "Community 21"
Cohesion: 0.07
Nodes (26): GH_TOKEN, HOMEBREW_PR_TOKEN, MACOS_CERT_P12_BASE64, MACOS_CERT_PASSWORD, MACOS_INSTALLER_CERT_P12_BASE64, MACOS_INSTALLER_CERT_PASSWORD, NOTARY_ISSUER_ID, NOTARY_KEY_ID (+18 more)

### Community 22 - "Community 22"
Cohesion: 0.16
Nodes (10): approvalTierSkipNotice(), CLIReveal, CLIWrite, enforceAgentRevealPolicy(), ensureNotAgentExfil(), importSummaryLine(), printApprovalTierSkipNotice(), resolveContext() (+2 more)

### Community 23 - "Community 23"
Cohesion: 0.13
Nodes (3): MCPCommand, MCPServer, VaultDaemonLauncher

### Community 24 - "Community 24"
Cohesion: 0.09
Nodes (19): CategoryIconTile, .body, .color, .systemImage, CategoryPill, .body, SecretCategory, apiKey (+11 more)

### Community 25 - "Community 25"
Cohesion: 0.13
Nodes (16): ImportEnvRequest, Mode, createProject, existingProject, ImportEnvView, .body, .canImport, .isCreate (+8 more)

### Community 26 - "Community 26"
Cohesion: 0.14
Nodes (6): AgentApprovalCoordinator, ApprovalGrantCache, ApprovalRequest, EnvPair, VaultEnvelope, VaultWireProtocolTests

### Community 28 - "Community 28"
Cohesion: 0.08
Nodes (7): ArgumentParser, AddCommand, DeleteCommand, GetCommand, ListCommand, LogCommand, ShellCommand

### Community 29 - "Community 29"
Cohesion: 0.15
Nodes (4): SnapshotInfo, .id, SnapshotStore, SnapshotStoreTests

### Community 30 - "Community 30"
Cohesion: 0.12
Nodes (15): VaultRequest, add, delete, get, importEnv, list, listEnvironments, listInfo (+7 more)

### Community 31 - "Community 31"
Cohesion: 0.12
Nodes (13): URL, .abbreviatingWithTildeInPath, Kind, archive, envFile, .id, MCPClient, claude (+5 more)

### Community 32 - "Community 32"
Cohesion: 0.21
Nodes (4): argon2, ExportKDFParameters, VaultCrypto, VaultCryptoTests

### Community 33 - "Community 33"
Cohesion: 0.19
Nodes (3): lokalite, LokaliteCore, XCTest

### Community 34 - "Community 34"
Cohesion: 0.18
Nodes (12): angle_grid(), blank(), composite(), dist_grid(), export_icns(), groove(), make_background(), make_icon() (+4 more)

### Community 35 - "Community 35"
Cohesion: 0.17
Nodes (6): ProjectAppearanceView, .body, .isCreating, .secretSearchResults, Project, projects

### Community 36 - "Community 36"
Cohesion: 0.15
Nodes (14): .secretsContent, ActivityFilter, .isEmpty, ActivityLogEntry, AccessSource, app, cli, mcp (+6 more)

### Community 37 - "Community 37"
Cohesion: 0.12
Nodes (8): build(), _build_time_profile_index(), _correlate_event(), _swiftui_overlaps(), _time_profile_hot_symbols(), analyze(), _pick_schema(), top_symbol()

### Community 38 - "Community 38"
Cohesion: 0.20
Nodes (9): _build_xctrace_cmd(), _default_trace_name(), _describe_target(), _forward_sigint(), main(), _print_devices(), _print_templates(), _shell_quote() (+1 more)

### Community 39 - "Community 39"
Cohesion: 0.20
Nodes (11): DashboardProjectRow, .body, .projectIcon, SidebarToolsSection, View, SettingsView, .dashboard, .filteredProjects (+3 more)

### Community 40 - "Community 40"
Cohesion: 0.11
Nodes (13): .fullBody, MainProjectIcon, .body, .projectIcon, BorderedActionButton, .body, installedCLIPath(), NSAppearance (+5 more)

### Community 42 - "Community 42"
Cohesion: 0.11
Nodes (6): ExportCommand, SnapshotsCommand, Config, Create, List, Restore

### Community 44 - "Community 44"
Cohesion: 0.11
Nodes (18): GRAPHIFY_FORCE, jobs, update-graph, name, on, push, permissions, contents (+10 more)

### Community 45 - "Community 45"
Cohesion: 0.16
Nodes (4): AtomicFileWriter, AtomicWriteError, .errorDescription, AtomicFileWriterTests

### Community 46 - "Community 46"
Cohesion: 0.31
Nodes (4): bulkRevealSecrets(), SecretWorkspace, SecretWorkspaceContext, .displayEnvironmentName

### Community 48 - "Community 48"
Cohesion: 0.14
Nodes (6): Status, mismatch, unavailable, unsigned, verified, PeerCodeVerifier

### Community 51 - "Community 51"
Cohesion: 0.18
Nodes (7): export_schema(), _find_text(), _run_export(), RunInfo, toc(), TraceInfo, version()

### Community 52 - "Community 52"
Cohesion: 0.18
Nodes (7): LokaliteLogo, .body, .body, .body, Theme, .lockedView, .lockedStateView

### Community 53 - "Community 53"
Cohesion: 0.12
Nodes (16): ThemedDropdown, .body, .selectedLabel, ActivityRow, .actionColor, .actionLabel, .body, .relativeTime (+8 more)

### Community 55 - "Community 55"
Cohesion: 0.17
Nodes (10): CLIToolPanel, MCPToolPanel, .body, SidebarToolRow, .body, .statusDot, .body, ToolingStatus (+2 more)

### Community 56 - "Community 56"
Cohesion: 0.18
Nodes (5): AddSecretView, .body, .detectedCategory, .isValid, SecretCategoryTests

### Community 58 - "Community 58"
Cohesion: 0.16
Nodes (9): ImportSummary, VaultResponse, failure, importSummary, ok, project, secret, secretInfos (+1 more)

### Community 61 - "Community 61"
Cohesion: 0.14
Nodes (13): runs-on, steps, jobs, build-and-test, name, on, pull_request, push (+5 more)

### Community 65 - "Community 65"
Cohesion: 0.15
Nodes (11): PresentedSheet, addSecret, appSettings, editSecret, environmentAppearance, export, .id, importEnv (+3 more)

### Community 66 - "Community 66"
Cohesion: 0.23
Nodes (3): ReferencePolicyError, .errorDescription, RunCommand

### Community 67 - "Community 67"
Cohesion: 0.21
Nodes (8): ExportReport, ExportView, .archiveSection, .body, .canExport, .envSection, .formView, .passphraseProblem

### Community 68 - "Community 68"
Cohesion: 0.23
Nodes (9): ImportItemKey, ImportPlan, .conflictCount, .conflictKeys, .conflicts, .newCount, .unchangedCount, ImportPlanItem (+1 more)

### Community 71 - "Community 71"
Cohesion: 0.42
Nodes (10): render(), _render_causes(), _render_correlations(), _render_hangs(), _render_hitches(), _render_swiftui(), _render_time_profiler(), _short_thread() (+2 more)

### Community 72 - "Community 72"
Cohesion: 0.26
Nodes (4): PeerCodeSignature, .isVerified, .verifiedTeamID, PeerCodeSignatureTests

### Community 73 - "Community 73"
Cohesion: 0.23
Nodes (4): ProjectModelTests, VaultConfigurationTests, VaultImportCompositeTests, VaultServiceSeamTests

### Community 74 - "Community 74"
Cohesion: 0.31
Nodes (4): InstallCommand, InstallError, .errorDescription, permissionDenied

### Community 75 - "Community 75"
Cohesion: 0.22
Nodes (7): ColorSwatches, .body, EnvironmentAppearanceView, .body, .trimmedName, .newEnvironmentForm, environments

### Community 76 - "Community 76"
Cohesion: 0.33
Nodes (4): ProjectSettingsTab, .body, .dangerZone, .settingsSection

### Community 77 - "Community 77"
Cohesion: 0.31
Nodes (4): analyze(), fanin_for(), _fmt(), in_window()

### Community 80 - "Community 80"
Cohesion: 0.22
Nodes (8): docs, lifetime, path, primary, sensitive, visibility, recipients_file, version

### Community 83 - "Community 83"
Cohesion: 0.33
Nodes (4): ServiceManagement, LoginItemController, .isEnabled, .launchAtLogin

### Community 91 - "Community 91"
Cohesion: 0.40
Nodes (4): ImportStatus, conflict, new, unchanged

### Community 92 - "Community 92"
Cohesion: 0.40
Nodes (5): Kind, destructive, ghost, primary, secondary

### Community 93 - "Community 93"
Cohesion: 0.40
Nodes (5): DuplicateStrategy, choose, .id, ignore, overwrite

### Community 94 - "Community 94"
Cohesion: 0.40
Nodes (4): VaultConfiguration, .applicationSupportDirectory, .daemonSocketURL, .vaultFileURL

### Community 97 - "Community 97"
Cohesion: 0.50
Nodes (4): CopyFormat, dotenvLine, exportLine, value

### Community 98 - "Community 98"
Cohesion: 0.50
Nodes (4): MainPane, activity, secrets, settings

## Knowledge Gaps
- **274 isolated node(s):** `.errorText`, `corrupted`, `emptyPassphrase`, `.errorDescription`, `notAnArchive` (+269 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 527 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **33 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `VaultViewModel` connect `Community 6` to `Community 97`, `Community 3`, `Community 35`, `Community 67`, `Community 36`, `Community 39`, `Community 75`, `Community 46`, `Community 17`, `Community 18`, `Community 19`, `Community 83`, `Community 82`, `Community 20`, `Community 53`, `Community 88`, `Community 27`, `Community 29`?**
  _High betweenness centrality (0.094) - this node is a cross-community bridge._
- **Are the 19 inferred relationships involving `VaultViewModel` (e.g. with `AppDelegate` and `AppPreferences`) actually correct?**
  _`VaultViewModel` has 19 INFERRED edges - model-reasoned connections that need verification._
- **What connects `.errorText`, `corrupted`, `emptyPassphrase` to the rest of the system?**
  _274 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.060939060939060936 - nodes in this community are weakly interconnected._
- **Why does `Foundation` connect `Community 19` to `Community 0`, `Community 1`, `Community 2`, `Community 3`, `Community 11`, `Community 12`, `Community 14`, `Community 16`, `Community 18`, `Community 22`, `Community 23`, `Community 24`, `Community 26`, `Community 28`, `Community 31`, `Community 32`, `Community 36`, `Community 42`, `Community 45`, `Community 46`, `Community 48`, `Community 60`, `Community 66`, `Community 68`, `Community 74`, `Community 81`, `Community 82`, `Community 84`, `Community 94`?**
  _High betweenness centrality (0.080) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `Secret` (e.g. with `.copyEnvFile()` and `.exportEnvFile()`) actually correct?**
  _`Secret` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.06526315789473684 - nodes in this community are weakly interconnected._