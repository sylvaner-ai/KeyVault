# Graph Report - KeyVault  (2026-12-01)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1778 nodes · 4680 edges · 91 communities (69 shown, 22 thin omitted)
- Extraction: 84% EXTRACTED · 16% INFERRED · 0% AMBIGUOUS · INFERRED: 771 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `1fa25436`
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
- Community 87
- Community 88
- Community 89

## God Nodes (most connected - your core abstractions)
1. `Vault` - 91 edges
2. `VaultViewModel` - 72 edges
3. `Secret` - 69 edges
4. `VaultError` - 61 edges
5. `Project` - 61 edges
6. `VaultStore` - 56 edges
7. `LokaliteCore` - 55 edges
8. `VaultRequest` - 51 edges
9. `SecretCategory` - 44 edges
10. `SecretWorkspace` - 41 edges

## Surprising Connections (you probably didn't know these)
- `SpyVaultService` --inherits--> `VaultService`  [EXTRACTED]
  Tests/LokaliteCoreTests/CallerIndependentApprovalTests.swift → Sources/LokaliteCore/VaultService.swift
- `LockGatedVaultService` --inherits--> `VaultService`  [EXTRACTED]
  Tests/LokaliteCoreTests/DaemonUnlockTests.swift → Sources/LokaliteCore/VaultService.swift
- `StubVaultService` --inherits--> `VaultService`  [EXTRACTED]
  Tests/LokaliteCoreTests/MCPToolsTests.swift → Sources/LokaliteCore/VaultService.swift
- `.filteredSecrets` --references--> `VaultViewModel`  [INFERRED]
  Sources/LokaliteApp/Views/SettingsTabs.swift → Sources/LokaliteApp/VaultViewModel.swift
- `.filteredProjects` --references--> `VaultViewModel`  [INFERRED]
  Sources/LokaliteApp/Views/SettingsView.swift → Sources/LokaliteApp/VaultViewModel.swift

## Import Cycles
- None detected.

## Communities (91 total, 22 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.07
Nodes (18): RemoteVaultError, daemon, .errorDescription, unexpectedResponse, RemoteVaultService, makeUnixSockaddr(), SocketIO, VaultSocketClient (+10 more)

### Community 1 - "Community 1"
Cohesion: 0.09
Nodes (5): MCPCommand, MCPServer, SynchronizedVaultService, VaultService, VaultRequestDispatcher

### Community 2 - "Community 2"
Cohesion: 0.07
Nodes (39): CategoryPill, CLIToolPanel, .body, CopyableCommandLine, .body, DashboardProjectRow, .body, .compactBody (+31 more)

### Community 3 - "Community 3"
Cohesion: 0.05
Nodes (22): CategoryIconTile, .body, .color, .systemImage, AddSecretView, .body, .detectedCategory, .isValid (+14 more)

### Community 4 - "Community 4"
Cohesion: 0.06
Nodes (17): MCPSecretHandoff, HandoffError, .errorDescription, writeFailed, .root, SecretReference, ParseError, emptySegment (+9 more)

### Community 5 - "Community 5"
Cohesion: 0.08
Nodes (9): argon2, ExportKDFParameters, VaultCrypto, KeychainStore, Data, VaultCryptoTests, VaultImportCompositeTests, SecretWorkspaceProjectsTests (+1 more)

### Community 6 - "Community 6"
Cohesion: 0.05
Nodes (30): AgentAccessCommand, State, allow, approve, block, .policy, strict, SoftwareUpdater (+22 more)

### Community 7 - "Community 7"
Cohesion: 0.12
Nodes (4): SeedCommand, Vault, .isLocked, .key

### Community 8 - "Community 8"
Cohesion: 0.09
Nodes (16): AddCommand, DeleteCommand, EnvCommand, Add, Delete, List, Use, InitCommand (+8 more)

### Community 9 - "Community 9"
Cohesion: 0.15
Nodes (5): CallerContext, .effectiveAgent, .isAgent, AgentAccessPolicyTests, ClientAgentContextTests

### Community 10 - "Community 10"
Cohesion: 0.08
Nodes (18): ColorSwatches, .body, .body, MainProjectIcon, .body, .projectIcon, Theme, EnvironmentChip (+10 more)

### Community 11 - "Community 11"
Cohesion: 0.06
Nodes (31): CodingKeys, accessedAt, agent, environmentName, id, peerTeam, projectName, secretName (+23 more)

### Community 12 - "Community 12"
Cohesion: 0.11
Nodes (9): main(), _parse_window(), _resolve_run(), _strip_internal(), analyze(), _pick_schema(), analyze(), _first_int() (+1 more)

### Community 13 - "Community 13"
Cohesion: 0.15
Nodes (9): VaultViewModel, .activeEnvironmentName, .appearanceMode, .clipboardClearSeconds, .colorScheme, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds (+1 more)

### Community 14 - "Community 14"
Cohesion: 0.10
Nodes (21): ImportEnvRequest, Mode, createProject, existingProject, ImportEnvView, .body, .canImport, .isCreate (+13 more)

### Community 15 - "Community 15"
Cohesion: 0.15
Nodes (10): approvalTierSkipNotice(), CLIReveal, CLIWrite, enforceAgentRevealPolicy(), ensureNotAgentExfil(), importSummaryLine(), printApprovalTierSkipNotice(), resolveContext() (+2 more)

### Community 16 - "Community 16"
Cohesion: 0.17
Nodes (6): LokaliteMCPTools, .definitions, MCPToolCallResult, invalidArguments, success, unknownTool

### Community 17 - "Community 17"
Cohesion: 0.10
Nodes (17): PopoverSecretRow, .body, .secondaryText, VaultPopover, .body, .content, .copyHintBar, .emptyView (+9 more)

### Community 18 - "Community 18"
Cohesion: 0.07
Nodes (27): GH_TOKEN, HOMEBREW_PR_TOKEN, MACOS_CERT_P12_BASE64, MACOS_CERT_PASSWORD, MACOS_INSTALLER_CERT_P12_BASE64, MACOS_INSTALLER_CERT_PASSWORD, NOTARY_ISSUER_ID, NOTARY_KEY_ID (+19 more)

### Community 19 - "Community 19"
Cohesion: 0.15
Nodes (18): ChipButtonStyle, IconButtonStyle, LinkButtonStyle, Tone, brand, danger, muted, LokaliteLogo (+10 more)

### Community 20 - "Community 20"
Cohesion: 0.12
Nodes (5): Foundation, GRDB, Security, VaultStore, Notification.Name

### Community 21 - "Community 21"
Cohesion: 0.11
Nodes (11): AppKit, LokaliteApp, .body, NSView, DevBadge, .body, MenuBarIcon, .body (+3 more)

### Community 22 - "Community 22"
Cohesion: 0.14
Nodes (6): AgentApprovalCoordinator, ApprovalGrantCache, ApprovalRequest, EnvPair, VaultEnvelope, VaultWireProtocolTests

### Community 23 - "Community 23"
Cohesion: 0.18
Nodes (10): list_logs(), list_signposts(), _point_event(), _read_event_schema(), _read_interval_schema(), _str_of(), extract_process(), extract_thread() (+2 more)

### Community 24 - "Community 24"
Cohesion: 0.09
Nodes (7): ArgumentParser, GetCommand, ImportCommand, ListCommand, RestoreCommand, SetCommand, ShellCommand

### Community 25 - "Community 25"
Cohesion: 0.08
Nodes (21): VaultError, databaseError, decryptionFailed, encryptionFailed, environmentAlreadyExists, environmentContainsSecrets, environmentNotFound, .errorDescription (+13 more)

### Community 26 - "Community 26"
Cohesion: 0.32
Nodes (3): CallerIndependentApprovalTests, DaemonDown, SpyVaultService

### Community 27 - "Community 27"
Cohesion: 0.12
Nodes (15): VaultRequest, add, delete, get, importEnv, list, listEnvironments, listInfo (+7 more)

### Community 28 - "Community 28"
Cohesion: 0.16
Nodes (6): CryptoKit, lokalite, LokaliteCore, ProjectModelTests, VaultConfigurationTests, XCTest

### Community 29 - "Community 29"
Cohesion: 0.18
Nodes (12): angle_grid(), blank(), composite(), dist_grid(), export_icns(), groove(), make_background(), make_icon() (+4 more)

### Community 30 - "Community 30"
Cohesion: 0.13
Nodes (5): PeerCodeSignature, .isVerified, .verifiedTeamID, PeerCodeVerifier, PeerCodeSignatureTests

### Community 31 - "Community 31"
Cohesion: 0.26
Nodes (5): bulkRevealSecrets(), ActivityLogEntry, SecretWorkspace, SecretWorkspaceContext, .displayEnvironmentName

### Community 33 - "Community 33"
Cohesion: 0.20
Nodes (9): _build_xctrace_cmd(), _default_trace_name(), _describe_target(), _forward_sigint(), main(), _print_devices(), _print_templates(), _shell_quote() (+1 more)

### Community 34 - "Community 34"
Cohesion: 0.11
Nodes (13): DashboardSearchField, .focus, ThemedDropdown, .body, .selectedLabel, BorderedActionButton, .body, NSAppearance (+5 more)

### Community 35 - "Community 35"
Cohesion: 0.13
Nodes (13): .secretsContent, ActivityFilter, .isEmpty, AccessSource, app, cli, mcp, Action (+5 more)

### Community 36 - "Community 36"
Cohesion: 0.16
Nodes (11): SettingsView, .dashboard, .filteredProjects, .mainDashboard, MainPane, activity, secrets, settings (+3 more)

### Community 38 - "Community 38"
Cohesion: 0.18
Nodes (9): _bytes_to_file(), _clean_process_name(), Column, extract_backtrace(), first_present(), fmt_attr(), _parse_columns(), _row_dict() (+1 more)

### Community 42 - "Community 42"
Cohesion: 0.18
Nodes (7): export_schema(), _find_text(), _run_export(), RunInfo, toc(), TraceInfo, version()

### Community 43 - "Community 43"
Cohesion: 0.22
Nodes (3): Darwin, AgentDetection, AgentDetectionTests

### Community 44 - "Community 44"
Cohesion: 0.12
Nodes (3): ClipboardController, SessionPolicy, .footer

### Community 45 - "Community 45"
Cohesion: 0.29
Nodes (3): SecretValueRecord, VaultStoreDeletionTests, .timestamp

### Community 46 - "Community 46"
Cohesion: 0.17
Nodes (7): MCPClient, claude, claudeDesktop, cursor, .displayName, windsurf, MCPClientRegistrationTests

### Community 47 - "Community 47"
Cohesion: 0.23
Nodes (4): ActivityLogRecord, ConfigRecord, ProjectRecord, SecretRecord

### Community 48 - "Community 48"
Cohesion: 0.23
Nodes (7): InstallCommand, InstallError, .errorDescription, permissionDenied, URL, .abbreviatingWithTildeInPath, .store

### Community 49 - "Community 49"
Cohesion: 0.14
Nodes (10): .environmentColors, VaultEnvironment, VaultResponse, failure, importSummary, ok, project, secret (+2 more)

### Community 50 - "Community 50"
Cohesion: 0.14
Nodes (13): runs-on, steps, jobs, build-and-test, name, on, pull_request, push (+5 more)

### Community 51 - "Community 51"
Cohesion: 0.20
Nodes (6): CopyFormat, dotenvLine, exportLine, value, EnvFileFormat, EnvFileFormatTests

### Community 53 - "Community 53"
Cohesion: 0.20
Nodes (3): DaemonLockedVaultTests, MCPToolDefinitionsTests, VaultServiceSeamTests

### Community 54 - "Community 54"
Cohesion: 0.32
Nodes (5): InteractiveBody, .body, SelectionGlowBar, .body, View

### Community 56 - "Community 56"
Cohesion: 0.21
Nodes (8): .fullBody, MCPToolPanel, .body, installedCLIPath(), shortPath(), ToolingStatus, .cliInstalled, .mcpInstalled

### Community 57 - "Community 57"
Cohesion: 0.15
Nodes (12): ActivityRow, .actionColor, .actionLabel, .body, .relativeTime, .sourceColor, .sourceIcon, .sourceLabel (+4 more)

### Community 59 - "Community 59"
Cohesion: 0.42
Nodes (10): render(), _render_causes(), _render_correlations(), _render_hangs(), _render_hitches(), _render_swiftui(), _render_time_profiler(), _short_thread() (+2 more)

### Community 60 - "Community 60"
Cohesion: 0.25
Nodes (5): build(), _build_time_profile_index(), _correlate_event(), _swiftui_overlaps(), _time_profile_hot_symbols()

### Community 61 - "Community 61"
Cohesion: 0.20
Nodes (6): AppPreferences, .appearanceMode, .clipboardClearSeconds, .hotkeyShortcutID, .recentSecretNames, .sessionTimeoutSeconds

### Community 62 - "Community 62"
Cohesion: 0.33
Nodes (4): .body, .body, environments, projects

### Community 63 - "Community 63"
Cohesion: 0.20
Nodes (5): EnvironmentAppearanceView, .trimmedName, ProjectAppearanceView, .isCreating, .body

### Community 64 - "Community 64"
Cohesion: 0.27
Nodes (5): analyze(), _bool_text(), _first_int(), _pick_schema(), event_overlaps_window()

### Community 65 - "Community 65"
Cohesion: 0.24
Nodes (3): Carbon.HIToolbox, GlobalHotkeyManager, Notification.Name

### Community 66 - "Community 66"
Cohesion: 0.27
Nodes (4): LocalAuthentication, Notification.Name, Notification.Name, VaultUnlockCoordinator

### Community 67 - "Community 67"
Cohesion: 0.31
Nodes (3): ReferencePolicyError, .errorDescription, RunCommand

### Community 69 - "Community 69"
Cohesion: 0.38
Nodes (3): ProjectSettingsTab, .body, .settingsSection

### Community 70 - "Community 70"
Cohesion: 0.22
Nodes (8): docs, lifetime, path, primary, sensitive, visibility, recipients_file, version

### Community 71 - "Community 71"
Cohesion: 0.25
Nodes (5): Status, mismatch, unavailable, unsigned, verified

### Community 72 - "Community 72"
Cohesion: 0.36
Nodes (4): analyze(), fanin_for(), _fmt(), in_window()

### Community 75 - "Community 75"
Cohesion: 0.25
Nodes (8): CodingKeys, activeEnvironment, createdAt, icon, id, name, path, updatedAt

### Community 76 - "Community 76"
Cohesion: 0.33
Nodes (4): ServiceManagement, LoginItemController, .isEnabled, .launchAtLogin

### Community 77 - "Community 77"
Cohesion: 0.33
Nodes (3): analyze(), _pick_schema(), top_symbol()

### Community 82 - "Community 82"
Cohesion: 0.40
Nodes (5): Kind, destructive, ghost, primary, secondary

### Community 83 - "Community 83"
Cohesion: 0.40
Nodes (4): VaultConfiguration, .applicationSupportDirectory, .daemonSocketURL, .vaultFileURL

## Knowledge Gaps
- **240 isolated node(s):** `daemon`, `.errorDescription`, `unexpectedResponse`, `.errorDescription`, `noResponse` (+235 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 458 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **22 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `LokaliteCore` connect `Community 28` to `Community 1`, `Community 66`, `Community 67`, `Community 3`, `Community 2`, `Community 6`, `Community 8`, `Community 73`, `Community 74`, `Community 78`, `Community 15`, `Community 80`, `Community 48`, `Community 81`, `Community 16`, `Community 14`, `Community 21`, `Community 24`?**
  _High betweenness centrality (0.099) - this node is a cross-community bridge._
- **Are the 15 inferred relationships involving `VaultViewModel` (e.g. with `AppDelegate` and `AppPreferences`) actually correct?**
  _`VaultViewModel` has 15 INFERRED edges - model-reasoned connections that need verification._
- **What connects `daemon`, `.errorDescription`, `unexpectedResponse` to the rest of the system?**
  _240 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.06553128470936691 - nodes in this community are weakly interconnected._
- **Why does `Secret` connect `Community 32` to `Community 0`, `Community 1`, `Community 2`, `Community 3`, `Community 6`, `Community 7`, `Community 10`, `Community 13`, `Community 14`, `Community 15`, `Community 17`, `Community 20`, `Community 21`, `Community 26`, `Community 31`, `Community 36`, `Community 39`, `Community 41`, `Community 44`, `Community 47`, `Community 49`, `Community 68`?**
  _High betweenness centrality (0.088) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `Secret` (e.g. with `.copyEnvFile()` and `.exportExcludingApprovalTier()`) actually correct?**
  _`Secret` has 3 INFERRED edges - model-reasoned connections that need verification._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.08506493506493507 - nodes in this community are weakly interconnected._