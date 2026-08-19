# FOLLOWUP

Mission: let the user import every installed Xbox/GamePass game into Steam as a non-Steam game, icon and Customization artwork included, in a couple keystrokes per game.

## Now

(nothing queued)

## Next

(nothing queued)

## Waiting on a human

(nothing waiting)

## Future ideas, not scoped

- Vend GameSync via Steam itself, so people can download/install/launch the helper through Steam. Parked 2026-08-18 (cost). Research done, findings below.
  - Technically possible: Steam has a "Utilities" store category for non-game software. Confirmed via a real current example, DSX (store.steampowered.com/app/1812620), a PlayStation-controller utility sold on Steam under Utilities.
  - Cost: $100 Steam Direct fee, once per AppID, charged whether the app is free or paid. Recoupable from the first $1,000 in revenue — a free app never crosses that, so the $100 is a sunk cost, not a deposit.
  - None of the established "import my library into Steam as shortcuts" tools (Steam ROM Manager, SteamSync, Boilr, Ludex) are themselves on Steam — all distribute via GitHub or itch.io despite years of popularity. Reason unconfirmed; a plausible but unverified hypothesis is that these tools (GameSync included) work by reading/writing Steam's own undocumented internal client files (`shortcuts.vdf`, `config/grid/`), not a public Steamworks API, which may be a different review risk profile than a tool like DSX that never touches Steam's own internals. No Valve policy statement found either way.
  - "Buy the maintainer a coffee" DLC idea: works as described. DLC registers as a new DepotID under the existing AppID, not a new AppID, so the $100 fee is charged once for the base app and adding a paid DLC afterward costs nothing extra. This is an established pattern on Steam — e.g. "Developer Donations DLC" (store.steampowered.com/app/1776450), a DLC with no real content sold purely so users can pay the developer directly. Steam bans begging/soliciting donations on a store page directly, so this works specifically because it's structured as a real purchase, not a donation ask. Tolerated, not an officially-named or endorsed feature.
- Installer/uninstaller for GameSync. Possibly a shared utility crate for installers across the user's tools (see opends), for a consistent UX across all of them.
- Build and vend via GitHub CI or another pipeline.
- Controller support: XInput, SteamInput, Xbox One controllers, PS5 DualSense.
- A shared crate for controller input (hexagonal adapters/drivers) reusable across the user's projects, with code generators to streamline PS5/other controller support. Check OpenDS and PoE-Wayfinder workspaces for existing input-handling patterns first. Also: this could be a common crate for an hexagonal adapter/controller/driver, easily injected/used by any of the user's tools for adding gamepad support.

## Deferred

- Backup rotation for old `shortcuts.vdf.bak.*` files: none in v1, they just accumulate. Small file, not worth the complexity.
- Multiple Steam accounts on one machine: driver asks which `userdata/<id>` to use if more than one is found, no smarter default.

## Decided

- 2026-08-17: Repo is `gamesync` under workspace `~/workspaces/GameSync/`, single Rust repo, forge-built, not a multi-language forge workspace.
- 2026-08-19: `gamesync` and `gamesync-workspace` are both git-initialized, committed, and pushed as public GitHub repos (`alexandremahdhaoui/gamesync`, `alexandremahdhaoui/gamesync-workspace`). `gamesync-workspace` follows the same pattern as `poe-wayfinder-workspace`/`opends-workspace`: it owns the workspace-root files that would otherwise belong to nobody, tracked under `workspace/` and synced up one-way via `forge build sync`. Scoped down from those two: GameSync is single-repo, so only `FOLLOWUP.md` is owned today (no `go.work`/`Cargo.toml [workspace]`/`pnpm-workspace.yaml`/workspace-level `CLAUDE.md` exist yet). `hack/sync.sh` and `hack/validate.sh` list only `FOLLOWUP.md`; extend both, plus add whichever workspace file the new repo's language needs, if a second repo ever joins this workspace. Public visibility matches `poe-wayfinder-*` (a real tool), not `golden-*` (private reference repos) — user's explicit choice. No workspace-level `CLAUDE.md` exists yet either, unlike every other workspace here; not addressed this round, still an open gap.
- 2026-08-17: `appid` in `shortcuts.vdf` is generated randomly with collision checking, not computed from exe+name. The classic community formula does not match real Steam output.
- 2026-08-17: Grid artwork (Cover/Wide Cover/Background/Logo) candidates come only from files already inside the game's own `Content\` folder. No network lookups, no SteamGridDB API.
- 2026-08-17: Artwork candidates are never filtered by matching a filename to a Steam category name. Every candidate is scored against every slot by measured pixel dimensions instead.
- 2026-08-18: `shortcuts.vdf`'s root object also ends with its own closing `0x08` byte, same as every nested object. Caught only by testing against a real file, not synthetic fixtures. Fixed and locked in with a regression test.
- 2026-08-18: gamesync ships as a real windowed GUI app (`egui`/`eframe`), not a terminal tool. Only one binary is built: `GameSync.exe`. `driver::cli_driver` code stays in the tree, unit tested, but is not built into an exe.
- 2026-08-18: no code-signing / Smart App Control workaround exists or is planned. Unsigned builds retry until SAC's allow-by-hash gate clears (roughly 1-in-3 per observation). A signing cert was evaluated and rejected on cost/availability from France.
- 2026-08-18: fixed a console-flash/freeze bug. `is_steam_running` was polling `tasklist.exe` every 2 seconds forever, and a `windows_subsystem = "windows"` process has no console of its own, so Windows opened a new console window per spawn. Fixed with `CREATE_NO_WINDOW` and by removing the polling timer entirely; Steam's running-state is now only checked on Import.
- 2026-08-18: app icon is embedded via `include_bytes!` from a pre-cropped raw RGBA asset checked into the repo. No image-decoding crate is a runtime dependency of the icon path itself.
- 2026-08-18: added file logging (`GameSync.log`, next to the exe). No logging crate, just a `Mutex<File>` behind `OnceLock`.
- 2026-08-18: fixed the real scan-freeze cause (84.7s, mostly inside one bulk game-data folder). `scan`/`import` now run on a background thread via `mpsc` channels; the artwork walk has a 4-second time budget per game; files are scored before subdirectories are recursed into so shallow real assets are never starved by deep junk.
- 2026-08-18: added image thumbnails, native file/folder Browse buttons, and inline help text. Needs two Windows-only runtime dependencies: `image` (thumbnail decoding) and `rfd` (native dialogs).
- 2026-08-18: adopted a deploy-safety pattern: every build also copies to `GameSync-<md5-prefix>.exe`, which is never overwritten, so a Smart-App-Control-approved build survives future rebuilds under its own name even as `GameSync.exe` itself keeps changing.
- 2026-08-18: grid artwork placement crops-to-aspect, resizes, and re-encodes as PNG per slot instead of copying source bytes as-is, so slots sharing one source image still render as distinct, correctly-proportioned results.
- 2026-08-18: `image` is an unconditional dependency (not Windows-only), since `artwork_adapter` and `steam_adapter` use it directly for decoding and cropping on the host too. The old hand-rolled `util::pngutil` PNG-header parser is deleted.
- 2026-08-18: fixed a layout bug where the Import button could end up unreachable below the window. `egui::ScrollArea` shrinks to its content by default; fixed by pinning Import in its own `TopBottomPanel::bottom` and giving the game list `.auto_shrink([false, false])`.
- 2026-08-18: added re-sync support for already-imported games. `import_controller::scan` takes an `include_already_imported` flag (off by default); re-importing a game reuses its existing `appid` (matched by `AppName`) and replaces its existing shortcut entry in place instead of duplicating it. Superseded by the rename-feature work queued above, which will shift this matching key to `xboxgames_path`.
- 2026-08-18: cut real clicks per the user's "make the UX seamless" push. Steam's userdata folder is located automatically on launch; Setup is a single "Scan for games" action; the separate "Check if Steam is running" button was removed since Import already checks this and reports a clear error.
- 2026-08-18: three `frontend-design` passes on the GUI. First: named color tokens, a 3-step breadcrumb, a signature duotone bar, artwork slots laid out side by side per game. Second: replaced flat egui widget chrome (checkboxes, buttons) with hand-painted rounded pill buttons and an animated toggle switch, corner radii up to 8-12px. Third, after user feedback that contrast was "too violent" and navigation had no way back: split the accent teal into a bright `TEAL` (borders/text) and a deeper `TEAL_FILL` (button/toggle fills), lightened the background token, made the step breadcrumb clickable, added a "Back to Setup" button and a `cached_rows` app-state field so navigating away from Review never discards a scan's results.
- 2026-08-18: fixed the CRITICAL grid-artwork-not-showing bug. The filename formula (`long_id = appid << 32 | 0x02000000`) computed Steam's internal 64-bit runtime GameID, not the grid-artwork filename convention — confirmed by reading SteamGridDB's own `SGDBoop` tool source, which uses a plain 32-bit `(appid as u32) | 0x80000000`. Fixed (`compute_long_id` → `compute_grid_id`) and confirmed working by the user in the real Steam client.
- 2026-08-18: confirmed on Windows, real Steam client: the game-rename feature and the redesigned UI (all three passes) both work as intended. Also caught and fixed a real migration bug from the rename feature: the existing `GameSync-state.json` on the user's machine still had the old `name` field, which broke deserialization once the struct was renamed to `display_name`. Decided not to add backward-compat deserialization (`serde(alias)`) for this — single dev machine, no real users on old state files yet, not worth the complexity. Fixed by hand-editing the one real state file instead.
- 2026-08-18: added the game-rename feature. Each game card in Review now has an editable name field; the value written to `shortcuts.vdf` is whatever the user leaves there, defaulting to the name derived from the Xbox game folder. This required shifting the "already imported" / re-sync matching key from `AppName` (which breaks the moment a user renames something) to `xboxgames_path` (stable, never shown or edited): `ImportState` now keys and looks up by path, and separately tracks a `display_name` per path so a rename doesn't get treated as a brand-new, never-synced game on the next scan. `GameSelection`/`BuiltGame` carry both the new `display_name` (what gets written) and `previous_app_name` (what to look up in `shortcuts.vdf` to find the existing entry and reuse its `appid` and grid files) as two separate fields, since after a rename they're no longer the same string. `mark_imported` upserts by path instead of only pushing when unseen, so a rename updates the tracked name in place. New test: `build_entries_reuses_appid_by_previous_name_when_renaming`.
