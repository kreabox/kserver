# TUI Guide

The **Interactive TUI** is launched by running `./kserver` with no arguments. It is built with pure bash + ANSI escapes (no `ncurses` dependency) and auto-fits to terminal widths between `80` and `120` columns.

## Main screen

```
╭──────────────────────────────────────────────────────────────────────────────╮
│ KREABOX SERVER MANAGER                                                       │
│ ────────────────────                                                         │
│ A lightweight, dynamic local development environment orchestrator using …    │
│                                                                              │
│ Status Engine   : RUNNING                                                    │
│ Total Project   : 3 aktif / 5 total                                         │
│ Project Siap    : 3 aktif dengan engine aktif                                │
│ IDE Tersedia    : 3                                                         │
│ Browser Launcher: 1                                                         │
│ Per Engine      : node:1 | php:2                                            │
│ Engine Aktif:                                                                │
│   ● JavaScript / Node.js      Engine: Node                                  │
│   ● PHP                       Engine: PHP                                   │
│   ● Python                    Engine: Python                                │
├──────────────────────────────────────────────────────────────────────────────┤
│ Menu Utama:                                                                  │
│   Environment                                                                │
│ [1] Jalankan Environment      [2] Hentikan Environment      [3] Terapkan …    │
│   Project                                                                     │
│ [4] Daftar Project            [5] Detail Project            [6] Tambah …     │
│ [7] Toggle Aktif/Nonaktif     [8] Hapus Project                              │
│   Aksi Project                                                               │
│ [c] CLI Project               [o] Buka Project di IDE       [b] Buka …      │
│ [l] Live Logs Project                                                       │
│   System Tools                                                               │
│ [s] Sync /etc/hosts           [e] Manajemen Engine          [q] Keluar       │
╰──────────────────────────────────────────────────────────────────────────────╯
```

> The header is wrapped in a box, with a 5-line brand logo on the left and the description on the right.

## Menu map

| Key | Menu | Subcommand | Notes |
| :--- | :--- | :--- | :--- |
| **1** | Environment | `env_start` | Regenerates compose + starts all active projects |
| **2** | Environment | `env_stop` | `docker compose down` |
| **3** | Environment | `env_reload` | Regenerate compose + reapply; prompts to sync hosts |
| **4** | Project | `project_list_browser` | Lists projects; loop with sub-actions |
| **5** | Project | `project_detail` | Prompts for domain if missing |
| **6** | Project | `project_add` | Interactive wizard: domain → engine → framework → folder → port |
| **7** | Project | `project_toggle` | Prompts for domain |
| **8** | Project | `project_delete` | Prompts for domain, optional `y/N` to remove source folder |
| **c** | Project actions | `project_cli` | Shell or one-off command inside the container |
| **o** | Project actions | `project_open_ide` | Picks from installed IDEs |
| **b** | Project actions | `project_open_browser` | Opens the project's URL |
| **l** | Project actions | `project_logs` | Tails live logs |
| **s** | System tools | `sync_hosts` | Rewrites `/etc/hosts` |
| **e** | System tools | `engine_manage` | Per-engine toggle loop |
| **q** | System tools | — | Quits |

The "Daftar Project" view (key **4**) is itself a small loop:

```
Aksi: [d] Detail  [c] CLI  [o] IDE  [b] Browser  [Enter/q] Kembali
```

Press the listed key, then enter a domain (or `q` to cancel).

The "Manajemen Engine" view (key **e**) is similar — keys `1..5` toggle each engine, `q` returns.

## Colour legend

| Symbol | Meaning |
| :--- | :--- |
| `●` green | Active / running |
| `○` red | Inactive / stopped |
| `[✔]` green | Success message |
| `[✖]` red | Error message |
| `[i]` cyan | Info message |
| `[!]` yellow | Warning message |

## Status panel fields

| Field | Source |
| :--- | :--- |
| `Status Engine` | `docker compose ps -q reverse-proxy` (RUNNING if non-empty) |
| `Total Project` | `active / total` from `services/config.json` |
| `Project Siap` | Active projects whose engine is also active |
| `IDE Tersedia` | `installed_ide_count` — IDEs detected via CLI or `open -Ra` |
| `Browser Launcher` | Count of `open` / `xdg-open` / `gio` available |
| `Per Engine` | Distribution: `engine:count | …` |
| `Engine Aktif` | Bulleted list of engines with `true` state |

## Tips

- The TUI redraws on every keypress with `clear`. Run inside a terminal that supports ANSI (iTerm2, Alacritty, GNOME Terminal, Windows Terminal, etc.).
- For long-running operations (engine start/stop, build), watch the spinner-free but logged output: `msg_info` / `msg_success` / `msg_error` lines.
- To pause output, redirect to a file: `./kserver 2>&1 | tee kserver.log`.
- If your terminal width is below 80, the layout is clamped to 80 columns; if above 120, clamped to 120.
