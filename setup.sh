#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
user_claude_md="$HOME/.claude/CLAUDE.md"
import_line="@$repo_dir/CLAUDE.md"

if ! command -v claude >/dev/null 2>&1; then
  echo "Claude Code is not installed. Install it first: https://code.claude.com/docs/en/setup" >&2
  exit 1
fi

profile=""
if [ "${1:-}" = "--profile" ]; then
  profile="${2:-}"
  if [ -z "$profile" ] || [ ! -f "$repo_dir/profiles/$profile.txt" ]; then
    echo "Usage: setup.sh --profile <name>, run from the project's folder. Profiles: $(ls "$repo_dir/profiles" | sed 's/\.txt$//' | tr '\n' ' ')" >&2
    exit 1
  fi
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

if [ -n "$profile" ]; then
  echo "Enabling the $profile profile for $PWD only"
  while read -r plugin || [ -n "${plugin:-}" ]; do
    [ -z "${plugin:-}" ] && continue
    claude plugin install "$plugin" --scope local
    claude plugin enable "$plugin" --scope local >/dev/null 2>&1 || true
  done <"$repo_dir/profiles/$profile.txt"
fi

if grep -q '^typescript-lsp@' "$repo_dir/plugins.txt" && ! command -v typescript-language-server >/dev/null 2>&1; then
  node_major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
  if [ "$node_major" -ge 22 ] && command -v npm >/dev/null 2>&1; then
    echo "Installing typescript-language-server (needed by typescript-lsp)"
    npm install -g typescript-language-server typescript
  else
    echo "typescript-lsp needs typescript-language-server, which needs Node 22 or newer as the default node (for example: nvm alias default 24). Then run setup.sh again." >&2
  fi
fi

mkdir -p "$(dirname "$user_claude_md")"
touch "$user_claude_md"
if ! grep -qxF "$import_line" "$user_claude_md"; then
  echo "Linking $repo_dir/CLAUDE.md from $user_claude_md"
  printf '%s\n' "$import_line" >>"$user_claude_md"
fi

echo "Checking connectors..."
mcp_status="$(claude mcp list 2>/dev/null || true)"
logins="$(grep 'Needs authentication' <<<"$mcp_status" | awk -F': ' '{print "claude mcp login " $1}' || true)"
failed="$(grep 'Failed to connect' <<<"$mcp_status" | awk -F': ' '{print $1}' || true)"

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI (gh) is not installed. Install it from https://cli.github.com, then run setup.sh again."
elif ! gh auth status >/dev/null 2>&1; then
  logins="${logins:+$logins$'\n'}gh auth login"
fi

if [ -n "$logins" ]; then
  echo "Logins waiting for you on this computer (once per computer):"
  while read -r login; do echo "  $login"; done <<<"$logins"
  if [ -t 0 ]; then
    read -r -p "Open these logins in the browser now? [y/N] " answer || answer=""
    if [ "$answer" = "y" ]; then
      while read -r login; do bash -c "$login" </dev/tty || true; done <<<"$logins"
    fi
  fi
fi

if [ -n "$failed" ]; then
  echo "Connectors that failed to connect (they need setup, not only a login):"
  while read -r server; do echo "  $server"; done <<<"$failed"
fi

echo "Setup done. Start a new Claude Code session to load it."
