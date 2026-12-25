#!/usr/bin/env sh
# Strictly read-only: reads ZERO API keys, OAuth token values, or local files; starts ZERO proxies.
set -u
BASE="https://aireset.info"
SYNC_TOKEN="${SYNC_TOKEN:-}"
while [ "$#" -gt 0 ]; do
  case "$1" in
    --sync) SYNC_TOKEN="${2:-}"; shift 2 ;;
    --sync=*) SYNC_TOKEN="${1#--sync=}"; shift ;;
    *) shift ;;
  esac
done

echo "=== AI Reset Read-Only CLI Check ==="
UTC_NOW="$(date -u '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || echo unknown)"
echo "UTC clock   : $UTC_NOW"

V4_TRACE="$(curl -4 -fsS --max-time 4 https://1.1.1.1/cdn-cgi/trace 2>/dev/null || true)"
V4_IP="$(printf '%s\n' "$V4_TRACE" | awk -F= '$1=="ip"{print $2}')"
V4_LOC="$(printf '%s\n' "$V4_TRACE" | awk -F= '$1=="loc"{print $2}')"
V6_IP="$(curl -6 -fsS --max-time 3 https://1.1.1.1/cdn-cgi/trace 2>/dev/null | awk -F= '$1=="ip"{print $2}' || true)"
echo "Terminal v4 : ${V4_IP:-unavailable} (${V4_LOC:-??})"
echo "Terminal v6 : ${V6_IP:-none}"

flag_set() {
  case "$1" in
    HTTPS_PROXY) [ -n "${HTTPS_PROXY:-}" ] && echo set || echo unset ;;
    HTTP_PROXY) [ -n "${HTTP_PROXY:-}" ] && echo set || echo unset ;;
    ALL_PROXY) [ -n "${ALL_PROXY:-}" ] && echo set || echo unset ;;
    ANTHROPIC_BASE_URL) [ -n "${ANTHROPIC_BASE_URL:-}" ] && echo set || echo unset ;;
    OPENAI_BASE_URL) [ -n "${OPENAI_BASE_URL:-}" ] && echo set || echo unset ;;
    GOOGLE_GEMINI_BASE_URL) [ -n "${GOOGLE_GEMINI_BASE_URL:-}" ] && echo set || echo unset ;;
    CLAUDE_CODE_OAUTH_TOKEN) [ -n "${CLAUDE_CODE_OAUTH_TOKEN:-}" ] && echo set || echo unset ;;
    *) echo unset ;;
  esac
}
echo "Env proxies : HTTPS_PROXY=$(flag_set HTTPS_PROXY) HTTP_PROXY=$(flag_set HTTP_PROXY) ALL_PROXY=$(flag_set ALL_PROXY)"
echo "Base URLs   : ANTHROPIC_BASE_URL=$(flag_set ANTHROPIC_BASE_URL) OPENAI_BASE_URL=$(flag_set OPENAI_BASE_URL) GOOGLE_GEMINI_BASE_URL=$(flag_set GOOGLE_GEMINI_BASE_URL)"
echo "OAuth flag  : CLAUDE_CODE_OAUTH_TOKEN=$(flag_set CLAUDE_CODE_OAUTH_TOKEN)"

echo "--- Endpoint TLS/HTTP Reachability (no auth) ---"
for host in api.anthropic.com api.openai.com generativelanguage.googleapis.com openrouter.ai; do
  res="$(curl -sS -o /dev/null --max-time 4 -w 'http=%{http_code} tls=%{time_appconnect}s total=%{time_total}s' "https://${host}/" 2>/dev/null || echo 'unreachable')"
  printf "  %-34s %s\n" "$host" "$res"
done

CLEAN_TOK="$(printf '%s' "$SYNC_TOKEN" | tr -cd 'a-fA-F0-9')"
if [ -n "$CLEAN_TOK" ]; then
  echo "--- Browser vs CLI Split-Tunnel Sync ---"
  curl -fsS --max-time 6 "${BASE}/v1/cli-ping/${CLEAN_TOK}" || echo "Sync failed (expired token)."
fi
