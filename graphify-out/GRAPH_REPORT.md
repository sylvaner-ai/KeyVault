# Graph Report - KeyVault  (2026-12-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 2055 nodes · 5504 edges · 112 communities (70 shown, 42 thin omitted)
- Extraction: 83% EXTRACTED · 17% INFERRED · 0% AMBIGUOUS · INFERRED: 910 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `486bb562`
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
- Community 108
- Community 109
- Community 110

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
- `.compactBody` --calls--> `RowButtonStyle`  [INFERRED]
  Sources/LokaliteApp/Views/SettingsDashboardViews.swift → Sources/LokaliteApp/Views/Interaction.swift
- `.body` --calls--> `RowButtonStyle`  [INFERRED]
  Sources/LokaliteApp/Views/SettingsDashboardViews.swift → Sources/LokaliteApp/Views/Interaction.swift
- `.body` --calls--> `SurfaceButtonStyle`  [INFERRED]
  Sources/LokaliteApp/Views/SettingsDashboardViews.swift → Sources/LokaliteApp/Views/Interaction.swift
- `SpyVaultService` --references--> `Vault`  [EXTRACTED]
  Tests/LokaliteCoreTests/CallerIndependentApprovalTests.swift → Sources/LokaliteCore/Vault.swift

## Import Cycles
- None detected.

## Communities (112 total, 42 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.05
Nodes (36): Kind, archive, envFile, .id, RestoreView, .body, .errorText, .openView (+28 more)

### Community 1 - "Community 1"
Cohesion: 0.07
Nodes (18): RemoteVaultError, daemon, .errorDescription, unexpectedResponse, RemoteVaultService, makeUnixSockaddr(), SocketIO, VaultSocketClient (+10 more)

### Community 2 - "Community 2"
Cohesion: 0.08
Nodes (34): CLIToolPanel, .body, CopyableCommandLine, .body, DashboardSecretHeader, .body, DashboardSecretRow, .body (+26 more)

### Community 3 - "Community 3"
Cohesion: 0.07
Nodes (20): AgentAccessCommand, EnvCommand, Add, Delete, List, Use, LogCommand, ProjectCommand (+12 more)

### Community 4 - "Community 4"
Cohesion: 0.13
Nodes (3): Vault, .isLocked, .key

### Community 5 - "Community 5"
Cohesion: 0.07
Nodes (29): ImportEnvRequest, Mode, createProject, existingProject, ImportEnvView, .body, .canImport, .isCreate (+21 more)

### Community 6 - "Community 6"
Cohesion: 0.13
Nodes (12): VaultViewModel, .activeEnvironmentName, .appearanceMode, .clipboardClearSeconds, .colorScheme, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds (+4 more)

### Community 7 - "Community 7"
Cohesion: 0.15
Nodes (3): SynchronizedVaultService, VaultService, VaultRequestDispatcher

### Community 8 - "Community 8"
Cohesion: 0.14
Nodes (8): ActivityLogRecord, ConfigRecord, EnvironmentRecord, ProjectRecord, SecretValueRecord, iso8601(), VaultStoreDeletionTests, .timestamp

### Community 9 - "Community 9"
Cohesion: 0.11
Nodes (11): RunCommand, approvalTierSkipNotice(), CLIReveal, CLIWrite, enforceAgentRevealPolicy(), ensureNotAgentExfil(), importSummaryLine(), printApprovalTierSkipNotice() (+3 more)

### Community 10 - "Community 10"
Cohesion: 0.14
Nodes (7): LokaliteMCPTools, .definitions, MCPToolCallResult, invalidArguments, success, unknownTool, MCPToolDefinitionsTests

### Community 11 - "Community 11"
Cohesion: 0.15
Nodes (5): CallerContext, .effectiveAgent, .isAgent, AgentAccessPolicyTests, ClientAgentContextTests

### Community 12 - "Community 12"
Cohesion: 0.13
Nodes (18): ChipButtonStyle, IconButtonStyle, InteractiveBody, .body, LinkButtonStyle, Tone, brand, danger (+10 more)

### Community 13 - "Community 13"
Cohesion: 0.07
Nodes (25): State, allow, approve, block, .policy, strict, .detailBadge, .editorCases (+17 more)

### Community 14 - "Community 14"
Cohesion: 0.10
Nodes (18): PopoverSecretRow, .body, .secondaryText, VaultPopover, .body, .content, .copyHintBar, .emptyView (+10 more)

### Community 15 - "Community 15"
Cohesion: 0.11
Nodes (9): main(), _parse_window(), _resolve_run(), _strip_internal(), analyze(), _pick_schema(), analyze(), _first_int() (+1 more)

### Community 16 - "Community 16"
Cohesion: 0.06
Nodes (30): CodingKeys, color, createdAt, id, name, projectId, CodingKeys, activeEnvironment (+22 more)

### Community 17 - "Community 17"
Cohesion: 0.07
Nodes (23): .store, VaultError, databaseError, decryptionFailed, encryptionFailed, environmentAlreadyExists, environmentContainsSecrets, environmentNotFound (+15 more)

### Community 18 - "Community 18"
Cohesion: 0.10
Nodes (12): AppKit, LocalAuthentication, LokaliteApp, .body, NSView, DevBadge, .body, MenuBarIcon (+4 more)

### Community 20 - "Community 20"
Cohesion: 0.07
Nodes (27): GH_TOKEN, HOMEBREW_PR_TOKEN, MACOS_CERT_P12_BASE64, MACOS_CERT_PASSWORD, MACOS_INSTALLER_CERT_P12_BASE64, MACOS_INSTALLER_CERT_PASSWORD, NOTARY_ISSUER_ID, NOTARY_KEY_ID (+19 more)

### Community 21 - "Community 21"
Cohesion: 0.12
Nodes (3): MCPCommand, MCPServer, VaultDaemonLauncher

### Community 22 - "Community 22"
Cohesion: 0.09
Nodes (17): .environmentColors, EnvironmentAppearanceView, .body, .trimmedName, PresentedSheet, addSecret, appSettings, editSecret (+9 more)

### Community 23 - "Community 23"
Cohesion: 0.08
Nodes (8): ArgumentParser, AddCommand, DeleteCommand, GetCommand, ImportCommand, ListCommand, SetCommand, ShellCommand

### Community 24 - "Community 24"
Cohesion: 0.11
Nodes (13): LokaliteLogo, .body, ColorSwatches, .body, DashboardSearchField, .body, .focus, Theme (+5 more)

### Community 25 - "Community 25"
Cohesion: 0.14
Nodes (6): AgentApprovalCoordinator, ApprovalGrantCache, ApprovalRequest, EnvPair, VaultEnvelope, VaultWireProtocolTests

### Community 26 - "Community 26"
Cohesion: 0.18
Nodes (10): list_logs(), list_signposts(), _point_event(), _read_event_schema(), _read_interval_schema(), _str_of(), extract_process(), extract_thread() (+2 more)

### Community 27 - "Community 27"
Cohesion: 0.11
Nodes (7): Foundation, GRDB, Security, Notification.Name, Notification.Name, Notification.Name, Sparkle

### Community 28 - "Community 28"
Cohesion: 0.25
Nodes (5): bulkRevealSecrets(), ActivityLogEntry, SecretWorkspace, SecretWorkspaceContext, .displayEnvironmentName

### Community 29 - "Community 29"
Cohesion: 0.12
Nodes (11): EnvironmentChip, .body, .color, ProjectSettingsTab, .body, .settingsSection, SecretsTab, .filteredSecrets (+3 more)

### Community 30 - "Community 30"
Cohesion: 0.12
Nodes (15): VaultRequest, add, delete, get, importEnv, list, listEnvironments, listInfo (+7 more)

### Community 31 - "Community 31"
Cohesion: 0.18
Nodes (4): CryptoKit, lokalite, LokaliteCore, XCTest

### Community 32 - "Community 32"
Cohesion: 0.18
Nodes (12): angle_grid(), blank(), composite(), dist_grid(), export_icns(), groove(), make_background(), make_icon() (+4 more)

### Community 33 - "Community 33"
Cohesion: 0.09
Nodes (16): BorderedActionButton, .body, NSAppearance, .isDark, withCopyFeedback(), .body, CodingKeys, accessedAt (+8 more)

### Community 34 - "Community 34"
Cohesion: 0.20
Nodes (9): _build_xctrace_cmd(), _default_trace_name(), _describe_target(), _forward_sigint(), main(), _print_devices(), _print_templates(), _shell_quote() (+1 more)

### Community 35 - "Community 35"
Cohesion: 0.21
Nodes (4): argon2, ExportKDFParameters, VaultCrypto, VaultCryptoTests

### Community 36 - "Community 36"
Cohesion: 0.12
Nodes (13): ActivityFilter, .isEmpty, AccessSource, app, cli, mcp, Action, created (+5 more)

### Community 38 - "Community 38"
Cohesion: 0.11
Nodes (16): CategoryIconTile, .body, .color, .systemImage, CategoryPill, .body, SecretCategory, apiKey (+8 more)

### Community 39 - "Community 39"
Cohesion: 0.19
Nodes (11): View, SettingsView, .dashboard, .filteredProjects, .mainDashboard, MainPane, activity, secrets (+3 more)

### Community 42 - "Community 42"
Cohesion: 0.11
Nodes (18): GRAPHIFY_FORCE, jobs, update-graph, name, on, push, permissions, contents (+10 more)

### Community 43 - "Community 43"
Cohesion: 0.16
Nodes (4): AtomicFileWriter, AtomicWriteError, .errorDescription, AtomicFileWriterTests

### Community 45 - "Community 45"
Cohesion: 0.18
Nodes (9): _bytes_to_file(), _clean_process_name(), Column, extract_backtrace(), first_present(), fmt_attr(), _parse_columns(), _row_dict() (+1 more)

### Community 47 - "Community 47"
Cohesion: 0.21
Nodes (5): ProjectAppearanceView, .body, .isCreating, Project, projects

### Community 49 - "Community 49"
Cohesion: 0.18
Nodes (7): export_schema(), _find_text(), _run_export(), RunInfo, toc(), TraceInfo, version()

### Community 50 - "Community 50"
Cohesion: 0.22
Nodes (3): Darwin, AgentDetection, AgentDetectionTests

### Community 52 - "Community 52"
Cohesion: 0.12
Nodes (16): ThemedDropdown, .body, .selectedLabel, ActivityRow, .actionColor, .actionLabel, .body, .relativeTime (+8 more)

### Community 53 - "Community 53"
Cohesion: 0.16
Nodes (7): MCPClient, claude, claudeDesktop, cursor, .displayName, windsurf, MCPClientRegistrationTests

### Community 55 - "Community 55"
Cohesion: 0.15
Nodes (12): ReferencePolicyError, .errorDescription, HandoffError, .errorDescription, writeFailed, ParseError, emptySegment, .errorDescription (+4 more)

### Community 56 - "Community 56"
Cohesion: 0.14
Nodes (13): runs-on, steps, jobs, build-and-test, name, on, pull_request, push (+5 more)

### Community 57 - "Community 57"
Cohesion: 0.19
Nodes (8): ExportReport, ExportView, .archiveSection, .body, .canExport, .envSection, .formView, .passphraseProblem

### Community 61 - "Community 61"
Cohesion: 0.29
Nodes (6): InstallCommand, InstallError, .errorDescription, permissionDenied, URL, .abbreviatingWithTildeInPath

### Community 63 - "Community 63"
Cohesion: 0.42
Nodes (10): render(), _render_causes(), _render_correlations(), _render_hangs(), _render_hitches(), _render_swiftui(), _render_time_profiler(), _short_thread() (+2 more)

### Community 66 - "Community 66"
Cohesion: 0.24
Nodes (3): MCPSecretHandoff, .root, MCPSecretHandoffTests

### Community 67 - "Community 67"
Cohesion: 0.23
Nodes (3): SnapshotInfo, .id, SnapshotStore

### Community 68 - "Community 68"
Cohesion: 0.26
Nodes (4): PeerCodeSignature, .isVerified, .verifiedTeamID, PeerCodeSignatureTests

### Community 71 - "Community 71"
Cohesion: 0.25
Nodes (5): build(), _build_time_profile_index(), _correlate_event(), _swiftui_overlaps(), _time_profile_hot_symbols()

### Community 73 - "Community 73"
Cohesion: 0.20
Nodes (6): AppPreferences, .appearanceMode, .clipboardClearSeconds, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds

### Community 74 - "Community 74"
Cohesion: 0.18
Nodes (5): ClipboardController, CopyFormat, dotenvLine, exportLine, value

### Community 75 - "Community 75"
Cohesion: 0.25
Nodes (6): MCPToolPanel, .body, installedCLIPath(), ToolingStatus, .cliInstalled, .mcpInstalled

### Community 76 - "Community 76"
Cohesion: 0.24
Nodes (4): ProjectModelTests, VaultConfigurationTests, VaultServiceSeamTests, VaultWriteValidationTests

### Community 77 - "Community 77"
Cohesion: 0.27
Nodes (5): analyze(), _bool_text(), _first_int(), _pick_schema(), event_overlaps_window()

### Community 78 - "Community 78"
Cohesion: 0.20
Nodes (10): DashboardProjectRow, .body, .compactBody, .fullBody, .projectIcon, MainProjectIcon, .body, .projectIcon (+2 more)

### Community 79 - "Community 79"
Cohesion: 0.22
Nodes (8): docs, lifetime, path, primary, sensitive, visibility, recipients_file, version

### Community 82 - "Community 82"
Cohesion: 0.36
Nodes (4): analyze(), fanin_for(), _fmt(), in_window()

### Community 86 - "Community 86"
Cohesion: 0.29
Nodes (5): Status, mismatch, unavailable, unsigned, verified

### Community 87 - "Community 87"
Cohesion: 0.25
Nodes (8): VaultResponse, failure, importSummary, ok, project, secret, secretInfos, secrets

### Community 88 - "Community 88"
Cohesion: 0.33
Nodes (4): ServiceManagement, LoginItemController, .isEnabled, .launchAtLogin

### Community 92 - "Community 92"
Cohesion: 0.33
Nodes (3): analyze(), _pick_schema(), top_symbol()

### Community 95 - "Community 95"
Cohesion: 0.33
Nodes (4): AddSecretView, .body, .detectedCategory, .isValid

### Community 102 - "Community 102"
Cohesion: 0.40
Nodes (5): Kind, destructive, ghost, primary, secondary

### Community 103 - "Community 103"
Cohesion: 0.40
Nodes (4): VaultConfiguration, .applicationSupportDirectory, .daemonSocketURL, .vaultFileURL

## Knowledge Gaps
- **274 isolated node(s):** `archive`, `envFile`, `.id`, `.errorText`, `choose` (+269 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 527 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **42 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `VaultViewModel` connect `Community 6` to `Community 14`, `Community 18`, `Community 22`, `Community 24`, `Community 28`, `Community 29`, `Community 36`, `Community 39`, `Community 41`, `Community 46`, `Community 47`, `Community 51`, `Community 52`, `Community 57`, `Community 67`, `Community 73`, `Community 74`, `Community 88`, `Community 96`?**
  _High betweenness centrality (0.104) - this node is a cross-community bridge._
- **Are the 18 inferred relationships involving `VaultViewModel` (e.g. with `AppDelegate` and `AppPreferences`) actually correct?**
  _`VaultViewModel` has 18 INFERRED edges - model-reasoned connections that need verification._
- **What connects `archive`, `envFile`, `.id` to the rest of the system?**
  _274 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.05432098765432099 - nodes in this community are weakly interconnected._
- **Why does `Secret` connect `Community 41` to `Community 0`, `Community 1`, `Community 2`, `Community 4`, `Community 6`, `Community 7`, `Community 9`, `Community 13`, `Community 14`, `Community 18`, `Community 19`, `Community 22`, `Community 27`, `Community 28`, `Community 29`, `Community 37`, `Community 38`, `Community 39`, `Community 44`, `Community 48`, `Community 65`, `Community 74`, `Community 80`, `Community 87`?**
  _High betweenness centrality (0.089) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `Secret` (e.g. with `.copyEnvFile()` and `.exportEnvFile()`) actually correct?**
  _`Secret` has 4 INFERRED edges - model-reasoned connections that need verification._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.06526315789473684 - nodes in this community are weakly interconnected._