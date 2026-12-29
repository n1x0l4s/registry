#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"

test_common_os "${IMAGE}" rt 1000 1000 0

assert_contains "tccli is installed under /opt/uv/bin" "$(drun "${IMAGE}" sh -c 'command -v tccli')" "/opt/uv/bin/"
assert_cmd "tccli --version succeeds" drun "${IMAGE}" tccli --version
assert_contains "uacme --version prints version" "$(drun "${IMAGE}" sh -c 'uacme --version 2>&1 || true')" "uacme: version "
assert_cmd "jq --version succeeds" drun "${IMAGE}" jq --version
assert_cmd "node -v succeeds" drun "${IMAGE}" node -v
assert_cmd "uv --version succeeds" drun "${IMAGE}" uv --version

assert_cmd "uacme-hook.sh is executable" drun "${IMAGE}" test -x /usr/local/bin/uacme-hook.sh
assert_cmd "uacme-hook.sh passes bash -n" drun "${IMAGE}" bash -n /usr/local/bin/uacme-hook.sh
assert_cmd "uacme-hook.sh preserved runtime vars" drun "${IMAGE}" grep -q 'local domain="\$1"' /usr/local/bin/uacme-hook.sh

hook_out="$(drun "${IMAGE}" sh -c 'out="$(/usr/local/bin/uacme-hook.sh 2>&1)"; rc=$?; printf "%d|%s" "${rc}" "${out}"')"
assert_contains "uacme-hook.sh exits 1 on no args" "${hook_out}" "1|"
assert_contains "uacme-hook.sh prints Usage on no args" "${hook_out}" "Usage:"

assert_cmd "/opt/uv is writable by rt" drun "${IMAGE}" sh -c 'touch /opt/uv/.smoke && rm /opt/uv/.smoke'
assert_cmd "/home/rt is writable by rt" drun "${IMAGE}" sh -c 'touch /home/rt/.smoke && rm /home/rt/.smoke'
assert_cmd "/home/rt/.tccli is writable by rt" drun "${IMAGE}" sh -c 'touch /home/rt/.tccli/.smoke && rm /home/rt/.tccli/.smoke'
assert_cmd "/etc/ssl/uacme is writable by rt" drun "${IMAGE}" sh -c 'touch /etc/ssl/uacme/.smoke && rm /etc/ssl/uacme/.smoke'
