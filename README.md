# agent-setup

My Claude Code setup: working style and plugins, the same on every computer.

## New computer

Install Claude Code, sign in, and paste this into Claude:

```
Set me up from https://github.com/Olosss/agent-setup and follow its SETUP.md.
```

Claude does the rest itself. At the end it gives you a short list of logins, one terminal command each, that only you can approve in the browser.

## What's inside

- `CLAUDE.md`: my working style, loaded in every session. Each rule lives in its own file that `CLAUDE.md` imports.
- `english-coaching.md`: how Claude coaches my English on every message.
- `plugins.txt`: plugins to install, one `plugin@marketplace` per line.
- `marketplaces.txt`: where those plugins come from, one `name owner/repo` per line.
- `profiles/<name>.txt`: extra plugins for one kind of project, enabled only in that project's folder. Run `bash ~/agent-setup/setup.sh --profile <name>` from the project's folder, or tell Claude "use my <name> profile here".
- `setup.sh`: adds the marketplaces, installs the plugins and links `CLAUDE.md` from `~/.claude/CLAUDE.md`. Safe to run again.
- `SETUP.md`: the steps Claude follows on a new computer.

## Changing the setup

Edit the files and push. On each computer, tell Claude "update my setup".
