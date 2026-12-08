# Set up this computer from agent-setup

You are setting up Claude Code on a computer for the owner of https://github.com/Olosss/agent-setup. Do every step you can yourself, without asking. The user takes part only twice: the one question in step 2, and the logins in step 6. Talk to them in plain words; they don't need the details of plugins or connectors.

1. Clone the repo to `~/agent-setup`. If that folder already holds it, run `git pull` there instead.
2. Look for a hand-made setup from before this repo:
   - entries in `~/.claude/skills/` other than `synced/`,
   - plugins in `claude plugin list` that are not in `plugins.txt` and do not end in `@synced`,
   - a `~/.claude/CLAUDE.md` that holds anything besides the import line `setup.sh` writes.

   If you find any, list them and ask once whether to move them out of the way. On yes, create `~/.claude/backup-<YYYY-MM-DD>/`, uninstall those plugins with `claude plugin uninstall <plugin> --scope user`, and move the files and folders into the backup. Never delete anything.
3. Make sure the default `node` is version 22 or newer. If it is older and nvm is installed, run `nvm install 24` and `nvm alias default 24` yourself. If there is no Node at all, give the user the one command that installs it on this computer, and wait until they say it's done.
4. Run `setup.sh` in a fresh login shell, so it sees the default Node even if you changed it a moment ago:

   ```bash
   env -i HOME="$HOME" USER="$USER" TERM=xterm PATH=/usr/bin:/bin:/usr/sbin:/sbin zsh -lic 'bash ~/agent-setup/setup.sh'
   ```
5. Check that `claude plugin list` shows every plugin in `plugins.txt` as enabled, and that `~/.claude/CLAUDE.md` contains the import line pointing at `~/agent-setup/CLAUDE.md`. Fix anything missing yourself.
6. Hand over the logins. `setup.sh` ends with a list of login commands, such as `claude mcp login <name>` and `gh auth login`: each is a login only the user can do, once per computer. Give them as a numbered list, each command in its own `bash` code block, with one sentence on what it unlocks. Tell the user to run each one in a terminal, where a browser opens and they click Allow. Never run these yourself and never ask for tokens or codes. When the user says they're done, run `claude mcp list` and report which connectors are now connected and which still wait.
7. If `setup.sh` listed connectors that failed to connect, say in one line each what is missing, for example a token. Don't try to fix them.
8. Remind the user about profiles, because they tend to forget them. List each file in `~/agent-setup/profiles/` with the plugins it holds, and say that inside a project folder they can tell Claude "use my <name> profile here" to turn those plugins on for that folder only. If they name project folders now, run `bash ~/agent-setup/setup.sh --profile <name>` from each one yourself.
9. Finish with a short list of what changed, and tell the user to start a new Claude Code session to load the setup.
