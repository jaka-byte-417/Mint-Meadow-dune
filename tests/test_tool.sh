#!/usr/bin/env bash
set -euo pipefail

# Source inside command substitution to isolate the tool's variables and exit.
# Tests use builtins only and create no files.
tool=${BASH_SOURCE[0]%/*}/../tool.sh
PATH=/
export PATH

check() {
  local label=$1 expected_status=$2 expected_output=$3
  local actual actual_status
  shift 3
  if actual=$(source "$tool" "$@" 2>&1); then
    actual_status=0
  else
    actual_status=$?
  fi
  if [[ $actual_status != "$expected_status" || $actual != "$expected_output" ]]; then
    printf 'FAIL: %s\nExpected (%s): %q\nActual (%s): %q\n' \
      "$label" "$expected_status" "$expected_output" "$actual_status" "$actual" >&2
    return 1
  fi
}

help=$'Usage: bash tool.sh [--] [PATH_VALUE]\nAudit PATH entries without running external commands.'
check 'long help' 0 "$help" --help
check 'short help' 0 "$help" -h
check 'too many arguments' 2 "$help" --help extra
check 'environment default' 0 $'ok\t/'
check 'explicit empty value' 1 $'empty\t' ''
check 'duplicate directory' 1 $'ok\t/\nduplicate\t/' '/:/'
check 'relative and trailing empty entries' 1 $'relative\t./scripts\nempty\t' './scripts:'
check 'literal long help' 1 $'relative\t--help' -- --help
check 'literal short help' 1 $'relative\t-h' -- -h
check 'literal separator' 1 $'relative\t--' -- --
check 'separator with directory' 0 $'ok\t/' -- /
check 'separator with empty value' 1 $'empty\t' -- ''
check 'separator without value uses environment' 0 $'ok\t/' --
check 'too many arguments after separator' 2 "$help" -- / /
printf 'All tests passed.\n'
