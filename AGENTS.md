# AGENTS.md

Context and operational guidelines for AI coding agents working on this multi-architecture (`linux/amd64`, `linux/arm64`) Docker Hub registry.

## Images

- **`lrwx/debian`** (`docker.io/lrwx/debian/Dockerfile`): Rewrites existing APT sources to HTTPS with `main contrib non-free non-free-firmware`, installs POSIX-surviving `/etc/profile.d/ps1.sh` (sourced again from `/root/.bashrc` and `/etc/skel/.bashrc`), stays `USER root`. Flavours: `stable` (`stable-backports`, runtime tools), `develop` (`testing-backports`, dev tools), `sid` (`unstable`, dev tools), `baremin` (`stable-backports`, minimal, manual only). Cache-busts via `UPSTREAM_REV`.
- **`lrwx/java`** (`docker.io/lrwx/java/Dockerfile`): Eclipse Temurin built on `lrwx/debian`. Flavours: `jdk` (default, base `develop`, `RUN_USER=root`) and `jre` (base `runtime`, `RUN_USER=rt` `1000:1000`, stripped via `jlink`). Build args: `BASE_TAG`, `MAJOR`, `FLAVOUR`, `TEMURIN_TAG`, `JAVA_MODULES`, `RUN_USER`, `JLINK_ARGS`; copies directly when `jlink` is absent (Java 8).
- **`lrwx/uv-nvm`** (`docker.io/lrwx/uv-nvm/Dockerfile`): `nvm` (tarball, no `git`) + `libatomic1` + Node.js (`pnpm`, `yarn`) + `uv`. Flavours: `stable` (default, base `develop`, `PYTHON_SOURCE=uv`, Node stable, `RUN_USER=root`), `lts` (base `develop`, `PYTHON_SOURCE=apt` + `python-preference = "only-system"`, Node LTS, `RUN_USER=root`), `runtime` (base `runtime`, `PYTHON_SOURCE=uv`, Node stable, `RUN_USER=rt` `1000:1000` with writable `/opt/nvm` and `/opt/uv`). Cache-busts via `NVM_VERSION`, `NODE_VERSION`, `UV_VERSION`, `PYTHON_VERSION`.
- **`lrwx/tccli`** (`docker.io/lrwx/tccli/Dockerfile`): `tccli` via `uv tool install --no-cache` + `uacme` (from detected backports suite) + `jq` + quoted `uacme-hook.sh` (`bash`). Single `latest` tag on `lrwx/uv-nvm:runtime`, drops to `USER rt` (`1000:1000`) with writable `/opt/uv`, `/home/rt/.tccli`, and `/etc/ssl/uacme`. Cache-busts via `TCCLI_VERSION`, `UACME_REV`.
- **Naming**: Declare image bases with full words (`develop`, `runtime`); shorthand tags (`dev`, `rt`) are convenience aliases only.

## CI & Branch Flow

- **Promotion**: `wip/*` → `feat/*` → `rc/*` → `master` (enforced by `.github/workflows/branch-flow.yml` and active GitHub Rulesets on `master`, `rc/*`, and `feat/*`). `branch-flow.yml` additionally permits `dependabot/github_actions/*` → `master` only when `github.actor == 'dependabot[bot]'`.
- **Build, smoke tests & push**: Image workflows run `on.push` for `master` and `rc/*` (plus `pull_request` and `workflow_dispatch`), run a pre-push `linux/amd64` `load: true` build + `./tests/run.sh` smoke test gate (`cache-from` only, never overwriting the multi-arch cache), and push multi-arch images to Docker Hub only on non-PR runs of `master`.
- **Actions pinning & Dependabot**: External Actions are pinned to 40-char commit SHAs with version comments and updated weekly (grouped, 3-day cooldown) via `.github/dependabot.yml`. `docker/login-action` is skipped on Dependabot and fork PRs (without referencing `secrets.*` in `if:`).
- **Release tracking**: `.github/workflows/release-tracker.yml` runs every 6h (`17 */6 * * *`), diffs upstream digests/versions against `versions.json` on the rolling `versions` GitHub Release, invokes reusable workflows in DAG order (`debian` → `java` / `uv-nvm` → `tccli`), saves only successful flavours back, and keeps scheduled workflows active with `gh workflow enable`.
- **Workflow notes**: Inside reusable `workflow_call` jobs, `github.event_name` inherits the caller's event—matrix `plan` jobs must inspect `inputs.flavour` directly. Pass `major: lts` (not a numeric major) when updating floating Java tags.
