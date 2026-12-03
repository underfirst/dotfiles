# Copilot CLI skills

Copilot CLI skills are Markdown instructions with optional supporting files. They
are separate from Herdr's UI configuration in `configs/herdr/config.toml`.

`setup.sh` links skills from this directory into
`${COPILOT_HOME:-$HOME/.copilot}/skills`. The Herdr Copilot orchestrator skill
uses Herdr's CLI to create named workspaces and start Copilot CLI workers.

After setup, start Copilot CLI inside a Herdr pane and invoke
`/herdr-copilot-orchestrator` when you want the parent agent to coordinate
separate Copilot CLI workers.
