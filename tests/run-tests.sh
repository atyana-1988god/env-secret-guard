#!/usr/bin/env bash
set -euo pipefail

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

work="$tmp/repo"
mkdir -p "$work/hooks" "$work/bin" "$work/lib"
cp "$repo_root/hooks/pre-commit" "$work/hooks/pre-commit"
cp "$repo_root/bin/scan-staged" "$work/bin/scan-staged"
cp "$repo_root/lib/patterns.sh" "$work/lib/patterns.sh"
cp "$repo_root/lib/allowlist.sh" "$work/lib/allowlist.sh"
chmod +x "$work/hooks/pre-commit" "$work/bin/scan-staged"

git -C "$work" init -q
passed=0
failed=0

ok() {
  passed=$((passed + 1))
  printf 'ok - %s\n' "$1"
}

bad() {
  failed=$((failed + 1))
  printf 'not ok - %s\n' "$1"
  if [[ -n ${2:-} ]]; then
    printf '%s\n' "$2"
  fi
}

run_hook() {
  (cd "$work" && ./hooks/pre-commit) 2>&1
}

printf '%s\n' 'name = "demo"' > "$work/app.env"
git -C "$work" add app.env
if output=$(run_hook); then
  ok "safe assignment passes"
else
  bad "safe assignment passes" "$output"
fi

printf '%s\n' 'token = "abcdefghijklmnop"' > "$work/app.env"  # secret-guard:allow
git -C "$work" add app.env
if output=$(run_hook); then
  bad "secret assignment blocks" "$output"
else
  ok "secret assignment blocks"
  if [[ $output == *"app.env"* ]]; then
    ok "finding names the file"
  else
    bad "finding names the file" "$output"
  fi
fi

printf '%s\n' 'token = "abcdefghijklmnop" # secret-guard:allow' > "$work/app.env"
git -C "$work" add app.env
if output=$(run_hook); then
  ok "allow marker suppresses finding"
else
  bad "allow marker suppresses finding" "$output"
fi

printf '%s\n' '-----BEGIN PRIVATE KEY-----' > "$work/key.pem"  # secret-guard:allow
git -C "$work" add key.pem
if output=$(run_hook); then
  bad "private key header blocks" "$output"
else
  ok "private key header blocks"
fi

printf '%s\n' "passed: $passed failed: $failed"
if (( failed != 0 )); then
  exit 1
fi
