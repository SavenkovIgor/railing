#!/bin/sh
# Format the tracked C++ files, or only check them with --check.
set -eu

version=23.1.8

case "${1:-}" in
'') mode='-i' ;;
--check) mode='--dry-run --Werror' ;;
*) echo "usage: $0 [--check]" >&2; exit 2 ;;
esac

cd "$(git rev-parse --show-toplevel)"
# $mode is unquoted, so that the shell splits it into options.
git ls-files -z -- '*.c' '*.h' '*.cc' '*.cpp' '*.hpp' '*.cppm' '*.ipp' |
    xargs -0 uvx "clang-format@$version" $mode
