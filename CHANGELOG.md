# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the
project uses [Semantic Versioning](https://semver.org/) (pre-1.0: minor = feature, patch = fix/docs).

## [Unreleased]

## [2.29.0] - 2026-11-29

### Changed

- Weirdnet crates at their current releases (themes 0.2, tls 0.3, net 0.8.3, storage, keys, rules, access and more).
- Apple Silicon only on macOS: the builds, the Homebrew formula and the casks are aarch64; no Intel or universal builds.
- About credits the Bragi palette.
- Public content clean-up across docs, site and code comments.

## [2.28.0] - 2026-11-19

### Changed

- Breaking: invite, answer and review links are `weirdnet-muninn://join/…` and `weirdnet-muninn://answer/…`, and MCP resource URIs are `weirdnet-muninn://KIND/ID`. The `muninn://` links and URIs of v2.27.0 and earlier are no longer read (use the plain `mnnn-x1-…` token or a new link), and a bare `weirdnet://` link is refused.
- Breaking: the network comes from weirdnet-net 0.8.0, which sends byte fields as CBOR byte strings (about half the size for large pages). Muninn's request protocol is `/muninn/net/2` and its names protocol `/muninn/names/2`, so this version cannot talk to v2.27.0 and earlier: upgrade every node together.

## [2.27.0] - 2026-11-16

### Added

- `examples/connectors/exchange-bars`: closed 5-minute bars from Coinbase and Kraken, with installer, parser tests and a macOS launch agent for the scheduler

### Fixed

- Connector docs: the candle example's gap alarm tests `landed = 0`, so the retry after a failed run does not alarm

### Changed

- Org permissions and rank rules come from weirdnet-access 0.1.1; every role keeps exactly what it could do (`mnnn org role perms`).
- ACME certificates are ordered through weirdnet-tls 0.2.0; the account, kept certificates, renewal and `mnnn org cert renew` work as before.

## [2.26.0] - 2026-11-15

### Added

- `mnnn schedule edit` changes a connector schedule's options (`--option`, `--unset-option`, `--clear-options`), connector, source, pipeline and rule set without losing its id or state
- `mnnn schedule state NAME [--set KEY=JSON] [--clear [KEY]] [--json]` reads, sets and resets a connector schedule's saved state
- `connector.run` is a rule event: `rule create --on connector.run --if "inserted = 0"` works and `rule events` lists its fields

### Fixed

- Connector docs: a connector pipeline starts with `-` (this run's items), the frame's columns, what fails a run, ids versus names, and a worked candle connector with a gap alarm
- A connector's `host.log` lines were dropped in scheduled runs; they are kept as `log: …` warnings of the run, shown by `schedule runs`
- A connector run that stored nothing no longer fails in `host.pipe()` (the parser refused the empty frame); it pipes nothing, so a quiet run can still fire a gap alarm
- A connector schedule's state is saved only when the run succeeds, as documented (a failed run used to move it); removing a schedule removes its state
- A connector's `host.pipe()` and `connector.run` count only new records as `inserted` (a re-run over stored data says 0); every row given to the sinks is the new `landed`
- Rules in a rule set run only when their `on` matches and their `if` holds (otherwise skipped, not failed); matching rules no longer run twice
- `mnnn spaces run NAME --connector-dry-run` runs the connector (it always failed with "connectors run only from a schedule")
- A connector's `host.pipe()` and `host.run_ruleset()` work when the pipeline has `space:` steps or the rule set has `run-space` rules
- `to-bars` stores each row at its own `period` column (seconds or `5m`/`1h`/`1d`) when no `duration` is given; a row without a usable period is rejected
- Docs and messages no longer say connector schedules arrive in 2.26; they shipped in 2.23.0
- macOS app: turned the App Sandbox off so it opens the shared `~/.muninn` like `mnnn` (2.25.0 kept a separate database in its container; see docs/flutter-app.md)

## [2.25.0] - 2026-11-12

### Added

- Flutter desktop app: a frameless window with themed minimize, maximize and close controls (close only under a Linux tiling window manager)
- Home: tap a project tile to open Projects with that project selected, or a dataset tile to open it in the first Data workspace
- Linux, macOS, Windows and Android packages for the Flutter workbench, plus Arch muninn-app-bin on TAUR. The macOS dmg is not notarized; the Windows setup is unsigned; the Windows MSIX is test-certificate signed; the Android APK and AAB are unsigned sideload builds, not Play or F-Droid uploads

## [2.24.0] - 2026-11-11

### Added
- Weirdnet crates: storage, keys, themes, rules, code spaces and the plugin SDK, pipelines, chart rendering and networking now live in reusable workspace crates (`weirdnet-storage`, `weirdnet-keys`, `weirdnet-themes`, `weirdnet-rules`, `weirdnet-code-spaces`, `weirdnet-plugin`, `weirdnet-pipelines`, `weirdnet-render`, `weirdnet-net`; not on crates.io yet). Database, file, wire, signature and key formats are unchanged and pinned by golden tests: nothing to migrate
- Arch: `muninn-bin` goes to TAUR as part of the release (`scripts/publish-taur.sh X.Y.Z`, after the GitHub release is published); its sources name each architecture, so `.SRCINFO` is right on any host

### Changed
- Network invitations (connect, poll, settle, crossing offers, trust on first use) run in `weirdnet-net` behind host traits; Muninn's accept policy, 50-offer limit, messages and wire format are unchanged

### Fixed
- The TUI import-cancel tests are deterministic; the website CI job pins Dart 3.13.7

## [2.23.0] - 2026-11-09

### Added
- Ingest connector schedules (phase 4): `mnnn schedule add --plugin P --source S [--pipeline PL] [--connector-ruleset R]`; live `host.store_raw`/`pipe`/`run_ruleset`/`fetch`/`state_*` on schedule runs (main only); run fails if a configured pipe or rule set was never called; raw items keep `run_id`; per-schedule state; plugins remove refuses while a schedule uses the connector
- Rule sets and the scheduler (phase 3): `mnnn ruleset list|show|create|edit|remove|add|drop|run`, `rule create --ruleset`; `mnnn schedule add|parse|list|show|edit|enable|disable|remove|run-now|runs` with start_at / run_every / ends_at (or cron), GNU-style dates (`tomorrow 9am`), intervals as date items, short codes or ms, `once`, `--for`, `--tz` (UTC by default), calendar months clamped to the month, past-start handling (`--past next-interval`); `mnnn scheduler tick|run|status`: one lease holder, claims, heartbeats, retries with backoff, abandoned runs, catch-up, overlap, up to 4 runs a pass, missed one-offs skipped. TUI Rules ▸ Tab: Rule sets, Schedules ([docs/schedules.md](docs/schedules.md))
- Plugins (phase 2): `mnnn plugins list|info|install|enable|disable|remove` over code spaces by kind; a Plug menu (Alt+L) with Parsers, Transforms, Analysis, Ingest connectors and All plugins; a prebuilt main's declared kind must match its space's ([docs/plugins.md](docs/plugins.md))
- Plugin SDK 1.3 (`muninn-plugin`, now publishable to crates.io): typed ingest-connector host methods `context()`, `store_raw(name, format, bytes)`, `pipe()`, `run_ruleset(Option<id>)`, `fetch(&Request)`, `state_get`/`state_set`, and `plugin!(run, kind = "…")` declaring a kind in the plugin's info. Outside a connector run they say where they work (the v2.26 scheduler or a dry run)
- `mnnn spaces run NAME --connector-dry-run` (`--source`, `--pipeline`, `--ruleset`, `--option`, `--state`): runs an ingest-connector space with an in-memory context that records store_raw, pipe and run_ruleset instead of doing them; `fetch` is real
- `mnnn code create NAME --template ingest-connector` and [docs/connectors.md](docs/connectors.md)
- Code spaces are now collections of code: a kind, a main and members (`mnnn spaces`, aliases `code-spaces`, `space`). Main calls members and other spaces (`host.call`, `host.call_space`; SDK 1.2.0) with cycle and depth-8 checks; one approval covers the line-up; edited members run at once and show as unreviewed; pins are opt-in
- `space:NAME` pipeline steps and sources
- Rules: a `run-space SPACE` action (CLI, TUI rule editor, ffi) runs a code space with every check `spaces run` makes; project packs carry the space
- `@imports space:NAME as ALIAS`; a space imported as `NAME-imported` (space files, network/org shares, project packs) rewrites the importing mains in the same file or pack to `space:NAME-imported as NAME` instead of only warning
- `run-space SPACE input=action|SOURCE`: pass the triggering action (a one-row frame) or any pipeline source (templates filled) to the space; dry runs name the input
- `pipe - --format csv|json|ndjson` runs the built-in parser as a code space (made on first use, or the one `mnnn migrate` made)
- Code spaces as project items (`mnnn project add --space`); project packs and pipeline files carry spaces with their members' code (imported unapproved, pins kept)
- Code spaces share everywhere code does: `mnnn share space …` (project, journal, space, net), data shared *into* a space (`share KIND X space NAME`), `mnnn spaces export|import` (the `muninn-space` file), the network (peers receive the line-up and member code), org resources, `org give`, `--kind space` endpoints, `org code serve|stop --space`, and org code sync. Imports arrive unapproved with pins kept; a clash lands as `NAME-imported`
- TUI Code spaces window: `S` share (and the ⇪ Share button), `p` add to project, `g` give to an org; the share picker offers `space · NAME` targets
- `mnnn code parsers --install` also makes the built-in parsers' code spaces
- `mnnn status`: home, database, counts, and a reminder when code still needs `mnnn migrate`
- `mnnn migrate`: one space per code, kinds inferred, pipelines rewritten; dry run, backup, safe to rerun; offered once after upgrade
- TUI: Code menu (Code spaces, Code, Migrate, Live pipes, Pipelines) and a Code spaces window

### Changed
- Flutter app: Code and Plug menus; code-space collections (members, main, pin, migrate); plugin info, install and remove; rule-set membership and run; schedule preview with for / overlap / catch-up; + New… on project, org, and net share pickers; backup create; data filters, sort and coverage; theme edit, new, import and export; header size; MCP add; site announce; exchange offer and accept; shard-backup key restore; live send, host and join; pipe a code result
- Create-then-share: net `--create-to` / **+ New exchange…** offers a key exchange; review `--create` for every ReviewKind; `project add --create result SERIES` (series must exist); FFI `share_create_*`
- Scheduler liveness: continuous only when the same holder wrote the last tick within 120s (quick restart across a deadline is a miss, not a fire)
- Scheduler: missed one-offs skip on restart after the deadline (daemon-alive vs cold gap), not a 60s grace; `rule edit --every/--cron` migrates onto schedules; `once` ends_at_input is `auto (once)`
- 2.25 database migration: each project's rules become a rule set owned by the project; scheduled rules become rule set `NAME (scheduled)` plus a schedule (node's zone, next run from the last). `rule create --every/--cron` make a rule set and schedule (deprecated); `mnnn rule tick` runs `mnnn scheduler tick` (deprecated); the cert expiry watcher is a rule, rule set and schedule. New dependency: `parse_datetime`
- TUI menu bar: File · View · Data · Proj · Code · Plug · Net · Orgs · Keys · Theme · Help (the long `Alt+letter` hint shows from about 100 columns)
- The code table is now `code` (ids kept); menu bar labels shortened (File View Data Proj Code Net Orgs Keys Theme Help)
- New tagline: "data goes in, your magic transforms it" (README, About, the app, the website and package descriptions)
- The GitHub Actions release workflow now builds the Windows setup installers

### Fixed
- `cargo clippy --workspace --all-targets` is clean (tests/site.rs, muninn-ffi; no behavior change)

### Deprecated
- `code:NAME` pipeline steps (one release; `mnnn migrate` rewrites them)

## [2.22.3] - 2026-11-07

### Fixed
- Deploy documentation - separated install by platforms

### Changed
- Windows winget PackageIdentifier for the TUI/CLI is now `WeirdBrains.muninn.tui` (was `WeirdBrains.Muninn`, reserved for the Flutter app MSIX/Store identity). Existing winget users: `winget uninstall WeirdBrains.Muninn` then `winget install WeirdBrains.muninn.tui`.

### Added
- Flutter app: File ▸ Import… and Export… (CSV, Parquet, JSON), opening the store for writes after unlock
- Flutter app: File ▸ Preferences… edits the saved theme, mode, time range and dataset in preferences.toml (shared with the TUI)
- Flutter app: Projects can create, rename, describe and delete projects, and attach or detach a series (the same store APIs as `mnnn project` / the TUI)
- Flutter app: read-only Net status and peers (`mnnn net status` / `mnnn net peers`); the node key stays in Rust
- Flutter app: Orgs list and detail (`mnnn org list` / `mnnn org show`); no keys or mirror snapshots leave Rust
- Flutter app: read-only Keys status (`mnnn keys status`); master key, words, shards and wrapped keys stay in Rust
- Flutter app: pinch-to-zoom and pan on the Data chart (inside the selected time range), with TUI-style layer toggles
- Flutter app: TUI keybinding parity for Help, navigation, Data/Projects/Net/Orgs, chart layers and zoom (same keys; platform exceptions in docs/flutter-app.md)
- Flutter app: in-app Help from the same embedded docs as `mnnn help` and the TUI (`?` / F1, search, keybindings)
- Flutter app: Keys init, rotate, rekey, export, recover and re-issue shards; recovery words and shards are shown from a Rust-held one-time session
- Flutter app: Net start/stop, connect, invites, relays and sharing (`mnnn net`); the node identity stays in Rust
- Flutter app: Orgs create, edit, remove, join, apply, leave, members, roles, resources and hosting (`mnnn org`); host certificates stay in Rust
- Flutter app: Project extras — journals, live searches, reports and import/export archives (`mnnn journal` / `search` / `report` / `project import|export|add`); archive bytes stay in Rust
- Flutter app: Data chart layers for high/low envelope, moving averages (sma/ema), wick, gap and zero-volume markers (`e m w g z`, `M`/`N`), matching the TUI
- Flutter app: Data ▸ Sources… and Data ▸ Symbols… (`mnnn sources` / `mnnn symbols`) — list, add, rename and remove sources, inspect and save stored items, list pairs and aliases, and add a symbol; chart keys `[` `]` `{` `}` `@` set the visible window among loaded bars
- Flutter app: Net leftovers — settings (`mnnn net config`), connections (trust/remove), key exchanges (verify/label/revoke, list and fetch what a peer shares), network search, broadcast and dark shards; exchange tokens, shard blobs and the master key stay in Rust
- Flutter app: Projects windows for code spaces, live pipes and pipelines (`mnnn code` / `pipe` / `pipeline`); compiled plugin output stays in Rust, the source the user wrote is editable in the app
- Flutter app: Projects windows for rules, reviews and notifications (`mnnn rule` / `review` / `notify`); review invite links are public like net invites, and exchange tokens stay in Rust
- Flutter app: journal extras — word-span highlights, notes on words, images (path-only), copy entries, document export/import and print (`mnnn journal`); image bytes stay in Rust
- Flutter app: live-search refine/overwrite with sidebar filters and apply-to-Data (Shift+F), plus report records sections and PDF/preview export (`mnnn search` / `mnnn report`); file bytes stay in Rust
- Flutter app: Data tiling workspace, sidebar toggle and multi-tile focus matching the TUI (`Ctrl-w` besides `t`, `Ctrl-b`, Tab, Alt-1…9); layout is session-only and themes stay shared
- Flutter app: Net exchange export/restore (password-sealed; secrets stay in Rust), broadcast to `org:SLUG`, network search `--only` a subset of peers, and giving a code space to an owned organization
- Flutter app: pipe standard input (`-`) with `--format`, `--chunk` and `--keep-header`; pipeline tee, end-in-model and a monitor matching the TUI designer
- Flutter app: Net ▸ MCP… (list servers/clients, tools and approvals; tokens stay in Rust) and Peers, messages & live (TUI `W`: stored messages and sessions; sending and joining stay in the TUI)
- Flutter app: Orgs rest — templates, domains, certificates/ACME, browse, fetch/give/mirror, sync-code, endpoints, org projects, code serve and member sign-in (`mnnn org`); certificate PEM and private keys stay in Rust
- Flutter app: tiling extras — named layouts (`[tui.layouts]`, shared with the TUI), the history bar (`Y` / `u` / `U`), File ▸ Authors… (`A`), per-tile chart layers and viewport, linked list↔chart pan, and found-views when applying a journals or records search
- Flutter app: pipeline monitor as a Data workspace tile (`monitor:PIPELINE`, shared with the TUI)
- Flutter app: journal word-cursor highlighting and image thumbnails (downscaled PNG preview; original bytes stay in Rust)
- Flutter app: model/record viewer so a found-records hit opens that model and record (schema edits stay in the TUI/CLI)
- Flutter app: code-result workspace tiles (`code:SPACE`, TUI `T`); pipeline-view keys (`view:PIPELINE/NODE`) render the same way when present in a layout
- Flutter app: live workspace tree written to `[tui.layout]` after unlock (shared with the TUI)
- Flutter app: model designer can create and edit fields as a draft, preview and apply migrations, roll versions back, and attach model-owned rules (`mnnn model` / TUI `D`)
- Flutter app: model designer restores dropped fields by id (TUI `u`), imports and exports templates (`builtin:bars`, `.template.json`), creates, edits and bulk-updates records, and tests, dry-runs or runs a model-owned rule on the last history action (TUI `x` / Enter)
- `scripts/flutter-dist.sh` builds Linux tarball, `.deb` and `.rpm` packages of the Flutter app, and a macOS `.dmg` with `Muninn.app` plus an Applications shortcut (package name `muninn-app`, separate from the TUI `muninn` packages)
- Homebrew cask `packaging/homebrew/Casks/muninn-app.rb` (`brew install --cask weirdbrains/tap/muninn-app`) for the Flutter `Muninn.app`; `scripts/fill-sums.py` fills its sha256 when the Flutter `.dmg` is in `SHA256SUMS`. A local eyeball copies the cask into a personal tap and points `url` at the built `.dmg` with `file://`
- Android: a release APK can be built with `flutter build apk --release --target-platform android-arm64` once the SDK licenses are accepted and Android Studio's JBR is on `JAVA_HOME`

## [2.22.0] - 2026-11-05


### Breaking: ingest stores raw data
- `mnnn ingest` (csv, json, path, every service) and the TUI import now store what arrives as it is and make no bars. Bars come only from a pipe or pipeline you set up (`source:NAME > code:parse-csv > code:to-bars?symbol=… > model:bars`); see docs/ingest-csv.md
- `--symbol`, `--duration`, `--map`, `--rejects`, `--delimiter`, `--quote`, `--escape`, `--no-header`, `--skip-rows` and `--records` on ingest still parse but are ignored with a warning; scripts that relied on them must add a pipeline step
- The `import` history event's `inserted` now counts items stored, not bars; rules such as `inserted > 0` now fire when new data arrives
- `mnnn sources remove` also deletes the source's stored data
- Bars already in a database stay and work as before; no migration is needed

### Changed
- Ingest stores data as it arrives and nothing more: `mnnn ingest csv|json|path`, the HTTP, Redis, SQLite and Postgres services and the TUI import keep each file, page or read byte for byte in its source (`source_data`), and never ask about symbols, bar lengths or columns or make bars. The only questions left are the password and, rarely, the source, which defaults to the folder's name (a service's host or file)
- Bars come only from pipes and pipelines you set up: `source:NAME > code:parse-csv > code:to-bars?symbol=BTC/USDT&duration=5m > model:bars`
- `--symbol`, `--duration`, `--map`, `--rejects`, `--delimiter`, `--quote`, `--escape`, `--no-header`, `--skip-rows` and `ingest json --records` are ignored with a one-line warning naming the code space option that replaces them
- The TUI import has only a source field, previews raw lines and leaves the view as it is
- SQLite, Postgres and Redis reads are stored as NDJSON with their values' own types; each HTTP page is stored as its own item
- The `import` history action and rules: `inserted`/`stored` count items stored, plus `bytes`
- `fill-sums.py` (release CI) skips the Homebrew cask or winget manifests with a warning when the dmg or a setup.exe is missing; a missing tarball still fails
- Docs: the unsigned Windows installer and SmartScreen ("More info", "Run anyway"), and winget seeming to hang at "Starting package install"
- New tagline: "Local, encrypted workbench for market data with peer-to-peer data workflows"

### Added
- `source:NAME` pipe and pipeline node: a source's stored items, one row each (`text name format locator received_at item source`)
- Code step options: `code:SPACE?key=value&…`, read with `host.options()` / `host.option(name)` in the SDK
- parse-csv options `delimiter`, `quote`, `header=false`, `skip_rows`; parse-json `records`; to-bars options `symbol`, `source`, `duration`, `map`, `rejects=fail`, `drop_zero_volume`, `check=false`, with rejected rows as a second `Rejected` table
- A `model:bars` save adds only bars not there yet ("N new bars, M already there"), so pipelines can run again
- `mnnn sources data NAME` and `mnnn sources cat NAME ITEM`; `sources list` shows each source's items and bytes
- Flutter app: the theme, time range and open dataset are saved in `preferences.toml` (shared with the TUI) and restored on launch; hovering or touching the chart shows the bar's values

### Fixed
- Windows uninstall removes exactly Muninn's folder from the user PATH (any case, trailing backslash or semicolon), keeping every other entry and the REG_EXPAND_SZ type; reinstalling never adds it twice
- `scripts/cross-windows.sh` packages the binary from `CARGO_TARGET_DIR` (default `target/`), so a release zip is the exe just built and not a stale one left under `./target`

## [2.21.0] - 2026-11-04

### Added
- Flutter desktop and mobile app in `app/` (`flutter run -d linux`): the shared themes, the TUI's menus, a phone layout with bottom navigation, and a read-only Home of projects and datasets

### Changed
- Cargo workspace: the `muninn-core` library and `muninn_ffi` for the app; `mnnn` is unchanged
- About Muninn comes from one place for the TUI, the app and the site

## [2.20.1] - 2026-11-04

### Added
- The Muninn raven logo on the website (themed for dark and light), its favicons, and the Windows and macOS installer and app icons
- Markdown is rendered in the TUI: journal entries and help topics show headings, bold and italic, code, lists, quotes, tables, links and rules in the theme's colours; `r` switches to the source
- Windows installer `muninn-<ver>-<arch>-windows-setup.exe`: per-user, no admin, adds `mnnn` to PATH and a Start Menu entry
- macOS `muninn-<ver>-macos.dmg` with a universal Muninn.app that opens the TUI in Terminal
- Homebrew tap: `brew install weirdbrains/tap/muninn` (or `--cask` for the app); winget id `WeirdBrains.Muninn`
- Global `--log-file PATH` (`MUNINN_LOG_FILE`) sends logs to a file instead of stderr, for the TUI and every other command

### Fixed
- First run on Windows and macOS: an empty or mistyped password asks again instead of aborting, a failed `mnnn keys init` no longer leaves a database that blocks the next try, and the launchers pause so the recovery words can be written down

### Changed
- The `.deb` requires glibc 2.39 (Ubuntu 24.04, Debian 13 or newer)
- HTML exports and org sites drop unsafe link targets (`javascript:`, `data:` …) from Markdown
- The relay guide generates the password with `openssl rand -hex 32`
- A relay announces only routable addresses (just its `--external` ones when set), and invites skip circuits through unroutable relays; the relay guide lists the public relay's peer ID and the port 80 ACME needs

## [2.20.0] - 2026-11-03

### Added
- MCP server (`mnnn mcp serve`, stdio or HTTP on 127.0.0.1:4743): journals, entries, projects, models and records, reports, live searches, views, org resources and executables as MCP resources and tools
- MCP clients are named, revocable and have a role (read by default; write, run, full); writes and runs are recorded in history, refusals as `mcp.denied` (`mnnn mcp client …`)
- External MCP servers (`mnnn mcp add/list/show/edit/remove/tools/call`, Net ▸ MCP… in the TUI), with credentials kept in the encrypted store and never printed
- Rule sets call external MCP tools (`then mcp SERVER TOOL k=v`) and read them in conditions (`mcp:SERVER/TOOL.path`); each tool needs approval before its first call (`mnnn mcp approve`)
- Built-in HTTPS for the MCP server with automatic Let's Encrypt certificates, renewed while it runs (`mnnn mcp serve --tls-domain mcp.example.com --tls-email you@example.com`, `--acme-staging`, `--acme-challenge http-01|tls-alpn-01`, or your own `--tls-cert`/`--tls-key`; `[mcp]` and `[mcp.acme]` in preferences); with TLS it listens on 0.0.0.0:443
- An nginx configuration and certbot guide for running the MCP server behind a proxy (`packaging/nginx/muninn-mcp.conf`, `docs/mcp-proxy.md`)

### Fixed
- Log lines no longer draw over the TUI: while it runs they go to `<home>/logs/tui.log` (`MUNINN_LOG` and `-v` still set the level), and a node with no known peers no longer warns "Failed to trigger bootstrap" every few seconds

## [2.19.0] - 2026-11-02

### Added
- Live collaboration between nodes that exchanged keys (see `docs/collaboration.md`):
  - messages, direct or about an item (`mnnn msg`), kept on both sides, retried until delivered, and notifying as `net.message`
  - live editing of entries, journals, code spaces and records (`mnnn live`); edits merge without loss, and presence and cursors are shared
  - the peers view (`mnnn peers`, `W` in the TUI): what each peer shares, live sessions you're invited to, org executables and sites
  - running a peer's org executables with its role checks (`mnnn peers run`), with the output streamed back in chunks
- `muninn.live.v1` protobuf messages and the `Live/Open` gRPC bidirectional stream (`proto/muninn/live/v1/live.proto`): live sessions, messages and run output are pushed over TLS authenticated with each node's identity key (TCP 4742 by default; `net config --collab-port/--collab-bind/--collab-advertise`)
- Polling over the peer connection as the other transport (`--transport poll`, `MUNINN_COLLAB_TRANSPORT=poll` or `net config --collab-transport poll`, for containers). Nodes fall back to it for each peer that polls, has no listener or can't be reached over a stream, and record why
- `mnnn live watch`: follow a session as it changes

## [2.18.0] - 2026-11-02

### Added
- Notifications: built-in events (exchange requests, org applications, review comments, suggestions and votes, sync conflicts, org code waiting for approval, Muninn warnings, broadcasts) notify you; kinds can be muted
- A header bell with the unread count, and a Notifications window (`!`) whose `Enter` opens the linked review, org, journal, project, rule or history step
- `mnnn notify list/show/read/unread/send/kinds/mute/unmute`
- Rule sets: a `notify` then-action, and `notification` and `net.broadcast` triggers
- Node broadcasts: `mnnn net broadcast TOPIC TEXT --to nodes|connections|all|org:SLUG`, and a `broadcast` rule action
- Notifications are stored in their own table and synced to linked nodes

## [2.17.0] - 2026-11-01

### Added
- Org site templates in the app: edit a template's HTML and CSS in the TUI (Orgs ▸ Templates, `7`) or `$EDITOR` (`mnnn org template edit ORG T [--css]`), manage its files, and use it (`u`)
- Live template previews through the local site, good for an hour: `mnnn org template preview ORG T`, `p` / Ctrl-P
- Build steps for compiled templates (React, Jaspr, …), run in a scratch copy and asked for on each node before a new or changed command: `mnnn org template build ORG T --cmd CMD --src DIR [--out DIR]`, `b` / `B`
- Site announcements: a starting or stopping site tells the org's nodes, your linked nodes and (public orgs) connections where it is; `mnnn org sites`, `mnnn org announce`, the Site page
- `mnnn org template show` and `remove`, and `asset --remove`

## [2.16.1] - 2026-11-01

### Added
- The Muninn 2.0 announcement, linking the 1.0 announcement for the core features: `mnnn help announcement-2.0`
- A plan for deploying a public relay (systemd, DNS, firewall, ACME): `mnnn help deploy-relay`

### Changed
- License: BSD 3-Clause, copyright Weird Brains (was MIT)

### Fixed
- In-app help no longer treats links to images as broken help topics

## [2.16.0] - 2026-11-01

### Added
- Pipes: run data from any live search, journal, model query, code space or standard input through code spaces and filters, saving to journals, models, projects, orgs or the network on the way: `mnnn pipe`, or `>` in the TUI
- Pipelines: saved, versioned graphs of sources, code, views and filters ending in model tables, with export and import: `mnnn pipeline create|run|export|import`
- Pipeline Designer and live tiles: build pipelines node by node and watch each view as a live chart or table beside a monitor: `E` in the TUI (Projects ▸ Pipelines…)
- Parser code spaces: built-in CSV, JSON and NDJSON parsers and to-bars: `mnnn code parsers`, `mnnn pipe - --format csv`
- Model design templates: export, import and share model designs; bars are a built-in template: `mnnn model export|import`, `mnnn model templates`
- Org TLS: org domains with your own certificate, else Let's Encrypt (auto-renewed), else self-signed: `mnnn org domain add`, `mnnn org cert status`
- Scheduled rule sets and a built-in certificate expiry watch: `mnnn rule create … --every 6h` or `--cron "0 3 * * *"`
- Website and screenshots: a single-page site in the Muninn theme with a screenshot of every feature (site/, docs/website.md)

### Changed
- Standard input is no longer parsed by Muninn: add a parser step or `--format`
- Bars are records of the built-in bars model; upgrading moves them losslessly

### Fixed
- Reviews: an untitled review's thread no longer names its subject twice, and a new comment is not repeated below the thread

## [2.15.0] - 2026-10-31

### Added
- Share: send any view's item to anything that takes shares (projects, a new journal entry, code space inputs, connections). Press S or click the share button, or run mnnn share
- Clickable hints: every key shown in a hint is also a button you can click

### Changed
- Docs cover every subcommand; the old net exchange man pages are gone; the repository is now WeirdBrains/muninn

## [2.14.0] - 2026-10-30

### Added
- Review copies: joining copies what is reviewed to your node; `mnnn review view|show` refresh it when the author's node answers and show the copy otherwise (TUI Reviews, Joined tab: Enter)
- Offline review work: comments, suggestions, highlights and votes made while the author's node is unreachable are kept and sent on `mnnn review sync` (or s in the TUI), and by a running node every few minutes
- Record reviews make their model on the reviewer's node or add the missing fields, additively; recorded in history as `review.model`
- Closed, dropped or left reviews keep their copy archived and read-only; `mnnn review remove` forgets it

## [2.13.0] - 2026-10-30

### Added
- Code scopes: every code space is global, user or organization, shown and filtered with `mnnn code list --scope user|org|org:NAME|global` and in the TUI (C, f cycles)
- Code permissions: roles grant code.view, code.run, code.edit and code.manage (nested); older roles carry over (resources.manage, call, read)
- Per-node served code: `mnnn org code list|serve|stop ORG [SPACE]` picks which of an org's spaces this node runs, also for joined orgs
- Give code to an org with `mnnn org give ORG code SPACE` or g in the TUI; members pull it with `mnnn org sync-code ORG` (new, changed or same; approval asked before running)
- Executables in protobuf: `GET /o/ORG/api/executables`, `POST /o/ORG/api/run/NAME`, gRPC `muninn.code.v1.Executables/List` and `<pkg>.<Service>/Run`, `.proto` files under `/o/ORG/proto/`, and gRPC server reflection
- Gated private sites: `mnnn org edit ORG --gated on` shows guests a landing, sign-in and join page only; members sign a browser in with `mnnn org sign-in ORG --site URL` (one-time link, 12-hour cookie)
- Web invite links: `mnnn org member invite` prints `https://HOST/o/ORG/join#…` while the site is served; the invite stays in the fragment and the join page starts the key exchange
- Built-in executables shipped with Muninn (invite-redeem, membership-apply): `mnnn code builtin list|show|override`

## [2.12.1] - 2026-10-30

### Added
- Peers behind a relay stayed unreachable after connecting: each of the relay's addresses made its own circuit and the first failing one cancelled the rest; one circuit per relay is used now, the most reachable
- Fe80 and Docker bridge addresses are never offered or announced, even inside relay circuits

## [2.12.0] - 2026-10-30

### Added
- Python code spaces are translated in process (ruff_python_parser 0.0.20 into vendored python-ast 1.1.0 codegen, Apache-2.0, no pyo3/libpython); MUNINN_RYTHONC is gone
- Checked against Rython test files: output matches CPython-based rythonc 1.1.0 on all 44 (goldens made in dev only)

## [2.11.2] - 2026-10-30

### Added
- External addresses: `mnnn net config --external node-a.example.com:4741` (or net.external_addresses) announces a public name or IP and puts it first in invite links
- Invite links leave out Docker bridge addresses (172.17/16, 172.18/16)

## [2.11.1] - 2026-10-30

### Added
- Peers are named after their user, and a connection name works wherever a peer is asked for
- Entrusting shards to a trusted connection no longer asks about short codes
- Piping output into head no longer panics
- Journal entry times show local time
- Invite links leave out IPv6 link-local addresses

## [2.11.0] - 2026-10-30

### Added
- Linked nodes sync all of a user's data end to end encrypted (`mnnn sync status|now`), about once a minute while a node runs
- Conflicts keep the newer row and save the other (`mnnn sync conflicts|show|resolve`); an edit beats a delete
- Bars sync on request (`mnnn sync bars`); revoked nodes are not served

### Changed
- Other nodes' history is added under local ids; a linking node drops its old identity

## [2.10.0] - 2026-10-30

### Added
- User identities: each node acts for a user, linked nodes are approved and can be revoked (mnnn user show|link|approve|nodes|revoke)
- Connections with trust, recorded in history (mnnn connection list|trust|remove; TUI Net ▸ Connections…, t)
- One invite system for connections, orgs and reviews (mnnn invite create|list|revoke|accept|decline; TUI Net ▸ Invites…)

### Changed
- Orgs belong to users (existing orgs move to the current user) and a member's linked nodes act with the member's role
- Dark shards go only to trusted connections (the TUI lists only those; mnnn net shard entrust asks first); reviewer names come from the user
- The Net window's Connections page is now Nodes; pages 1–9 and 0

### Fixed
- A withdrawn or used invite link now fails for whoever uses it instead of looking connected

## [2.9.2] - 2026-10-30

### Fixed
- Net status, peers, requests and exchanges show times in local time with the UTC offset (were UTC without a label)
- Dark-shards docs: entrust takes the words, shards or an exported master key file, not the unlocked database

## [2.9.1] - 2026-10-30

### Changed
- The Net menu groups node actions under Node and dark shards under Dark shards, and adds Invite or connect

### Fixed
- The menu bar fits in 80 columns (Network and Organizations are now Net and Orgs; the hint shows only when there is room)
- Dropdowns open below their category and never cover the menu bar on short terminals

## [2.9.0] - 2026-10-30

### Added
- Key exchanges run automatically between nodes: connect, org apply/join/invite, reviews and shares show only the action and its status
- Connect requests with accept/decline (mnnn net requests|accept|decline), trust on first use pinned to the node key, and a warning when a known label changes key
- Invite links (mnnn net invite, muninn://join/...) usable from the CLI, a TUI paste or a link
- Net.autostart (default on) and hosting.autostart (default off), settable in prefs, CLI and TUI
- TUI dark-shard entrust form: pick peers, set the threshold, masked shard password, per-peer status and a restore check

### Changed
- The low-level token exchange stays under mnnn net exchange as an advanced command

### Fixed
- The TUI highlight prompt no longer prefills @

## [2.8.0] - 2026-10-30

### Added
- `mnnn review`: request, invite, join, view, comment, suggest, highlight, vote, withdraw, accept, reject, merge, close, reopen, drop, leave, remove and revisions
- Review links: single-use key exchanges scoped to one review, with per-review permissions
- Merges make numbered revisions (`mnnn review revisions`); conflicts are reported unless `--force`
- TUI: the Reviews window (`V`, Projects ▸ Reviews)
- Rules can react to `review.*` actions

### Fixed
- Rules can react to organization actions (`org.*`)

## [2.7.0] - 2026-10-30

### Added
- Organizations owned by your node, private and members-only by default, public or open on request - mnnn org create|edit|remove|list|show, or G (Organizations menu) in the TUI
- Roles with ranks and permissions (owner, admin, user, viewer, plus your own) and default roles for applicants and invitees - mnnn org role list|perms|create|edit|remove, mnnn org member defaults
- Membership through org key exchanges: browse a node, apply, approve or reject, invite and join, change roles, kick (keeping, archiving or publishing what they gave) and leave - mnnn org browse|apply|sync|join|leave, mnnn org member approve|reject|invite|role|kick
- Org resources and projects: add or give journals, projects, reports, models, searches and code, publish to members or everyone, archive, fetch - mnnn org resource|publish|unpublish|project|give|fetch
- Endpoints that run rules, code spaces or record queries, gated by role - mnnn org endpoint add|list|remove, mnnn org call
- HTTPS org sites with HTML, JSON and gRPC (muninn.org.v1.Org), templates with assets, member-signed requests and mirrors; off until started, localhost by default - mnnn org host start|stop|status, mnnn org template, mnnn org sign, mnnn org mirror
- Short-lived certificates: self-signed at each start, or Let's Encrypt via ACME (opt-in with a domain and email) renewed automatically - mnnn org cert status|acme|renew

## [2.6.0] - 2026-10-30

### Added
- Peer-to-peer node over TCP and QUIC with Noise encryption, local discovery (mDNS), a wide network (Kademlia) and relays with hole punching; off until started - mnnn net start|status|stop, or K (Network menu) in the TUI
- Key exchanges authenticated by signed offer/answer tokens and a short code to compare; verify, label, revoke and back up (age-encrypted) - mnnn net exchange create|accept|verify|revoke|export|restore
- Opt-in sharing per exchange or with all exchanges; list, fetch and import a peer's shared items, and run live searches across peers - mnnn net share|list|fetch|search
- Dark shards: the master key split among peers, each shard sealed with your password so holders cannot read it; recover from peers - mnnn net shard entrust|restore
- Peers, relays, settings and history of every network action (never keys, words, shards or passwords) - mnnn net peers|relay|config, Network window pages 1-8

## [2.5.1] - 2026-10-29

### Changed
- Bars fields from imports can be renamed, retyped, re-constrained or dropped like any field, with plans, versions and rollback (v0 is the shipped design); the bars keep their imported values - mnnn model edit bars, or D > bars in the TUI
- Bars records can be created, updated in any field and deleted, and the bars model renamed or removed (removing deletes every bar, after asking) - mnnn model record create|delete bars, mnnn -y model remove bars

### Fixed
- Imports, charts, filters, exports and archives keep working after bars fields change; searches naming a renamed or dropped field say so

## [2.5.0] - 2026-10-29

### Added
- Code spaces in math, Polars, Rust or Python (via Rython), compiled to native plugins - mnnn code create NAME --lang L, or C (Projects > Code spaces) in the TUI
- Run over any model with filters, grouping and sorting; results are tables, charts, text or tiles - mnnn code run, or r in the code window
- Plugins load, update and create records and models through the host API, recorded in history; new or changed code asks before its first run - mnnn code approve
- Builds cached by content hash; prebuilt plugins load too; the SDK uses a stable C ABI (v1) - mnnn code build|check|sdk
- Code spaces join projects, report sections, rules and archives (source only) - mnnn project add --code, mnnn report add --code, then-action run-code

## [2.4.0] - 2026-10-29

### Added
- Model designer: typed fields with constraints, drafts, migration plans, apply and roll back - mnnn model create|edit|plan|apply|rollback, or D (Data > Model designer) in the TUI
- Records for any model with filters, text search, sort, group and totals - mnnn model record create|update|list|show|delete, or r in the designer
- Bars take added fields of their own; built-in bar fields stay fixed
- Rules feed models - then-actions model-create|edit|apply|remove and record-create|update|delete; rules can live in a model (--model)
- Live searches and report sections over records - mnnn search save --model M --where COND, mnnn report add --model M
- Projects and archives carry models with their versions, records and rules - mnnn project add --model

## [2.3.0] - 2026-10-29

### Added
- Rules on action-history events with conditions — `mnnn rule create NAME --on KIND --if COND --then ACTION`, or Projects ▸ Rules… (R) in the TUI
- Then-actions: status message, run a live search, export a report or journal, add to a project, write an entry or note
- Rules live standalone, in a journal or live search, and in project rule sets — `mnnn project add --rule`; archives carry them, imported switched off
- Test and dry-run rules against any action — `mnnn rule test|dry-run [RULE] [--action ID]`, or t / x in the TUI; `mnnn rule events` lists kinds and fields
- Rule runs recorded in history with loop protection (no re-entry, depth 3, 50 runs per action)

## [2.2.0] - 2026-10-29

### Added
- Reports: build from text, records, series, journals, projects, authors and a code placeholder — `mnnn report create|add|edit-section|move|export|preview`, or Reports… (O) in the TUI
- Document export in PDF, Word, HTML, LaTeX, JSON, CSV and text, rendered in pure Rust from LaTeX — `--format` on `report|journal|project export`, or E in the TUI
- Journal export, import and print — `mnnn journal export|import|print` (`--save-only` keeps the PDF), or E / P in the TUI
- Project archives that restore everything — `mnnn project export` (.mnnp) and `mnnn project import`, or E / I in the TUI
- Bars as documents — `mnnn export --format pdf|docx|html|latex`

## [2.1.0] - 2026-10-29

### Added
- Live searches: saved searches that always run on current data; mnnn search save|run|fork|edit, or B to save and F to open them in the TUI
- Projects: live searches, results and journals together; mnnn project create|add|show, or Projects ▸ Projects… (P) in the TUI, with a in the sidebar to add a series
- Journals: Markdown or LaTeX entries with images, notes and highlights on selected words; mnnn journal new|write|note|highlight|attach, or J in the TUI (v selects, m highlights, n notes)
- Fork a journal into a project and copy selected entries to another or a new journal: mnnn journal fork|copy, or f and c in the TUI
- Projects menu (Alt+P) in the TUI and help topics live-searches, projects and journals

## [2.0.0] - 2026-10-29

### Added
- Authors: `mnnn author add --name NAME [--email E] [--detail k=v]`, `list`, `show`, `edit`, `remove`, `use`; in the TUI `A` (**File ▸ Authors…**) adds, edits, deletes and picks the current author, shown in the header
- Action history: imports, exports, filter and time range changes, theme changes, sources, symbols and author changes are saved with their author; `mnnn history list|show|tree`
- Step back and forward through the history: `u` / `U` in the TUI or `mnnn history back|forward|goto` restore filters, time range and theme; acting after a step back starts a fork, and every branch is kept
- History bar: `Y` (**View ▸ History**) opens a collapsible left pane with the action tree and its forks; Enter or a click goes to an action

### Changed
- The database schema moves to version 5 (new authors, settings and actions tables); 1.x databases upgrade in place on first open

## [1.16.0] - 2026-10-29

### Added
- Time range on every view: press `T` (or **Data ▸ Filters ▸ Time range…**, or click the sidebar's `time` row) to pick a date and time from, then to; lists, charts and the sidebar show only bars in that range, `x` leaves an end open
- Symbol filter: `m` in the sidebar (or **Data ▸ Filters ▸ Symbol**) lists only the checked symbols

### Fixed
- Sidebar search found no symbol when typed with `-` or `_` (`btc-usdt`) or with words in another order (`binance btc`)
- The import preview showed `?` as the symbol for names like `Kraken-ETHUSDT_1h.csv` although the import found it

## [1.15.0] - 2026-10-29

### Added
- Set where data came from: `mnnn ingest path <DIR> --source coinbase` (also `ingest csv` / `json`), or in the TUI import press `s` and type it; left empty, each file's source is the exchange in its name (`coinbase_BTC-USD_5m.csv` → `coinbase`), else `local` in the TUI
- The TUI import preview shows the source each file will get, e.g. `source kraken (from name)`

## [1.14.0] - 2026-10-29

### Added
- Tile navigation: `Shift-Tab` (or `Ctrl-w p`) focuses the previous tile, `Tab` the next, and `Alt-1` … `Alt-9` jumps straight to tile `[n]`, also inside tabs and stacks; the status line lists the keys

## [1.13.0] - 2026-10-29

### Added
- Date and time picker: in a chart, `[` / `]` or a click on the start or end date opens a picker for year, month, day, hour and minute; change fields with the arrows, digits or the clickable `▲` / `▼`
- List time range: in a list tile, `[` / `]` or a click on `from …` / `to …` in the title lists only bars in that range; `\` clears it

### Changed
- Typing a chart start or end moved to `{` / `}`

## [1.12.3] - 2026-10-29

### Fixed
- The TUI symbol popup shows the file name on its own line and its folder below (shortened with `…`), so long paths no longer hide it; folder imports (`A`) count `file 3 of 12` in the title

## [1.12.2] - 2026-10-28

### Fixed
- `packaging/arch/build-local.sh` now installs the package it builds (`sudo pacman -U --needed`), with or without namcap; `--no-install` only builds
- Arch packages pass namcap cleanly: stripped `mnnn` binary, `libgcc` dependency, `$CARCH` sources

## [1.12.1] - 2026-10-28

### Added
- Arch package for ARM: releases now include `muninn-bin-<ver>-1-aarch64.pkg.tar.zst` next to the x86_64 one (in `SHA256SUMS`); install with `sudo pacman -U <file>`

### Changed
- Release notes list each feature with how to use it; `scripts/sync-release-notes.sh --latest` rewrites published releases' notes from the changelog

### Fixed
- The newest version is now the release marked Latest on GitHub, even when several tags are pushed together

## [1.12.0] - 2026-10-28

### Added
- Loading indicator: while a series loads, its tile shows a progress bar (`42%  12,345 / 29,000 bars`) or a spinner until the total is known
- Series load in the background in chunks, so menus, help and other tiles keep responding; a failed load shows its error in the tile

## [1.11.0] - 2026-10-28

### Added
- Clickable help: click a link to follow it, or select one with `Tab` / `Shift-Tab` and press `Enter`; `Backspace` goes back
- Help key bar: the shortcuts are listed along the bottom of the help popup and every one is clickable
- Search from anywhere in help: press `/` (or click the search box) on any topic; click a result or history entry to open it
- `man mnnn-tui` and `man mnnn-help` gain a NOTES section on importing, help keys and loading

## [1.10.0] - 2026-10-28

### Added
- Auto-load after import: when a TUI import (`i`) finishes and no tile shows data, the focused tile loads the imported series

## [1.9.0] - 2026-10-28

### Added
- Symbol popup: when the TUI import (`i`) can't guess a symbol from a file name, a popup asks for it; `OK for all` reuses it for the remaining files, or skip the file

## [1.8.0] - 2026-10-28

### Added
- Everything actionable in the TUI is clickable: import picker files, folders and inputs, popup rows, form fields and buttons, themes, list rows
- Key buttons such as `[Close]` and `[OK]` act like pressing that key

## [1.7.0] - 2026-10-28

### Added
- Import a whole folder: `mnnn ingest path <DIR>` imports every CSV and JSON file under it, with per-file and overall progress; in the TUI import (`i`), `A` imports the current folder, or select folders with `Space`
- `mnnn ingest csv` / `json` given a directory now search it recursively; `--no-recursive` limits them to the top level

## [1.6.1] - 2026-10-28

### Fixed
- Arch install: `cd packaging/arch && makepkg -si` now builds from your git checkout instead of downloading GitHub sources that aren't public

## [1.6.0] - 2026-10-28

### Added
- Release builds: pushing a `vX.Y.Z` tag publishes Linux, macOS and Windows binaries (x86_64 and arm64), `.deb`, `.rpm`, an Arch package, Homebrew and winget manifests and `SHA256SUMS` as a GitHub Release
- CI checks every push and pull request (build, clippy, fmt, tests)

## [1.5.0] - 2026-10-28

### Added
- winget manifests (packaging/winget) with portable x64 and arm64 mnnn.exe, cross-built by scripts/cross-windows.sh

## [1.4.0] - 2026-10-28

### Added
- Homebrew formula (packaging/homebrew) installing prebuilt macOS/Linux arm64 and x86_64 binaries
- Arch muninn-bin PKGBUILD and scripts/dist.sh release tarballs; installing no longer needs Rust

## [1.3.0] - 2026-10-28

### Added
- Fedora/RHEL .rpm via cargo generate-rpm (packaging/fedora)

## [1.2.0] - 2026-10-28

### Added
- Debian/Ubuntu .deb via cargo deb (packaging/debian)

## [1.1.0] - 2026-10-28

### Added
- Arch Linux PKGBUILD (packaging/arch) and docs/install.md

## [1.0.0] - 2026-10-28

### Added
- 1.0: stable CLI, preferences, storage layout and schema; 1.0 spec, announcement and changelog archived in docs/historical/1.0/

## [0.8.0] - 2026-10-28

### Added
- Import runs record cancels (time, by, file, phase) and an artifact ledger; cancelled work and empty leftovers are cleaned up (mnnn ingest runs)
- CLI Ctrl-C cancels an ingest cleanly
- Path input Tab completion cycles through candidates like zsh/Neovim

## [0.7.0] - 2026-10-28

### Added
- Import can be cancelled ([Cancel], Esc or c, with confirm); finished files stay, the current file is rolled back
- Every popup has a clickable [X] close button
- Import Places column with Home, Projects, raw/data, bookmarks (b) and recent folders, clickable

## [0.6.2] - 2026-10-28

### Added
- Import progress is byte-based per file and overall with ETA, moving from the first read
- Import preview parses the first 10 lines as bars and marks invalid lines

## [0.6.1] - 2026-10-27

### Added
- Tiles load series in the background and sort, zoom and filter in memory (16 s to under 35 ms on 1M bars)
- Series listing uses a maintained series_stats table (schema migration 2)

## [0.6.0] - 2026-10-27

### Added
- File browser with Tab path completion, hidden toggle, filter, places (home, raw/data, cwd, recents)
- Multi-select and whole-folder import with guessed symbol/duration and preview
- Background import with live progress bar, Esc cancel and per-file summary

## [0.5.0] - 2026-10-27

### Added
- Collapsible sidebar (Ctrl-b) with fuzzy series search (/)
- Sort by year or name with asc/desc toggle (o)
- Source, price (metric min/max), period and year filter chips; year filter scopes tiles

## [0.4.0] - 2026-10-27

### Added
- Chart tiles with start/end period selectors, zoom, pan, jump to date and a crosshair readout.
- Toggleable per-tile chart layers (candles, OHLC, line, area, envelope, volume, moving averages, markers, grid, axes).
- Linked tiles: list selection centres charts, chart movement scrolls lists.

## [0.3.0] - 2026-10-27

### Added
- Built-in i3-style tiling content area: split any tile, close, resize, swap, zoom, tabbed/stacked containers.
- Layout presets (2-up, 3-column, main + stack, 2×2), named saved layouts, layout persisted in preferences.
- Virtualized list tiles sortable by every bar column and derived values.

## [0.2.0] - 2026-10-27

### Added
- TUI header with the MUNINN banner, version and status; compact on short terminals.
- Menu bar (File, View, Data, Keys, Theme, Help) with submenus, mnemonics, shortcuts and mouse support.
- Menus, keys and help share named actions; Menus and Keybindings help topics.

## [0.1.0] - 2026-10-27

### Added
- `mnnn` CLI with `~/.muninn` home, preferences and global flags.
- SQLite store with migrations, sources and symbols.
- CSV ingest with source/symbol/duration derivation, validation and idempotent upserts.
- Export to CSV, Parquet and JSON.
- Master key, 24 recovery words, 3-of-5 shards, service keys and SQLCipher encryption.
- Backup and restore, optionally age-encrypted.
- Terminal UI with navigator, ingest, export, keys and theme screens.
- Seven built-in themes with dark/light variants and system mode detection.
- Searchable help built from `docs/`, `mnnn help` and man pages.
- JSON ingest and service ingest from HTTP, Redis, SQLite and Postgres.

[Unreleased]: https://github.com/WeirdBrains/muninn/compare/v2.29.0...HEAD
[2.29.0]: https://github.com/WeirdBrains/muninn/compare/v2.28.0...v2.29.0
[2.28.0]: https://github.com/WeirdBrains/muninn/compare/v2.27.0...v2.28.0
[2.27.0]: https://github.com/WeirdBrains/muninn/compare/v2.26.0...v2.27.0
[2.26.0]: https://github.com/WeirdBrains/muninn/compare/v2.25.0...v2.26.0
[2.25.0]: https://github.com/WeirdBrains/muninn/compare/v2.24.0...v2.25.0
[2.24.0]: https://github.com/WeirdBrains/muninn/compare/v2.23.0...v2.24.0
[2.23.0]: https://github.com/WeirdBrains/muninn/compare/v2.22.3...v2.23.0
[2.22.3]: https://github.com/WeirdBrains/muninn/compare/v2.22.0...v2.22.3
[2.22.0]: https://github.com/WeirdBrains/muninn/compare/v2.21.0...v2.22.0
[2.21.0]: https://github.com/WeirdBrains/muninn/compare/v2.20.1...v2.21.0
[2.20.1]: https://github.com/WeirdBrains/muninn/compare/v2.20.0...v2.20.1
[2.20.0]: https://github.com/WeirdBrains/muninn/compare/v2.19.0...v2.20.0
[2.19.0]: https://github.com/WeirdBrains/muninn/compare/v2.18.0...v2.19.0
[2.18.0]: https://github.com/WeirdBrains/muninn/compare/v2.17.0...v2.18.0
[2.17.0]: https://github.com/WeirdBrains/muninn/compare/v2.16.1...v2.17.0
[2.16.1]: https://github.com/WeirdBrains/muninn/compare/v2.16.0...v2.16.1
[2.16.0]: https://github.com/WeirdBrains/muninn/compare/v2.15.0...v2.16.0
[2.15.0]: https://github.com/WeirdBrains/muninn/compare/v2.14.0...v2.15.0
[2.14.0]: https://github.com/WeirdBrains/muninn/compare/v2.13.0...v2.14.0
[2.13.0]: https://github.com/WeirdBrains/muninn/compare/v2.12.1...v2.13.0
[2.12.1]: https://github.com/WeirdBrains/muninn/compare/v2.12.0...v2.12.1
[2.12.0]: https://github.com/WeirdBrains/muninn/compare/v2.11.2...v2.12.0
[2.11.2]: https://github.com/WeirdBrains/muninn/compare/v2.11.1...v2.11.2
[2.11.1]: https://github.com/WeirdBrains/muninn/compare/v2.11.0...v2.11.1
[2.11.0]: https://github.com/WeirdBrains/muninn/compare/v2.10.0...v2.11.0
[2.10.0]: https://github.com/WeirdBrains/muninn/compare/v2.9.2...v2.10.0
[2.9.2]: https://github.com/WeirdBrains/muninn/compare/v2.9.1...v2.9.2
[2.9.1]: https://github.com/WeirdBrains/muninn/compare/v2.9.0...v2.9.1
[2.9.0]: https://github.com/WeirdBrains/muninn/compare/v2.8.0...v2.9.0
[2.8.0]: https://github.com/WeirdBrains/muninn/compare/v2.7.0...v2.8.0
[2.7.0]: https://github.com/WeirdBrains/muninn/compare/v2.6.0...v2.7.0
[2.6.0]: https://github.com/WeirdBrains/muninn/compare/v2.5.1...v2.6.0
[2.5.1]: https://github.com/WeirdBrains/muninn/compare/v2.5.0...v2.5.1
[2.5.0]: https://github.com/WeirdBrains/muninn/compare/v2.4.0...v2.5.0
[2.4.0]: https://github.com/WeirdBrains/muninn/compare/v2.3.0...v2.4.0
[2.3.0]: https://github.com/WeirdBrains/muninn/compare/v2.2.0...v2.3.0
[2.2.0]: https://github.com/WeirdBrains/muninn/compare/v2.1.0...v2.2.0
[2.1.0]: https://github.com/WeirdBrains/muninn/compare/v2.0.0...v2.1.0
[2.0.0]: https://github.com/WeirdBrains/muninn/compare/v1.16.0...v2.0.0
[1.16.0]: https://github.com/WeirdBrains/muninn/compare/v1.15.0...v1.16.0
[1.15.0]: https://github.com/WeirdBrains/muninn/compare/v1.14.0...v1.15.0
[1.14.0]: https://github.com/WeirdBrains/muninn/compare/v1.13.0...v1.14.0
[1.13.0]: https://github.com/WeirdBrains/muninn/compare/v1.12.3...v1.13.0
[1.12.3]: https://github.com/WeirdBrains/muninn/compare/v1.12.2...v1.12.3
[1.12.2]: https://github.com/WeirdBrains/muninn/compare/v1.12.1...v1.12.2
[1.12.1]: https://github.com/WeirdBrains/muninn/compare/v1.12.0...v1.12.1
[1.12.0]: https://github.com/WeirdBrains/muninn/compare/v1.11.0...v1.12.0
[1.11.0]: https://github.com/WeirdBrains/muninn/compare/v1.10.0...v1.11.0
[1.10.0]: https://github.com/WeirdBrains/muninn/compare/v1.9.0...v1.10.0
[1.9.0]: https://github.com/WeirdBrains/muninn/compare/v1.8.0...v1.9.0
[1.8.0]: https://github.com/WeirdBrains/muninn/compare/v1.7.0...v1.8.0
[1.7.0]: https://github.com/WeirdBrains/muninn/compare/v1.6.1...v1.7.0
[1.6.1]: https://github.com/WeirdBrains/muninn/compare/v1.6.0...v1.6.1
[1.6.0]: https://github.com/WeirdBrains/muninn/compare/v1.5.0...v1.6.0
[1.5.0]: https://github.com/WeirdBrains/muninn/compare/v1.4.0...v1.5.0
[1.4.0]: https://github.com/WeirdBrains/muninn/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/WeirdBrains/muninn/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/WeirdBrains/muninn/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/WeirdBrains/muninn/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/WeirdBrains/muninn/compare/v0.8.0...v1.0.0
[0.8.0]: https://github.com/WeirdBrains/muninn/compare/v0.7.0...v0.8.0
[0.7.0]: https://github.com/WeirdBrains/muninn/compare/v0.6.2...v0.7.0
[0.6.2]: https://github.com/WeirdBrains/muninn/compare/v0.6.1...v0.6.2
[0.6.1]: https://github.com/WeirdBrains/muninn/compare/v0.6.0...v0.6.1
[0.6.0]: https://github.com/WeirdBrains/muninn/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/WeirdBrains/muninn/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/WeirdBrains/muninn/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/WeirdBrains/muninn/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/WeirdBrains/muninn/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/WeirdBrains/muninn/releases/tag/v0.1.0
