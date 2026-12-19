#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: bash tool.sh [--] [PATH_VALUE]\nAudit PATH entries without running external commands.\n'
}

literal=0
if [[ ${1-} == -- ]]; then
  literal=1
  shift
fi
if (( $# > 1 )); then
  usage >&2
  exit 2
fi
if (( ! literal )) && [[ ${1-} == --help || ${1-} == -h ]]; then
  usage
  exit 0
fi

remaining=${1-${PATH-}}
seen=:
failed=0
while :; do
  entry=${remaining%%:*}
  status=ok
  if [[ -z $entry ]]; then
    status=empty
  elif [[ $entry != /* ]]; then
    status=relative
  elif [[ ! -d $entry ]]; then
    status=missing
  else
    case $seen in
      *":$entry:"*) status=duplicate ;;
    esac
  fi
  seen+="$entry:"
  printf '%s\t%s\n' "$status" "$entry"
  if [[ $status != ok ]]; then
    failed=1
  fi
  [[ $remaining == *:* ]] || break
  remaining=${remaining#*:}
done
exit "$failed"
