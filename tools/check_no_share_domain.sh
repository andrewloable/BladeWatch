#!/usr/bin/env bash
# Fails when the repository holds an owner's share-server domain or a Cloudflare tunnel credential
# (BladeWatch-1ux8.10). Every owner runs the share server on their own domain, so share/ may name
# only placeholder and well-known public hosts, and no tunnel token may be committed anywhere.
#
#   tools/check_no_share_domain.sh [git-work-tree]     (default: this repository)
#
# Checks tracked AND untracked-but-not-ignored files, so it also works before `git add`.
set -euo pipefail
root="${1:-$(git rev-parse --show-toplevel)}"
cd "$root"
fail=0

# Hosts share/ may mention: placeholders, the map tiles, local testing and documentation sites.
allowed='^(([a-z0-9-]+\.)*example\.com|tile\.openstreetmap\.org|localhost|127\.0\.0\.1|angular\.dev|github\.com|docs\.github\.com|www\.typescriptlang\.org|go\.microsoft\.com|vitest\.dev|editorconfig\.org)$'

files() { git ls-files -z --cached --others --exclude-standard -- "$@"; }

# 1. Any https/http URL in share/ (dependency lockfiles aside) must point at an allowed host.
while IFS= read -r -d '' f; do
  case "$f" in */package-lock.json|*/go.sum) continue ;; esac
  [ -f "$f" ] || continue
  while IFS= read -r host; do
    # A host without a dot is a container or machine name (http://share-server:8080), never a domain.
    [[ "$host" == *.* ]] || continue
    if ! [[ "$host" =~ $allowed ]]; then
      echo "share domain guard: $f names host '$host' (only placeholders like share.example.com belong in the repo)" >&2
      fail=1
    fi
  done < <(grep -aoE 'https?://[A-Za-z0-9.-]+' "$f" | sed -E 's#^https?://##; s#\.$##' | tr 'A-Z' 'a-z' | sort -u)
done < <(files share)

# 2. No Cloudflare tunnel credential anywhere: a filled-in TUNNEL_TOKEN, or a credentials file.
while IFS= read -r -d '' f; do
  [ -f "$f" ] || continue
  if grep -aqE 'TUNNEL_TOKEN=[A-Za-z0-9_+/=-]{40,}' "$f" || grep -aqE '"TunnelSecret"[[:space:]]*:' "$f"; then
    echo "share domain guard: $f holds a Cloudflare tunnel credential" >&2
    fail=1
  fi
done < <(files .)

if [ "$fail" -ne 0 ]; then
  echo "share domain guard: FAILED" >&2
  exit 1
fi
echo "share domain guard: ok"
