#!/usr/bin/env zsh

root=${0:A:h:h}
source "$root/geometry.zsh" || exit 1

setopt SH_WORD_SPLIT
fixture=$(mktemp -d) || exit 1
trap 'rm -rf -- "$fixture"' EXIT
repo="$fixture/project with spaces"
mkdir -p -- "$repo" || exit 1
git init -q -- "$repo" || exit 1
builtin cd -- "$repo" || exit 1

geometry_repo_root() { git rev-parse --show-toplevel; }
GEOMETRY_PROMPT=(geometry_repo_root)
geometry::prompt 2>"$fixture/prompt.stderr"
if [[ -s "$fixture/prompt.stderr" ]]; then
  cat "$fixture/prompt.stderr" >&2
  exit 1
fi
if [[ $PROMPT != " $repo " ]]; then
  print -u2 -- "Expected a prompt for $repo, got '$PROMPT'"
  exit 1
fi

builtin cd -- "$fixture" || exit 1
result=$(geometry::wrap "$repo" geometry_repo_root) || exit 1
[[ $result == "$repo" ]]
