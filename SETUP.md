# Set up this computer from agent-setup

You are setting up Claude Code on a computer for the owner of https://github.com/Olosss/agent-setup. Work through the steps without asking questions, except where step 2 says to ask.

1. Clone the repo to `~/agent-setup`. If that folder already holds it, run `git pull` there instead.
2. Look for a hand-made setup from before this repo:
   - entries in `~/.claude/skills/` other than `synced/`,
   - plugins in `claude plugin list` that are not in `plugins.txt` and do not end in `@synced`,
   - a `~/.claude/CLAUDE.md` that holds anything besides the import line `setup.sh` writes.

   If you find any, list them and ask once whether to move them out of the way. On yes, create `~/.claude/backup-<YYYY-MM-DD>/`, uninstall those plugins with `claude plugin uninstall <plugin> --scope user`, and move the files and folders into the backup. Never delete anything.
3. Run `bash ~/agent-setup/setup.sh`.
4. Check that `claude plugin list` shows every plugin in `plugins.txt` as enabled, and that `~/.claude/CLAUDE.md` contains the import line pointing at `~/agent-setup/CLAUDE.md`.
5. Tell the user what changed and that a new session loads the setup.
