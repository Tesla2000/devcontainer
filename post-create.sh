#!/usr/bin/env bash
set -e

git config --global --add safe.directory /workspace

# gh authenticates via GH_TOKEN (from the project's .env) or a persisted `gh auth login`;
# pushes go over the forwarded SSH agent, so keep gh on the same protocol
gh config set git_protocol ssh
gh auth status >/dev/null 2>&1 || echo "WARNING: gh is not authenticated. Add GH_TOKEN to the project's .env or run 'gh auth login' in the container."

uv sync --group dev
echo 'source "$UV_PROJECT_ENVIRONMENT/bin/activate"' >> /home/dev/.bashrc
echo 'eval "$(fzf --bash)"' >> /home/dev/.bashrc
# pre-commit refuses to install while a local core.hooksPath is set; clear a stale one first
git config --local --unset-all core.hooksPath || true
uv run pre-commit install --hook-type pre-commit --hook-type pre-push
