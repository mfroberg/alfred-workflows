# alfred-workflows

My custom Alfred 5 workflows, kept as editable source and built into `.alfredworkflow` files.

## Layout

```
src/<workflow-name>/   one folder per workflow: info.plist + its scripts/assets
dist/                  built .alfredworkflow files (git-ignored)
build.sh               zips every src/<name>/ into dist/<name>.alfredworkflow
```

## Workflows

| Workflow | Keywords | What it does |
|---|---|---|
| `wezterm-workspaces` | `nf` `nv` `nw` `dw` | Open nvim in a WezTerm workspace; delete a workspace |

## Usage

- Add a workflow: create `src/<name>/` with an `info.plist` (or export one from Alfred and unzip it there).
- Build: `./build.sh`
- Release: push a tag (`git tag v1.0.0 && git push origin v1.0.0`). GitHub Actions builds every workflow and attaches the `.alfredworkflow` files to a new release.
- Install: double-click a file in `dist/` and click Import in Alfred.

Do not commit secrets (API tokens in a workflow's `prefs.plist`).
