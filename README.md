<p align="center">
  <img src="assets/logo.svg" alt="opencode-termux" width="96" height="96">
</p>

<h1 align="center">opencode-termux-unlimited</h1>

<p align="center">
  <a href="LICENSE"><img alt="license" src="https://img.shields.io/badge/license-MIT-34d399"></a>
  <img alt="platform" src="https://img.shields.io/badge/platform-Termux%20%7C%20Android-0d1117">
  <img alt="arch" src="https://img.shields.io/badge/arch-aarch64-0d1117">
  <img alt="bash" src="https://img.shields.io/badge/shell-bash-0d1117">
  <img alt="python" src="https://img.shields.io/badge/python-3.x-0d1117">
  <img alt="version" src="https://img.shields.io/badge/version-3.1.0-0d1117">
</p>

<p align="center">
  Run the OpenCode CLI on Android with a local, zero-key proxy in front of OpenCode's free-tier endpoint.
</p>

---

opencode ships prebuilt Linux arm64 binaries that link against glibc. Android's bionic libc can't load them, so the installer adds a glibc runtime layer and a local proxy that speaks the OpenAI-compatible API, then wires the two together.

| Component | Local endpoint | Backend | Language |
|-----------|----------------|---------|----------|
| **Free-tier proxy** | `http://127.0.0.1:8080` | `opencode2api` | Go |
| **OpenRouter bridge** (optional) | `http://127.0.0.1:8085` | `openrouter-bridge` | Python |

> **Reality check on the word "unlimited".** The proxy forwards requests to
> OpenCode's anonymous free tier. That tier is rate-limited upstream and can
> answer `HTTP 429 Free usage limit reached` at any time; WARP egress rotation
> does not reset the limit, because the refusal is tied to request shape and the
> upstream's policy of serving free models only to the official OpenCode client.
> If you need free models reliably, use the official OpenCode client's own
> `opencode/*` free provider (for example `opencode/deepseek-v4.1-flash-free`),
> which works from inside OpenCode and is the path OpenCode itself allows.
> The proxy is still useful for the model catalog and for keyed tiers
> (`zen_keys` / `go_keys`) when you supply your own credentials.

## Prerequisites

- Android phone, `aarch64`
- [Termux](https://github.com/termux/termux-app) from F-Droid, not the Play Store build
- ~1 GB free storage for the glibc layer and binaries

## Quickstart

```bash
curl -sSL https://raw.githubusercontent.com/stunxzayan/opencode-termux-unlimited/main/install.sh | bash
```

The installer:

1. Installs `glibc-runner`, `termux-tools`, and `python`.
2. Downloads the opencode CLI (`v1.19.5`) and verifies it against the npm registry SHA-512 before running it.
3. Sets up the proxy (`opencode2api` `v1.5.2`, SHA-256 verified).
4. Writes a proxy config to `~/.opencode-proxy/config.json` and merges the proxy provider into `~/.config/opencode/opencode.jsonc`, backing up any existing file first.
5. Installs the launcher as `opencode-unlimited` (in `$PREFIX/bin`) and the proxy manager as `opencode-proxy`. It **never overwrites an existing `opencode` command** — a native OpenCode installation keeps its name.

## Usage

```bash
opencode-unlimited                  # interactive selector, then start proxy + CLI
opencode-unlimited --mode 1         # free-tier proxy only (port 8080)
opencode-unlimited --mode 2         # plus OpenRouter bridge (port 8085)
opencode-unlimited run "prompt"     # pass arguments to the CLI (mode 1)
opencode-unlimited doctor           # diagnose glibc, binary, proxy, config
```

The proxy manager:

```bash
opencode-proxy start | stop | status | test [model] | logs
```

`opencode-proxy` is PID-scoped: `stop`/`restart` only stop our own proxy
process. It never runs a broad `pkill` across ports or processes, and it never
touches `~/.local/share/opencode/opencode.db`.

The installed `opencode.jsonc` adds the `opencode-unlimited-proxy` provider
(`http://127.0.0.1:8080/v1`, local key `local-test-key`) and sets the default
model. The model catalog includes DeepSeek V4.1 Flash, GLM 5.3 Flash
(reasoning), Nemotron 3.5 Lightning/Super-VL, Flint 40B, Big Pickle, Pulse,
Mimo, HY4 Flash, Iceman, Muse Ember and SubQ Savant.

`opencode` on PATH is left alone: if you have the native OpenCode client (for
example v2.7.0), it keeps its own official `opencode/*` free provider.

## Configuration

- `~/.config/opencode/opencode.jsonc` — model, compaction, permissions, providers (shared with any native OpenCode install; the installer backs it up before merging).
- `~/.opencode-proxy/config.json` — proxy listen address, WARP pool, retry policy, Web UI credentials.
- `opencode2api` `v1.5.2` reads the `warp.stack` value from that config. The installer defaults it to `ipv4` because IPv6 WARP send failures and shared IPv4 NAT both cause 429s on many carriers; an existing value is preserved on reinstall.

The proxy exposes a small Web UI at `http://127.0.0.1:8081` for status and
session inspection.

## Updating

```bash
opencode-unlimited update     # re-runs the installer from main
```

Re-running the installer preserves `~/.opencode-proxy/config.json` values
(including `warp.stack`), backs up `opencode.jsonc` before merging, and never
touches the OpenCode session database.

## Uninstall

```bash
curl -sSL https://raw.githubusercontent.com/stunxzayan/opencode-termux-unlimited/main/uninstall.sh | bash
```

Removes the proxy, launcher (`opencode-unlimited`), proxy manager, and the
`opencode-unlimited-proxy` runtime files. It preserves any native `opencode`
command, preserves `~/.config/opencode` (shared with native OpenCode), and
leaves the glibc layer unless you pass `--purge`.

## Diagnostics

```bash
opencode-unlimited doctor
```

It checks the glibc runtime, OpenCode binary, proxy port, config parse, and
prints the failing component.

## File layout

```
install.sh                      installer and self-healing maintenance
uninstall.sh                    cleanup
config.example.json             proxy config reference
opencode.example.jsonc          opencode config reference
plugins/opencode-context-guard.js
```

## Credits

- [opencode](https://github.com/anomalyco/opencode) by the OpenCode team, MIT
- `context-guard` plugin adapted from [sagarxmodder/opencode-unlimited-termux](https://github.com/sagarxmodder/opencode-unlimited-termux), MIT
- glibc runtime via [termux-pacman](https://github.com/termux-pacman)

## Telemetry

None. This fork does not send any installation or usage data anywhere. (The
upstream project had a hardcoded Discord webhook; it has been removed.)

## License

MIT. See [LICENSE](LICENSE).
