#!/usr/bin/env bash
# Every check CI runs. Optional tools that are missing locally are skipped with a note; CI has them.
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root" || exit 1
failed=0

step() { printf '\n== %s\n' "$1"; }
fail() { echo "FAIL: $1"; failed=1; }

step "JSON files"
while IFS= read -r file; do
  jq empty "$file" >/dev/null 2>&1 || fail "invalid JSON: $file"
done < <(git ls-files --cached --others --exclude-standard '*.json')

step "Skill and agent frontmatter"
for file in plugins/*/skills/*/SKILL.md plugins/*/agents/*.md; do
  [[ -f "$file" ]] || continue
  head -1 "$file" | grep -qx -- '---' || { fail "$file: no frontmatter"; continue; }
  grep -qE '^name: [a-z0-9-]+$' "$file" || fail "$file: missing or invalid name"
  grep -qE '^description: .{20,}' "$file" || fail "$file: missing description"
done
for dir in plugins/*/skills/*/; do
  [[ -d "$dir" ]] || continue
  name="$(basename "$dir")"
  grep -qx "name: $name" "$dir/SKILL.md" 2>/dev/null || fail "$dir: name does not match the folder"
  grep -qE '^argument-hint: ".*"$' "$dir/SKILL.md" || fail "$dir/SKILL.md: argument-hint missing or not quoted"
done
dupes="$(find plugins/*/skills -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort | uniq -d)"
[[ -z "$dupes" ]] || fail "skill names used in more than one plugin: $dupes"

step "Plugins and families"
# Every plugin folder is a family: listed in the marketplace, in the Families section of CLAUDE.md
# and in the README, with the same version as the others.
first_version=""
for dir in plugins/*/; do
  plugin="$(basename "$dir")"
  manifest="$dir.claude-plugin/plugin.json"
  [[ -f "$manifest" ]] || { fail "$plugin: no .claude-plugin/plugin.json"; continue; }
  [[ "$(jq -r .name "$manifest")" == "$plugin" ]] || fail "$manifest: name is not $plugin"
  jq -e --arg p "$plugin" '.plugins[] | select(.name == $p and .source == ("./plugins/" + $p))' \
    .claude-plugin/marketplace.json >/dev/null || fail "marketplace.json has no entry for $plugin"
  grep -qE "^- \`$plugin\`: " CLAUDE.md || fail "CLAUDE.md Families section has no line for $plugin"
  grep -qx "### \`$plugin\`" README.md || fail "README Commands has no section for $plugin"
  version="$(jq -r .version "$manifest")"
  [[ -z "$first_version" ]] && first_version="$version"
  [[ "$version" == "$first_version" ]] || fail "$plugin is $version, other plugins are $first_version (one version for all)"
done
while IFS= read -r plugin; do
  [[ -d "plugins/$plugin" ]] || fail "marketplace.json lists $plugin, which has no folder"
done < <(jq -r '.plugins[].name' .claude-plugin/marketplace.json)

step "README matches the plugins"
for dir in plugins/*/skills/*/; do
  [[ -d "$dir" ]] || continue
  name="$(basename "$dir")"
  plugin="$(basename "$(dirname "$(dirname "$dir")")")"
  grep -q "^| \`/$plugin:$name\` |" README.md || fail "README Commands table has no row for /$plugin:$name"
done
skills=$(find plugins/pg-dev/skills -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')
agents=$(find plugins/pg-dev/agents -name '*.md' | wc -l | tr -d ' ')
grep -q "pg-dev@pg-toolkit\` lists $skills skills, $agents agents" README.md \
  || fail "README 'Check it' line does not say pg-dev has $skills skills, $agents agents"
# Backticks in the pattern below are literal.
# shellcheck disable=SC2016
while IFS= read -r row; do
  ref="${row#*/}"; ref="${ref%%\`*}"
  plugin="${ref%%:*}"; name="${ref#*:}"
  [[ -d "plugins/$plugin/skills/$name" ]] || fail "README lists /$ref, which has no skill folder"
done < <(grep -oE '^\| `/pg(-[a-z]+)?:[a-z0-9-]+`' README.md)
grep -q "^## $first_version " CHANGELOG.md || grep -q "^## Unreleased" CHANGELOG.md || fail "CHANGELOG has no section for $first_version"

step "Private terms"
# The terms live outside the repository, so naming them here would defeat the point.
terms="${PG_PRIVATE_TERMS:-$HOME/.config/pg-toolkit/private-terms}"
if [[ -f "$terms" ]]; then
  patterns="$(mktemp)"
  grep -vE '^[[:space:]]*(#|$)' "$terms" >"$patterns"
  if [[ -s "$patterns" ]]; then
    hits="$(git ls-files --cached --others --exclude-standard -z \
      | xargs -0 grep -n -i -E -f "$patterns" -- 2>/dev/null)"
    if [[ -n "$hits" ]]; then
      echo "$hits"
      fail "private terms found"
    fi
  fi
  rm -f "$patterns"
else
  echo "skipped: no $terms"
fi

step "Hook tests"
tests/run.sh || fail "hook tests"

step "shellcheck"
if command -v shellcheck >/dev/null; then
  git ls-files --cached --others --exclude-standard '*.sh' | xargs shellcheck -x || fail "shellcheck"
else
  echo "skipped: shellcheck not installed"
fi

step "claude plugin validate"
if command -v claude >/dev/null; then
  claude plugin validate --strict . >/dev/null || fail "marketplace does not validate"
  for dir in plugins/*/; do
    claude plugin validate "$dir" >/dev/null || fail "plugin $(basename "$dir") does not validate"
  done
else
  echo "skipped: claude not installed"
fi

echo
if [[ $failed -ne 0 ]]; then
  echo "Checks failed."
  exit 1
fi
echo "All checks passed."
