#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
FLAVOUR="${2:-stable}"

case "${FLAVOUR}" in
    stable)
        test_common_os "${IMAGE}" root 0 0 0
        ;;
    lts)
        test_common_os "${IMAGE}" root 0 0 0
        ;;
    runtime|rt)
        test_common_os "${IMAGE}" rt 1000 1000 0
        ;;
    *)
        fail "Unknown uv-nvm flavour '${FLAVOUR}'"
        return 0 2>/dev/null || exit 1
        ;;
esac

assert_eq "node executes JS" "$(drun "${IMAGE}" node -e 'console.log(2+2)')" "4"
assert_cmd "npm -v succeeds" drun "${IMAGE}" npm -v
assert_cmd "pnpm -v succeeds" drun "${IMAGE}" pnpm -v
assert_cmd "yarn -v succeeds" drun "${IMAGE}" yarn -v
assert_cmd "uv --version succeeds" drun "${IMAGE}" uv --version
assert_eq "python3 executes code" "$(drun "${IMAGE}" python3 -c 'print(2+2)')" "4"
assert_cmd "nvm loads in login bash shell" drun "${IMAGE}" bash -lc 'type nvm >/dev/null 2>&1'

case "${FLAVOUR}" in
    lts)
        assert_eq "lts python3 is system /usr/bin/python3" "$(drun "${IMAGE}" sh -c 'command -v python3')" "/usr/bin/python3"
        assert_cmd "uv configured with only-system python preference" drun "${IMAGE}" grep -q 'only-system' /etc/uv/uv.toml
        ;;
    stable)
        assert_contains "stable python3 is under /opt/uv/" "$(drun "${IMAGE}" sh -c 'command -v python3')" "/opt/uv/"
        ;;
    runtime|rt)
        assert_contains "runtime python3 is under /opt/uv/" "$(drun "${IMAGE}" sh -c 'command -v python3')" "/opt/uv/"
        assert_cmd "/opt/nvm is writable by rt" drun "${IMAGE}" sh -c 'touch /opt/nvm/.smoke && rm /opt/nvm/.smoke'
        assert_cmd "/opt/uv is writable by rt" drun "${IMAGE}" sh -c 'touch /opt/uv/.smoke && rm /opt/uv/.smoke'
        assert_cmd "/home/rt is writable by rt" drun "${IMAGE}" sh -c 'touch /home/rt/.smoke && rm /home/rt/.smoke'
        ;;
esac
