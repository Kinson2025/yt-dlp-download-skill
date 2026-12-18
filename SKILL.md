---
name: yt-dlp-download
description: Use when downloading videos with yt-dlp on Windows behind a local proxy (Clash family), or when yt-dlp fails with HTTP 410 Gone, SSL_ERROR_SYSCALL, connection closed, or "Failed to connect over proxy" errors
---

# yt-dlp Download

## Quick Start

Run the bundled script (auto-detects Clash Verge mixed-port):

```powershell
powershell -File "<path-to-skill>\download.ps1" "<URL>" -Out "<dir>"
```

Add `-Simulate` to test without downloading. `-Proxy` overrides auto-detection.
Add `-Cookies chrome` (or `edge`/`firefox`) if the site demands login to confirm
you're not a bot (e.g. newer YouTube downloads may fail with
"Sign in to confirm you're not a bot").

## Supported URLs

Any URL yt-dlp handles (~1,750 extractor entries on 2026.12.12 — run
`yt-dlp --list-extractors` for the full list), plus direct media links
(`.mp4` / `.m3u8` URLs via the generic downloader). Practical cheat sheet:

| URL type | Behavior |
|---|---|
| YouTube `watch?v=` / `youtu.be` / Shorts | Needs a JS runtime (see Troubleshooting). Playlist params like `&list=WL` in the URL are ignored by `--no-playlist` — only the linked video downloads |
| Bilibili `bilibili.com/video/BV…` / `av…` | Direct access, no proxy needed; >480p / VIP quality requires logged-in cookies: `-Cookies edge` or `-Cookies firefox` |
| Twitter/X, TikTok, Instagram | Work through the proxy; default `--impersonate chrome` covers most |
| Sites enforcing browser TLS-fingerprint checks (HTTP 410) | Covered by default `--impersonate chrome` |
| Vimeo, Twitch VODs, Dailymotion, podcast video | Supported upstream |
| DRM-protected streams (Netflix, Disney+, streaming music) | **Not supported** — yt-dlp cannot and will not bypass DRM |

## Recommended Workflow

1. **New or failing site?** Run `-Simulate` first — it surfaces extraction/bot errors
   in seconds instead of mid-download
2. **YouTube "not a bot" error:** install deno (`winget install DenoLand.Deno`) —
   this alone usually fixes it, no cookies needed. If you must use cookies and get
   "Could not copy Chrome cookie database" (yt-dlp#7271, Chrome 127+ app-bound
   encryption), switch to `-Cookies edge` / `-Cookies firefox`
3. **Stalled or timed-out download:** rerun the exact same command — `-c` resumes
   from the partial file
4. **CJK titles look garbled in the console:** that is PowerShell's GBK code page
   display only; the saved file name is correct. Verify with
   `[Console]::OutputEncoding=[Text.Encoding]::UTF8; Get-ChildItem`

## Speed Optimization

Typical measured speedup tiers (will vary by network):

| Setup | Relative speed |
|---|---|
| HLS single connection | slow |
| Direct https single connection | ~15x faster |
| Direct https + aria2c 16 connections | ~10x faster again |

Three levers, all applied by download.ps1 automatically:
1. `-S proto` — prefer direct https formats over HLS (m3u8)
2. `--downloader aria2c` with `-x16 -s16 -j16` — multi-connection download (needs aria2 on PATH, e.g. via scoop/choco)
3. `--concurrent-fragments 8` — parallel HLS fragments when only m3u8 is available

Also matters: proxy node selection. A faster node in Clash scales everything above.

## Key Facts (Windows + Clash setups)

- yt-dlp installed via pip is usually on PATH (`%LOCALAPPDATA%\Programs\Python\Python3xx\Scripts\yt-dlp.exe`)
- `curl_cffi` installed → `--impersonate chrome` works. REQUIRED for sites that enforce browser TLS-fingerprint checks, otherwise HTTP 410
- Clash Verge mixed port is NOT guaranteed to be 7890; it is user-configurable. Always detect, never assume
- Foreign sites may be blocked without proxy: SSL_ERROR_SYSCALL / abrupt connection close = route through Clash
- Newer yt-dlp needs a JS runtime for YouTube: install deno (`winget install DenoLand.Deno`). Without it, expect "Sign in to confirm you're not a bot" or missing formats (n challenge). download.ps1 also passes `--remote-components ejs:github` for the EJS solver
- Chrome cookie extraction often fails on Windows (Chrome 127 app-bound encryption, yt-dlp#7271): "Could not copy Chrome cookie database" → prefer the deno route; `-Cookies edge`/`-Cookies firefox` as fallback

## Manual Command

```powershell
yt-dlp --impersonate chrome --proxy http://127.0.0.1:<port> -c --no-playlist -S proto `
  --downloader aria2c --downloader-args "aria2c:-x16 -s16 -j16" -P "<dir>" "<url>"
```

Detect Clash port manually:

```powershell
$p = (Get-Process verge-mihomo -ErrorAction SilentlyContinue).Id
netstat -ano | findstr "LISTENING" | findstr " $p"
```

Then test candidates with `curl.exe -x http://127.0.0.1:<port> -s -o NUL --max-time 5 https://www.google.com`.

## Troubleshooting

| Symptom | Fix |
|---|---|
| HTTP 410 Gone | add `--impersonate chrome`; if "no impersonate target available": `pip install -U curl_cffi` |
| SSL_ERROR_SYSCALL / connection closed | use Clash proxy |
| Failed to connect over proxy | wrong port or Clash not running; re-detect port |
| Slow / timeout mid-download | rerun same command; `-c` resumes partial files |
| "Sign in to confirm you're not a bot" (YouTube) | install a JS runtime: `winget install DenoLand.Deno`, then rerun; `-Cookies chrome`/`edge` as fallback |
| "Could not copy Chrome cookie database" | Chrome 127+ app-bound encryption (yt-dlp#7271); use `-Cookies edge`/`firefox`, or rely on deno instead |
| Long HLS download | use `--newline` to get per-fragment progress; raise shell timeout |
