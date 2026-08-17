# shellcheck shell=bash

# Extended regular expressions for values that should not enter the index.
# Keep patterns conservative; false positives are handled with the allow marker.
SECRET_PATTERNS=(
  'AKIA[0-9A-Z]{16}'
  'ASIA[0-9A-Z]{16}'
  'gh[pousr]_[A-Za-z0-9]{36,255}'
  'github_pat_[A-Za-z0-9_]{20,}'
  'sk-[A-Za-z0-9]{20,}'
  'xox[baprs]-[A-Za-z0-9-]{10,}'
  'AIza[0-9A-Za-z_-]{35}'
  '-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----'
  "(password|passwd|secret|token|api[_-]?key)[[:space:]]*[:=][[:space:]]*[^[:space:]]{12,}"
  '(postgres|mysql|mongodb)://[^[:space:]]+:[^[:space:]]+@'
)
