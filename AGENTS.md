# Agent instructions for this fork

## This repository is public

`jmdrawneek/logr` is a public fork of [zerox9dev/logr](https://github.com/zerox9dev/logr). Anyone can
read every commit, branch, issue, pull request and Actions log, and deleting something later does not
remove it from forks, caches or clones. Never commit or paste into an issue, PR or log:

- secrets: `.env` files, API keys, tokens, passwords, PocketBase superuser credentials, encryption seeds
- anything about the home network: internal IPs, hostnames, Tailscale names, server paths, the
  contents of the private `homelab` repository
- personal or client data: database dumps, CSV exports, invoices, screenshots with real data in them

Put configuration that has to stay private in `jmdrawneek/homelab`, and pass secrets to Actions as
repository secrets.

The code is AGPL-3.0. Changes made here are published here, which also satisfies the licence for
the deployed copy.

## Staying close to upstream

A scheduled workflow merges upstream `main` into this fork every day and deploys the result, so
every upstream file edited here becomes a possible merge conflict.

- Put fork-only work in files upstream does not have: `fork/`, `.github/workflows/fork-*.yml`,
  this file and `.claude/CLAUDE.md`.
- When a change to an upstream file is unavoidable, keep the diff small. If the change is useful to
  everyone, offer it upstream as a pull request instead.
- Do not edit `.github/workflows/build.yml`. It is upstream's pipeline, and it is disabled in this
  fork. `fork-images.yml` replaces it.
- Read `CLAUDE.md` for upstream's own notes on the code.

## Merging to `main` deploys

A push to `main` builds `ghcr.io/jmdrawneek/logr` and `ghcr.io/jmdrawneek/logr-pocketbase`, and the
server picks up the new `:main` images within 15 minutes. So:

- Work on a branch and open a pull request. CI runs `npm run check` on it.
- Run `npm run check` locally before pushing.
- Files in `pb_migrations/` run against the live database on the next deploy. Write them so they
  only add to the schema, and give each one a `down` step. The server backs up the database before
  each deploy, but restoring a backup loses everything written since.

`fork/README.md` explains the workflows and the one-off setup they need.
