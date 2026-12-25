# aireset-check

A transparent, ~50-line **read-only POSIX shell diagnostic** for developers running Claude Code, Codex CLI, Cursor, or Docker devcontainers behind VPNs, corporate proxies, WSL2, or iCloud Private Relay.

## What It Catches in 5 Seconds

- **Browser-vs-Terminal Split-Tunnel:** Chrome/Safari VPN extensions and Apple iCloud Private Relay only route browser tabs, leaving `claude`, `codex`, and `curl` exiting through a different IP/ASN or country.
- **IPv6 Direct Leaks:** IPv4 routed inside a VPN TUN interface while IPv6 leaks directly out your local ISP.
- **Dangerous Shell Env Flags (Booleans Only):** Flags whether `HTTPS_PROXY`, `ANTHROPIC_BASE_URL`, `OPENAI_BASE_URL`, or `CLAUDE_CODE_OAUTH_TOKEN` are `set` or `unset` — **without ever printing or transmitting their values**.
- **Endpoint TLS Reachability:** Measures live unauthenticated TLS handshake and HTTP status against `api.anthropic.com`, `api.openai.com`, `generativelanguage.googleapis.com`, and `openrouter.ai`.

## Security & Privacy Guarantee

Inspect the entire script in 5 seconds before running it:

```sh
curl -fsSL https://aireset.info/en/cli-check
```

| Check | Guarantee |
| :--- | :--- |
| Reads API keys or OAuth token values? | **No.** Prints only literal `set` / `unset` booleans for 7 allowlisted env var names. |
| Reads local files or installs binaries? | **No.** Zero filesystem writes, zero daemons, zero local proxies started. |
| Network calls made | Only `1.1.1.1/cdn-cgi/trace`, unauthenticated `GET /` to the 4 AI API hosts, and optional `--sync <token>` ping to `aireset.info`. |

## Quick Start

Run locally without installing anything:

```sh
sh ./aireset-check.sh
```

Or run directly from `aireset.info` after inspecting the source:

```sh
curl -fsSL https://aireset.info/en/cli-check | sh
```

### Side-by-Side Browser vs Terminal Split-Tunnel Check

1. Open [https://aireset.info/en/check](https://aireset.info/en/check) in your browser and open the **Browser vs Terminal** panel to generate a one-time sync token.
2. Run in the exact terminal or devcontainer where your coding agent runs:

```sh
sh ./aireset-check.sh --sync YOUR_ONE_TIME_TOKEN
```

Your browser tab will immediately compare browser exit IP/ASN vs terminal exit IP/ASN.

## Visibility Boundary

`aireset-check` and `aireset.info/en/check` only observe public network and local shell hygiene signals (IPv4/IPv6, ASN datacenter/VPN lists from IPtoASN + open `bad-asn-list`, PTR, DNSBL, Tor/iCloud Relay/WARP, Split-Tunnel, clock drift). Upstream provider internals (Cloudflare Bot Score, JA4 TLS scores, Stripe Radar billing history, and private account history) are unobservable externally.

## License

MIT — see [LICENSE](LICENSE).
