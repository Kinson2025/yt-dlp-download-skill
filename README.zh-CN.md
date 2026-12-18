# yt-dlp-download — OpenCode Skill (隐私脱敏版)

适配 OpenCode 的 skill,把 `yt-dlp` 封装成在 **Windows + Clash 系本地代理** 环境下
快速、可靠下载视频的自动方案。

## 功能

- **代理端口自动探测**:扫描 verge-mihomo / mihomo / clash-meta 进程的实际监听端口
  (Clash Verge 的 mixed 端口是用户可配置的,不一定是 7890),并真实测试连通性;
  没检测到代理则自动直连
- **提速三板斧**:`-S proto` 优选直链 https 而非 HLS、aria2c 16 线程并发、
  仅剩 m3u8 时 8 分片并发下载(相比默认方式约快两个数量级)
- **反爬绕过**:默认 `--impersonate chrome`(依赖 curl_cffi),应对强制浏览器
  TLS 指纹校验返回 HTTP 410 的站点
- **健壮性**:断点续传、重试、分片重试、--no-playlist、逐行进度输出

## 安装

把本目录整个复制进 OpenCode 的 skills 目录:

```
%USERPROFILE%\.config\opencode\skills\yt-dlp-download\
```

## 依赖

- Windows PowerShell 5+
- [`yt-dlp`](https://github.com/yt-dlp/yt-dlp)(`pip install -U yt-dlp`)
- **deno(JS 运行时)**——新版 yt-dlp 解析 YouTube 必需,否则报 "Sign in to confirm
  you're not a bot":`winget install DenoLand.Deno`
- `curl_cffi`(`pip install -U curl_cffi`,用于 `--impersonate`)
- 可选:[`aria2c`](https://github.com/aria2/aria2) 在 PATH 中(多线程加速)
- 可选:Clash Verge / mihomo(网络需要代理时)

## 用法

```powershell
# 下载(输出目录默认 %USERPROFILE%\Downloads)
powershell -File download.ps1 "<URL>" -Out "D:\Videos"

# 只预览标题/时长,不下载
powershell -File download.ps1 "<URL>" -Simulate

# 手动指定代理,或关闭浏览器伪装
powershell -File download.ps1 "<URL>" -Proxy "http://127.0.0.1:7890" -NoImpersonate

# 站点要求登录验证时(如 YouTube),借用浏览器 Cookie
powershell -File download.ps1 "<URL>" -Cookies chrome
```

参数:`-Url`(必填)、`-Out`、`-Proxy`、`-YtDlp`、`-Connections`、`-Cookies`、`-Simulate`、`-NoImpersonate`。

## 支持的站点

yt-dlp 支持的都行(2026.12.12 约 1750 个提取器条目,完整列表:
`yt-dlp --list-extractors`),也支持直接丢 `.mp4` / `.m3u8` 媒体链接。

| URL 类型 | 表现 |
|---|---|
| YouTube(`watch?v=`、`youtu.be`、Shorts) | 需要 deno JS 运行时;URL 里的 `&list=…` 列表参数被忽略(`--no-playlist`) |
| B站(BV/av 链接) | 直连免代理;>480p / 大会员画质需 `-Cookies edge` 或 `-Cookies firefox`(浏览器需已登录) |
| Twitter/X、TikTok、Instagram | 走代理可用,默认伪装已覆盖大部分 |
| TLS 指纹封锁站点(HTTP 410) | 默认 `--impersonate chrome` 解决 |
| Netflix、Disney+ 等 DRM 流媒体 | **不支持**——yt-dlp 不绕过 DRM |

## 实战经验

- 新站点/报错先 `-Simulate`,几秒暴露问题,别等下到一半才失败
- YouTube 报 "Sign in to confirm you're not a bot" → 装 deno 重跑即可,一般不需要 Cookie
- 下载中断?原命令重跑,自动从断点续传
- 控制台中文标题乱码只是 PowerShell GBK 代码页的显示问题,落盘文件名是正确的

## 许可

MIT
