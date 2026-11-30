# Handoff

Running notes for whoever picks up Muninn next. Dated entries, newest first.

## 2026-11-29: release with the Rust weirdnet-release (helpers 0.5.0)

- What changed: Releases now go through the Rust `weirdnet-release` from weirdnet-project-helpers 0.5.0. The crate source is vendored in `scripts/weirdnet-release/` with `weirdnet-vendor` and run with `scripts/weirdnet-release/run`. The Python `scripts/weirdnet_release.py` is gone, and `release.toml` pins `helpers = "0.5.0"`. Docs, comments and any CI now name the new command. tests/packaging.rs now checks that scripts/weirdnet-release/Cargo.toml names the weirdnet-release crate, where it used to check the Python script's __version__. scripts/publish-taur.sh still runs embedded python3 heredocs (not ported).
- Commits: this change (see `git log`).
- Checks: Before and after, run offline on the branch (no hooks, no crates.io): `validate` was identical (exit 0) and `--dry-run` was identical (exit 0) against the old Python script. `weirdnet-vendor --check` passes. `cargo metadata` shows the same workspace members, and Cargo.lock is untouched. `cargo test --locked --test packaging` passes (13 tests).
- Not tested: CI on GitHub (not pushed yet), a real release.
- Left: nothing for the release tool.
- Next: push when Michael approves.

## 2026-11-29: v2.29.0 draft: Arch signatures and BSD tarballs added; still a draft

- The draft now has `muninn-bin-2.29.0-1-{x86_64,aarch64}.pkg.tar.zst.sig` (detached gpg
  signatures made on the signing host, checked with `gpg --verify`) and the FreeBSD and OpenBSD
  tarballs, built from the tag by [bsd.yml](https://github.com/WeirdBrains/muninn/actions/runs/46264869310),
  which also rewrote `SHA256SUMS` with their sums.
- Not published: `weirdnet_release.py assets 2.29.0` still misses 15 files that need the local
  build machines: Flutter Linux (`muninn-app-2.29.0-{x86_64,aarch64}-unknown-linux-gnu.tar.gz`,
  `muninn-app_2.29.0-1_{amd64,arm64}.deb`, `muninn-app-2.29.0-1.{x86_64,aarch64}.rpm`,
  `muninn-app-bin-2.29.0-1-{x86_64,aarch64}.pkg.tar.zst`, whose `.sig` files are also needed),
  macOS (`muninn-2.29.0-macos.dmg`, `muninn-app-2.29.0-aarch64-apple-darwin.dmg`), Flutter
  Windows (`muninn-app-2.29.0-x86_64-pc-windows-msvc.zip`, `muninn-app-2.29.0-x86_64-windows-setup.exe`,
  `muninn-app-2.29.0-x86_64.msix`) and Android (`muninn-app-2.29.0-arm64-v8a-release.apk`,
  `muninn-app-2.29.0-release.aab`). Add them with `SHA256SUMS` updated, run `assets 2.29.0`,
  then publish; then Homebrew, winget, TAUR and `packaging/nix/release.json` (docs/release.md).

## 2026-11-29: FreeBSD and OpenBSD builds, Nix flake

- Branch `bsd-builds`, merged into main with `--no-ff`.
- `.github/workflows/bsd.yml` builds the TUI/CLI in BSD VMs (cross-platform-actions; the BSDs
  can't be cross-built because aws-lc-sys needs a BSD sysroot) and packs
  `muninn-<ver>-x86_64-unknown-{freebsd,openbsd}.tar.gz` with `scripts/dist.sh`. FreeBSD 14.2
  uses rustup's stable; OpenBSD 8.0 uses its packaged rust (1.98, below `rust-version`, so
  `--ignore-rust-version`) and builds as root with `ulimit -d unlimited` (the default login
  class's data size cap makes rustc run out of memory on polars-core). `gmake` builds the
  vendored OpenSSL. Each takes about 20-40 minutes.
- `release.yml` calls it for every tag; `release.toml` lists `freebsd` and `openbsd` (x86_64
  `tar.gz`, `github`). Left for later: FreeBSD `pkg`, the arm64 BSDs, GhostBSD and DragonFly BSD.
- For a draft cut before bsd.yml existed, `gh workflow run bsd.yml --ref main -f ref=vX.Y.Z
  -f release_tag=vX.Y.Z` builds the tag and uploads the tarballs and an updated `SHA256SUMS`.
- Nix (AGENTS.md, 2026-11-29): `flake.nix` with `packaging/nix/package.nix` (the prebuilt
  release tarball for x86_64/aarch64 Linux and aarch64 macOS, `mnnn` plus man pages) and
  `packaging/nix/release.json`, pinned to v2.28.0 (the latest published release). Update
  release.json with each release once its tarballs are published; the Nix workflow builds it.
  `release.toml` lists `nix` for Linux only: helpers 0.4.2 has no macOS `nix` format yet.

## 2026-11-29: v2.29.0 tagged; signing and the local builds are left

- `scripts/weirdnet_release.py cut --minor` made [`40c7ace6`](https://github.com/WeirdBrains/muninn/commit/40c7ace6) `release: v2.29.0` and pushed tag `v2.29.0` with it (its checks passed: man, packaging, fmt, clippy, tests). muninn-plugin 1.3.0 is unchanged, so no crate was published.
- The [Release workflow](https://github.com/WeirdBrains/muninn/actions/workflows/release.yml) builds the draft release's TUI Linux and Windows files, the Arch `muninn-bin` package and the Windows setup. The release stays a draft.
- Left, in order (docs/release.md):
  1. Sign the Arch packages on the signing host with its gpg key (the key never leaves that host) and attach the `.sig` files.
  2. Build the local assets: Flutter desktop (Linux, Windows zip/setup/msix), the macOS dmg files and the aarch64 tarball on Apple Silicon, and Android (APK, AAB).
  3. `python3 scripts/weirdnet_release.py assets 2.29.0` until every file is there, then publish the draft (`gh release edit v2.29.0 --draft=false`).
  4. `scripts/fill-sums.py 2.29.0 <dist>`, then Homebrew, winget and `python3 scripts/weirdnet_release.py taur 2.29.0 --dry-run`, then without `--dry-run`.

## 2026-11-28: current Weirdnet crates, macOS Apple Silicon only

- Branch `pins-apple-silicon`, merged into main with `--no-ff`.
- Weirdnet crates at their current releases: weirdnet-themes 0.2.0, weirdnet-tls 0.3.0,
  weirdnet-net 0.8.3, weirdnet-storage 0.1.2, weirdnet-keys 0.1.2, weirdnet-rules 0.1.1,
  weirdnet-access 0.1.2, weirdnet-code-spaces 0.1.2, weirdnet-render 0.1.1 and
  weirdnet-pipelines 0.1.1. weirdnet-themes 0.2 only probes the terminal and the OS for the
  `system` theme mode when asked, so `theme::resolve_variant` asks for both
  (`Probe::ALL`, with the `terminal-background` feature): no behaviour change.
- weirdnet-themes 0.2 adds the Bragi palette, so About credits it (Weird Brains).
- macOS is Apple Silicon only ([AGENTS.md](https://github.com/WeirdBrains/weirdnet-agents/blob/main/AGENTS.md),
  2026-11-27): the release workflow has no `x86_64-apple-darwin` job, `Muninn.app`
  (`scripts/macos-app.sh`) is arm64, the Flutter app builds with `ARCHS = arm64` and its dmg
  is `muninn-app-<ver>-aarch64-apple-darwin.dmg`, the Homebrew formula and casks depend on
  arm64, and `release.toml` lists `aarch64` only. Vendored weirdnet-project-helpers 0.4.2
  (`validate` passes).
- Checks: `cargo fmt --check`, `cargo clippy --locked --all-targets -- -D warnings`,
  `cargo build --locked`, `cargo test --locked`, `scripts/test-fill-sums.sh`,
  `python3 scripts/weirdnet_release.py validate`, and CI on the branch. Not tested: the
  macOS builds themselves (no Mac here); `scripts/flutter-dist.sh` now refuses a macOS
  build that still holds x86_64.

## 2026-11-22: public content clean-up

- Branch `public-content-cleanup`, merged into main with `--no-ff`. Released with the next
  version under the just-release rule (see the 2026-11-28 entry).
- Applies the public content rules (Weird Brains LLC, m3talsmith, no host names, home
  paths or addresses, weirdbrains.com links) across code comments, tests, docs, the
  site, the plans and both historical folders.
- Behaviour change: the TUI import `raw/data` place now defaults to `~/data/raw` when
  `MUNINN_RAW_DATA` is unset. Set `MUNINN_RAW_DATA` to keep using another folder.
- `tests/fixtures/bars-2.14` was regenerated with `scripts/make-bars-2.14-fixture.sh` and
  the released mnnn 2.14.0 binary, run from `/home/user/muninn`, so the encrypted
  fixture database records only generic paths. Ids, keys and timestamps changed with it.
- Not changed: commit authorship in the existing history.
