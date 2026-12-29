# Container Image Registry

Multi-architecture (`linux/amd64`, `linux/arm64`) OCI container images published to Docker Hub under `lrwx/*`.

| Image | Flavour | Base | Tags |
| --- | --- | --- | --- |
| `lrwx/debian` | `stable` *(default)* | `debian:stable-backports` | `latest`, `stable`, `runtime`, `rt` |
| `lrwx/debian` | `develop` | `debian:testing-backports` | `develop`, `dev`, `testing` |
| `lrwx/debian` | `sid` | `debian:unstable` | `sid`, `unstable` |
| `lrwx/debian` | `baremin` *(manual)* | `debian:stable-backports` | `baremin` |
| `lrwx/java` | `jdk` *(default)* | `lrwx/debian:develop` | `latest`, `jdk`, `develop`, `dev`, `jdk-lts`, `dev-lts`, `jdk-<major>`, `dev-<major>` |
| `lrwx/java` | `jre` | `lrwx/debian:runtime` | `jre`, `runtime`, `rt`, `jre-lts`, `rt-lts`, `jre-<major>`, `rt-<major>` |
| `lrwx/uv-nvm` | `stable` *(default)* | `lrwx/debian:develop` | `latest`, `stable` (CPython stable via `uv`, Node latest stable) |
| `lrwx/uv-nvm` | `lts` | `lrwx/debian:develop` | `lts` (CPython via Debian APT, Node LTS) |
| `lrwx/uv-nvm` | `runtime` | `lrwx/debian:runtime` | `runtime`, `rt` (CPython stable via `uv`, Node latest stable) |
| `lrwx/tccli` | single | `lrwx/uv-nvm:runtime` | `latest` |

Runtime images (`lrwx/java:jre`, `lrwx/uv-nvm:runtime`, `lrwx/tccli`) run as non-root user `rt` (`1000:1000`); smoke tests live in `tests/`.
Upstream releases are tracked every 6 hours by `release-tracker.yml` via `versions.json` on the rolling `versions` GitHub Release.

## License

This project is licensed under the **GNU Affero General Public License v3.0** (AGPL-3.0). See [LICENSE.md](LICENSE.md) for details.
