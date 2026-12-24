#!/usr/bin/env bash
# Regenerates the Claude Code skill and subagent from PROMPT.md, so the three
# never drift apart. Run after editing PROMPT.md.
set -euo pipefail
cd "$(dirname "$0")/.."

# shellcheck disable=SC2016  # backticks are Markdown, not command substitution
identity='
## Your identity on GitHub

Use `santa-gh` (not `gh`) for every GitHub call: listing PRs, reading diffs,
posting reviews, filing issues. It runs the GitHub CLI as the Santa Bear
GitHub App, so your reviews are signed by santa-bear[bot] and you cannot
push code. If `santa-gh` is missing or fails, stop and say so; never fall
back to plain `gh`, which would review as the human.
'

body=$(sed '1,/^$/d' PROMPT.md)   # PROMPT.md without its title line

{
  printf -- '---\nname: santa-bear\ndescription: Review open pull requests twice (does it do what was asked; would it hurt anyone) and approve or request changes as the Santa Bear GitHub App. Use when asked to review PRs, run Santa Bear, or check a PR before merge.\n---\n\n'
  printf '# Santa Bear\n\n%s\n%s' "$body" "$identity"
} > skill/santa-bear/SKILL.md

{
  printf -- '---\nname: santa-bear\ndescription: Code reviewer that checks every open pull request twice and approves or requests changes as the Santa Bear GitHub App. Use proactively after an agent opens a PR.\ntools: Bash, Read, Grep, Glob\n---\n\n'
  printf '# Santa Bear\n\n%s\n%s' "$body" "$identity"
} > agents/santa-bear.md

echo "built skill/santa-bear/SKILL.md and agents/santa-bear.md from PROMPT.md"
