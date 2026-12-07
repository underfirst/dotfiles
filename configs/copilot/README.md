# Copilot CLI skills

Copilot CLI skills are Markdown instructions with optional supporting files. They
are separate from Herdr's UI configuration in `configs/herdr/config.toml`.

`setup.sh` links skills from this directory into
`${COPILOT_HOME:-$HOME/.copilot}/skills`. The Herdr Copilot orchestrator skill
uses Herdr's CLI to create named workspaces and start Copilot CLI workers.

Herdr also ships its own `herdr` agent skill. The Herdr setup script writes the
version bundled with the installed binary to Copilot's skill directory and
`~/.agents/skills`, so it stays matched to the installed Herdr release. The
orchestrator above is a separate custom skill.

Cross-agent skills are maintained under `configs/skills/`. Setup uses the
`skills` CLI to install them globally into supported agent integrations detected
on the machine, so each installed agent can use the same source skill. To install
them separately, run `npx skills add ./configs/skills --global --all` from the
dotfiles repository.

After setup, start Copilot CLI inside a Herdr pane and invoke
`/herdr-copilot-orchestrator` when you want the parent agent to coordinate
separate Copilot CLI workers.
