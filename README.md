# yt-dlp-download — OpenCode Skill

An [OpenCode](https://opencode.ai) skill that wraps `yt-dlp` for fast, resilient video
downloads on **Windows machines behind a local Clash-family proxy** (Clash Verge / mihomo).

## What it does

Bare `yt-dlp` often fails or crawls on such setups. This skill bundles a PowerShell
wrapper plus a troubleshooting knowledge base that fixes the common issues automatically:

- **Auto proxy detection** — finds the actual listening port of `verge-mihomo` /
  `mihomo` / `clash-meta` processes (it is user-configurable and often *not* 7890),
  verifies it with a real request, falls back to direct if no proxy is running
- **Speed levers** — prefers direct-https formats over HLS (`-S proto`), uses `aria2c`
  with 16 connections when available, and downloads HLS fragments concurrently otherwise
  (combined effect: roughly 2 orders of magnitude faster than default HLS single-thread)
- **Anti-bot bypass** — passes `--impersonate chrome` (via `curl_cffi`) by default,
  required by sites that enforce browser TLS-fingerprint checks (`HTTP 410 Gone`)
- **Resilience** — resume (`-c`), retries, fragment retries, `--no-playlist`,
  progress via `--newline`

## Install

Copy this folder into your OpenCode skills directory:

```
%USERPROFILE%\.config\opencode\skills\yt-dlp-download\
```

## Requirements

- Windows PowerShell 5+
- [`yt-dlp`](https://github.com/yt-dlp/yt-dlp) (`pip install -U yt-dlp`)
- **deno (JS runtime)** — newer yt-dlp requires it for YouTube; without it you get
  "Sign in to confirm you're not a bot": `winget install DenoLand.Deno`
- `curl_cffi` for `--impersonate` (`pip install -U curl_cffi`)
- Optional: [`aria2c`](https://github.com/aria2/aria2) on PATH for multi-connection speedups
- Optional: Clash Verge / mihomo running, for networks that need a proxy

## Usage

```powershell
# download (output dir defaults to %USERPROFILE%\Downloads)
powershell -File download.ps1 "<URL>" -Out "D:\Videos"

# preview title/duration without downloading
powershell -File download.ps1 "<URL>" -Simulate

# force a specific proxy, or disable browser impersonation
powershell -File download.ps1 "<URL>" -Proxy "http://127.0.0.1:7890" -NoImpersonate

# pass browser cookies when a site demands bot verification (e.g. YouTube)
powershell -File download.ps1 "<URL>" -Cookies chrome
```

Parameters: `-Url` (required), `-Out`, `-Proxy`, `-YtDlp`, `-Connections`, `-Cookies`,
`-Simulate`, `-NoImpersonate`.

## Supported sites

Anything yt-dlp supports (~1,750 extractor entries on 2026.12.12; full list:
`yt-dlp --list-extractors`), plus direct `.mp4` / `.m3u8` media links.

| URL type | Behavior |
|---|---|
| YouTube (`watch?v=`, `youtu.be`, Shorts) | Needs the deno JS runtime; `&list=…` params in the URL are ignored (`--no-playlist`) |
| Bilibili (BV/av links) | Direct, no proxy; >480p / VIP quality needs `-Cookies edge` or `-Cookies firefox` with a logged-in profile |
| Twitter/X, TikTok, Instagram | Work through the proxy, default impersonation covers most |
| TLS-fingerprint-blocked sites (HTTP 410) | Handled by default `--impersonate chrome` |
| Netflix, Disney+, other DRM streams | **Not supported** — yt-dlp does not bypass DRM |

## Tips from the field

- Test a new/failing site with `-Simulate` first — errors show up in seconds
- YouTube "Sign in to confirm you're not a bot" → install deno, rerun (cookies usually not needed)
- Interrupted download? Rerun the same command; it resumes from the partial file
- Garbled CJK titles in the PowerShell console are a code-page display issue only — files on disk are named correctly

## Files

| File | Purpose |
|---|---|
| `SKILL.md` | Skill definition + knowledge base loaded by OpenCode |
| `download.ps1` | Bundled wrapper script |

## License

MIT
