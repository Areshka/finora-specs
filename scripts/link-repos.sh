#!/usr/bin/env bash
# Connects the sibling code repositories to this BMad install. Everything it does there is local:
# a git config value and skill links listed in .git/info/exclude.
set -euo pipefail

specs="$(cd "$(dirname "$0")/.." && pwd)"

for repo in "$specs/../finora-backend" "$specs/../finora-frontend"; do
  git -C "$repo" config bmad.workspace "$specs"
  exclude="$(git -C "$repo" rev-parse --absolute-git-dir)/info/exclude"
  mkdir -p "$(dirname "$exclude")"

  for skills in .claude/skills .agents/skills; do
    mkdir -p "$repo/$skills"
    for skill in "$specs/$skills"/bm*; do
      ln -sfn "$(realpath --relative-to="$repo/$skills" "$skill")" "$repo/$skills/$(basename "$skill")"
    done
    grep -qxF "$skills/bm*" "$exclude" 2>/dev/null || echo "$skills/bm*" >>"$exclude"
  done

  echo "linked $(basename "$repo")"
done
