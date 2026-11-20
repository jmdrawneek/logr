# Fork notes

This is a public fork of [zerox9dev/logr](https://github.com/zerox9dev/logr) that stays in sync with
upstream and deploys to a self-hosted server. Read [`AGENTS.md`](../AGENTS.md) before changing
anything: everything in this repository is public.

## What the fork adds

| File                                     | Purpose                                                                                      |
| ---------------------------------------- | -------------------------------------------------------------------------------------------- |
| `.github/workflows/fork-images.yml`      | Runs `npm run check` on PRs and pushes. On `main`, also builds and pushes both images to GHCR. |
| `.github/workflows/fork-sync-upstream.yml` | Merges upstream daily. Pushes to `main` when clean and passing; otherwise opens a PR.      |
| `fork/docker-bake.hcl`                   | Builds `logr` and `logr-pocketbase`, tagged `sha-<commit>` and `main`.                       |
| `fork/pocketbase.Dockerfile`             | Upstream's PocketBase image plus this commit's `pb_migrations/`.                             |
| `AGENTS.md`, `.claude/CLAUDE.md`         | Instructions for Codex and Claude Code.                                                      |

Every one of these is a file upstream does not have, so syncing never conflicts on them.

## Images

- `ghcr.io/jmdrawneek/logr:main` and `:sha-<commit>`
- `ghcr.io/jmdrawneek/logr-pocketbase:main` and `:sha-<commit>`

Both are public, because packages published from a public repository inherit its visibility. The
server pulls `:main`. To roll back, pin both images to an older `sha-` tag on the server.

To build locally: `docker buildx bake -f fork/docker-bake.hcl --load`.

## One-off setup

1. Enable Actions on the fork: Settings → Actions → General → Allow all actions.
2. Disable upstream's pipeline, which would push to upstream's GHCR namespace:
   `gh workflow disable build.yml -R jmdrawneek/logr`
3. Create a fine-grained personal access token limited to `jmdrawneek/logr`, with read and write
   access to Contents, Workflows, Pull requests and Issues. Save it as the repository secret
   `UPSTREAM_SYNC_TOKEN`:
   `gh secret set UPSTREAM_SYNC_TOKEN -R jmdrawneek/logr`
4. Run the sync once by hand to check it works:
   `gh workflow run fork-sync-upstream.yml -R jmdrawneek/logr`

## How a change reaches the server

1. Something lands on `main`: a merged PR, or a clean upstream merge from the sync workflow.
2. `fork-images.yml` checks it, builds both images and moves `:main` to them.
3. Within 15 minutes, a timer on the server pulls the new images, backs up the PocketBase data, and
   restarts the stack. PocketBase applies any new migrations as it starts. If the app does not
   become healthy, the server goes back to the previous images and leaves the backup in place.

The server side lives in the private `homelab` repository.
