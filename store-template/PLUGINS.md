# Obsidian Plugins — Install List

This vault ships with a core-plugin config in `.obsidian/core-plugins.json` (no install needed). Community plugins below must be installed once via **Settings → Community plugins → Browse** in Obsidian.

## Required

| Plugin | Why | Blocks if missing |
|---|---|---|
| **Dataview** | All six files under `dashboards/` use Dataview DQL. | Dashboards render as raw code blocks. |
| **Shell Commands** | Fires `scripts/archivist/archivist-on-save` on every `.md` save — invariants, link-pass, gap-scan, integrity-report, index rebuild. Config is pre-written at `.obsidian/plugins/obsidian-shellcommands/data.json`. | Per-save chain does not run; gaps accumulate silently. |

## Recommended

| Plugin | Why |
|---|---|
| **Templater** | Upgrades the shipped templates in `.obsidian/templates/` to support dynamic date/ID stamping. The core Templates plugin (built-in) works without Templater but only resolves `{{date}}` / `{{title}}`. |
| **Obsidian Git** | Commits and pushes the vault from inside Obsidian. Otherwise use command-line `git` on `store/`. |
| **Excalidraw** | Hand-drawn diagrams inline in technical notes. Useful for sketching model environments or argument trees. |

## Optional

| Plugin | Why |
|---|---|
| **Advanced Tables** | Easier editing of markdown tables (common in notes, catalog). |
| **Tag Wrangler** | Rename tags safely across the whole vault. |
| **Readwise Official** | If you read in Readwise and want excerpts to land in the vault. |

## Not shipped

- **Theming plugins** and **sync plugins** (Obsidian Sync, Publish) are personal preference and out of scope for this template.
- **Projects / Kanban plugins** — the task ledger at `pm/tasks.md` is the source of truth; parallel kanbans would fork state.

## First-run checklist

1. Open the `store/` folder as a vault (File → Open folder as vault).
2. Settings → Community plugins → enable community plugins.
3. Browse, install, and enable each plugin in the **Required** table above.
4. Optionally install anything from **Recommended**.
5. Reload the vault (Cmd/Ctrl-R).
6. Open `dashboards/orphans.md` — if Dataview is installed correctly, the table renders with either data or "No results".

## Activating the per-save chain (Shell Commands setup)

The Shell Commands plugin ships with a pre-written config but **requires one trust confirmation** before it will execute:

1. After enabling Shell Commands, open **Settings → Shell Commands**.
2. The "Archivist: per-save integrity chain" command should appear. If it doesn't, click **+** and paste:
   ```
   bash "{{vault_path}}/../scripts/archivist/archivist-on-save" "{{vault_path}}" "{{file_path}}"
   ```
3. Under **Events**, confirm that **File content modified** is ticked and restricted to `.md` files.
4. Obsidian will prompt you to trust the command the first time it fires — click **Trust**.
5. Save any `.md` file in the vault to verify: check `.archivist-logs/on-save.log` for a timestamped entry.

> **Note:** The config assumes the repo directory layout is preserved (`store/` is a sibling of `scripts/`). If you move the scripts directory, update the command path in Shell Commands settings.

> **Error output:** If the chain fails, Shell Commands displays a notification. Full output is always in `.archivist-logs/on-save.log`.
