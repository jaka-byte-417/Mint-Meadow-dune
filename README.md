# Mint-Meadow-dune

Mint Meadow dune: a small Bash PATH audit tool.

- Maintainer: Dimas Saputra (Padang).
- Requires Bash; uses builtins only.
- Read-only. No downloads or dependencies.

## Run

    bash tool.sh
    bash tool.sh '/usr/bin:/bin:./scripts:'
    bash tool.sh --help

## Notes

- Prints tab-separated status and entry, in input order.
- Flags empty entries, relative paths, missing directories, and repeated valid absolute entries.
- Empty entries mean the current directory in PATH.
- Checks directory existence, not executable availability or permissions.
- Duplicate checks compare spelling, not resolved filesystem paths.
- Exit codes: 0 clean, 1 issues found, 2 invalid arguments.
- An explicit empty argument audits an empty PATH rather than the environment.
