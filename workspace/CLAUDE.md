# CLAUDE.md — GameSync workspace

GameSync puts every installed Xbox and Game Pass PC game into your Steam
library. One click, with cover art, background art, a logo and a working icon.

Read ~/.claude/CLAUDE.md first. Those rules apply here.

## The CLAUDE.md files are the source of truth

This one, and the one in each repo. Nothing else is authority. A loose document
at the workspace root is a personal note, and a rule that matters belongs here.

## What is here

| Repo | Owns |
|---|---|
| gamesync | the app. One deliverable, `GameSync.exe` |
| gamesync-workspace | the workspace files |

The workspace root is not a git repo. That is the convention everywhere here,
not a fault: the files that live there are copied up from
`gamesync-workspace/workspace/`.

## Building

```sh
cd gamesync && forge test-all
```

Not `cargo test`. Four stages run there and two of them do not exist under
cargo. A change is not done until `forge test-all` passes.

forge ships no native Rust engines beyond `rust-license-header`, so every other
stage wraps cargo through `generic-builder` and `generic-test-runner`. The
order in `build:` is deliberate: license headers, then formatting, then
everything else, so lint never fails on hygiene an earlier stage could have
fixed.

## One deliverable, and why the exe is never overwritten

`GameSync.exe` is a windowed eframe app. There is no CLI binary shipped, and
`windows_subsystem = "windows"` is what stops a console flashing on launch.
eframe and egui are pulled in only for the Windows target.

Smart App Control allows a binary **by hash**, and Rust builds are not
reproducible, so a build it has already approved can never be recovered once
overwritten. `GameSync.exe` is the convenience name to double click.
`GameSync-<hash>.exe` is a permanent copy per build and is never overwritten.
This is poe-wayfinder's `deploy.sh` pattern and it exists because the
alternative costs a working binary.

## Hexagonal, like everywhere else

```
src/bin → driver → controller → adapter
                  ↘  types  ↙
```

- `adapter/` talks to the outside: Steam, the Xbox game list, artwork, state
- `controller/` holds the decisions. `import_controller.rs` is the one
- `driver/` handles input. A GUI driver and a CLI driver
- `types/` is plain data. No I/O, no clock

An adapter never imports another adapter, a controller never imports a driver.

## Windows is cross compiled from WSL

`lint-windows` runs clippy against the Windows target, because a warning that
only appears there is one nobody sees until the build that matters. The host
build and the Windows build are separate stages on purpose.

## Followups

`FOLLOWUP.md` at the workspace root holds the state of the work. Read it at the
start of a session and update it when work changes state, not at the end.
