#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
user_claude_md="$HOME/.claude/CLAUDE.md"
import_line="@$repo_dir/CLAUDE.md"

if ! command -v claude >/dev/null 2>&1; then
  echo "Claude Code is not installed. Install it first: https://code.claude.com/docs/en/setup" >&2
  exit 1
fi

known_marketplaces="$(claude plugin marketplace list 2>/dev/null)"
while read -r name source || [ -n "${name:-}" ]; do
  [ -z "${name:-}" ] && continue
  if ! grep -qF "$name" <<<"$known_marketplaces"; then
    echo "Adding marketplace $name"
    claude plugin marketplace add "$source"
  fi
done <"$repo_dir/marketplaces.txt"

installed_plugins="$(claude plugin list 2>/dev/null)"
while read -r plugin || [ -n "${plugin:-}" ]; do
  [ -z "${plugin:-}" ] && continue
  if ! grep -qF "$plugin" <<<"$installed_plugins"; then
    echo "Installing $plugin"
    claude plugin install "$plugin" --scope user
  fi
  claude plugin enable "$plugin" --scope user >/dev/null 2>&1 || true
done <"$repo_dir/plugins.txt"

mkdir -p "$(dirname "$user_claude_md")"
touch "$user_claude_md"
if ! grep -qxF "$import_line" "$user_claude_md"; then
  echo "Linking $repo_dir/CLAUDE.md from $user_claude_md"
  printf '%s\n' "$import_line" >>"$user_claude_md"
fi

echo "Setup done. Start a new Claude Code session to load it."
