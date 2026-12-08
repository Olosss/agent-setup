# Working style

@english-coaching.md

## Code review

When I ask you to review code or a pull request, also run `/security-review` on the same changes and report its findings together with the rest of the review.

## This setup

This file comes from https://github.com/Olosss/agent-setup. Its folder is the path in the import line of `~/.claude/CLAUDE.md`.

When I say "update my setup", run `git pull` in that folder and then `bash setup.sh`, and tell me what changed. When I ask to change my working style or my plugins, edit `CLAUDE.md` (or a file it imports), `plugins.txt` or `marketplaces.txt` there and run `bash setup.sh`. I commit and push myself.

Plugins I need only in one kind of project live in `profiles/<name>.txt`. When I ask to use a profile in a project, run `bash <setup folder>/setup.sh --profile <name>` from that project's folder: it enables those plugins for that folder only.
