# gamesync-workspace

Owns the files that sit at the root of the `GameSync` workspace.

The workspace root is not a git repo. Without this repo, `FOLLOWUP.md` would
belong to nobody and drift silently.

## Files it owns

| File | Job |
|---|---|
| `workspace/FOLLOWUP.md` | mission, current state, decisions |

`gamesync` is a single Rust repo, not a multi-language forge workspace
(decided 2026-08-17), so there is no `go.work`, `Cargo.toml [workspace]`,
`pnpm-workspace.yaml`, `workspace.yaml`, or workspace-level `CLAUDE.md` yet.
If a second repo joins this workspace, add whichever of those files the new
repo's language needs, list it in `hack/sync.sh` and `hack/validate.sh`, and
follow the pattern in `poe-wayfinder-workspace` or `opends-workspace`.

## Sync it to the root

```sh
forge build sync
```

That copies `workspace/*` to `..`. Run it after editing `workspace/FOLLOWUP.md`.

## sync.sh copies one direction only

`hack/sync.sh` copies `workspace/` **to** the workspace root. It never reads the
root back. Edit the root file in place and the change is untracked, and the
next sync silently destroys it.

Edit `workspace/FOLLOWUP.md` and sync down, or copy the root file back up
before committing:

```sh
cp ../FOLLOWUP.md workspace/
```
