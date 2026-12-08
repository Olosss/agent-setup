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
needs_login="$(grep 'Needs authentication' <<<"$mcp_status" | awk -F': ' '{print $1}' || true)"
failed="$(grep 'Failed to connect' <<<"$mcp_status" | awk -F': ' '{print $1}' || true)"

if [ -n "$needs_login" ]; then
  echo "Connectors waiting for your login on this computer (once per computer):"
  while read -r server; do echo "  claude mcp login $server"; done <<<"$needs_login"
  if [ -t 0 ]; then
    read -r -p "Open these logins in the browser now? [y/N] " answer || answer=""
    if [ "$answer" = "y" ]; then
      while read -r server; do claude mcp login "$server" </dev/tty || true; done <<<"$needs_login"
    fi
  fi
fi

if [ -n "$failed" ]; then
  echo "Connectors that failed to connect (they need setup, not only a login):"
  while read -r server; do echo "  $server"; done <<<"$failed"
fi

echo "Setup done. Start a new Claude Code session to load it."
