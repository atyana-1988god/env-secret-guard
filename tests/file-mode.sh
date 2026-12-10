#!/usr/bin/env bash
set -euo pipefail

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

work="$tmp/repo"
mkdir -p "$work/bin" "$work/lib"
cp "$repo_root/bin/scan-staged" "$work/bin/scan-staged"
cp "$repo_root/lib/patterns.sh" "$work/lib/patterns.sh"
cp "$repo_root/lib/allowlist.sh" "$work/lib/allowlist.sh"
chmod +x "$work/bin/scan-staged"
git -C "$work" init -q

run_scan() {
  (cd "$work" && ./bin/scan-staged --file "$1") 2>&1
}

printf '%s\n' 'name = "demo"' > "$work/app.env"
if ! run_scan "$work/app.env" >/dev/null; then
  printf '%s\n' "expected safe file to pass" >&2
  exit 1
fi

printf '%s\n' 'token = "abcdefghijklmnop"' > "$work/app.env"  # secret-guard:allow
if run_scan "$work/app.env" >/dev/null; then
  printf '%s\n' "expected secret file to fail" >&2
  exit 1
fi

printf '%s\n' "file mode checks passed"
