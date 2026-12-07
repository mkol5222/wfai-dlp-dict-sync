# dlp-dict-sync

Single-binary CLI that keeps **Workforce AI Security (WFAI / GenAI Protect) DLP custom dictionary data types** in sync with local `.txt` / `.docx` files.

One file = one dictionary data type named `<prefix><file name without extension>`. It launches (or attaches to) a visible Chrome/Chromium/Edge window, speaks the Chrome DevTools Protocol (CDP) locally over `127.0.0.1`, and calls the Infinity Portal DLP API inside your logged-in browser session. No API token is ever read, stored, or logged by the CLI.

## Install

### macOS & Linux

```bash
curl -fsSL https://raw.githubusercontent.com/mkol5222/wfai-dlp-dict-sync/main/install.sh | bash
```

Installs to `~/.local/bin/dlp-dict-sync` (override with `INSTALL_DIR=/path/to/bin`). Verifies the download against `SHA256SUMS`.

### Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/mkol5222/wfai-dlp-dict-sync/main/install.ps1 | iex
```

Installs to `%LOCALAPPDATA%\dlp-dict-sync\dlp-dict-sync.exe` (override with `$env:INSTALL_DIR`), verifies against `SHA256SUMS`, and adds the folder to your user `PATH`.

### Manual download

Grab the binary for your platform from the [latest release](https://github.com/mkol5222/wfai-dlp-dict-sync/releases/latest):

| Platform | Architecture | Asset |
|---|---|---|
| macOS (11+) | Apple Silicon (`arm64`) | [`dlp-dict-sync-darwin-arm64`](https://github.com/mkol5222/wfai-dlp-dict-sync/releases/latest/download/dlp-dict-sync-darwin-arm64) |
| macOS (11+) | Intel (`amd64`) | [`dlp-dict-sync-darwin-amd64`](https://github.com/mkol5222/wfai-dlp-dict-sync/releases/latest/download/dlp-dict-sync-darwin-amd64) |
| Linux (static musl) | ARM64 (`arm64`) | [`dlp-dict-sync-linux-arm64`](https://github.com/mkol5222/wfai-dlp-dict-sync/releases/latest/download/dlp-dict-sync-linux-arm64) |
| Linux (static musl) | x86_64 (`amd64`) | [`dlp-dict-sync-linux-amd64`](https://github.com/mkol5222/wfai-dlp-dict-sync/releases/latest/download/dlp-dict-sync-linux-amd64) |
| Windows (10/11) | ARM64 (`arm64`) | [`dlp-dict-sync-windows-arm64.exe`](https://github.com/mkol5222/wfai-dlp-dict-sync/releases/latest/download/dlp-dict-sync-windows-arm64.exe) |
| Windows (10/11) | x64 (`amd64`) | [`dlp-dict-sync-windows-amd64.exe`](https://github.com/mkol5222/wfai-dlp-dict-sync/releases/latest/download/dlp-dict-sync-windows-amd64.exe) |
| Checksums | All | [`SHA256SUMS`](https://github.com/mkol5222/wfai-dlp-dict-sync/releases/latest/download/SHA256SUMS) |

## Requirements

- **Google Chrome**, **Chromium**, or **Microsoft Edge** installed (auto-detected at standard macOS, Linux, and Windows locations; override via `chrome_path=` in `config.ini` or the `CHROME` environment variable).
- No other runtime dependencies.

## Quick start

1. Create a working folder with a `config.ini` and a `cdt/` folder containing your `.txt` / `.docx` dictionary files:

   ```ini
   prefix=cdt-demo-
   cdt_dir=cdt
   extensions=txt,docx
   matching_level=1
   portal_url=https://portal.checkpoint.com/
   approved_tenant_id=
   browser_profile=.browser-profile
   log_dir=logs
   log_keep=30
   ```

2. Run a dry run first to log in to Infinity Portal, verify the active tenant, and review the plan:

   ```bash
   dlp-dict-sync --dry-run
   ```

3. Apply and publish:

   ```bash
   dlp-dict-sync
   ```

4. For scheduled / unattended runs (requires `approved_tenant_id` in `config.ini`):

   ```bash
   dlp-dict-sync --unattended
   ```

Run `dlp-dict-sync --help` for all options.

## Exit codes

| Code | Meaning |
|---|---|
| `0` | Success |
| `1` | Runtime / browser error |
| `2` | Usage or configuration error |
| `3` | Login timeout or tenant not approved |
| `4` | DLP session has foreign unpublished changes (use `--allow-pending` to override) |
| `5` | Partial failure or conflicts |
| `6` | Publish or verification failure |

## Security notes

- The CLI itself makes **no outbound network calls** — it only connects to Chrome DevTools on `127.0.0.1`. All portal requests are made by Chrome with normal TLS verification.
- The persistent Chrome profile directory (`browser_profile`, default `.browser-profile/`) holds your logged-in portal session; keep it private and out of version control.
- Managed dictionaries are never deleted automatically (`ORPHAN` entries are only reported).
