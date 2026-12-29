#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
FLAVOUR="${2:-stable}"

test_common_os "${IMAGE}" root 0 0 1

assert_cmd "ca-certificates bundle exists" drun "${IMAGE}" test -s /etc/ssl/certs/ca-certificates.crt
assert_cmd "apt-get is runnable" drun "${IMAGE}" apt-get --version

case "${FLAVOUR}" in
    stable|runtime|rt)
        assert_cmd "runtime packages installed (nvi, file, ip, curl)" \
            drun "${IMAGE}" sh -c 'for cmd in nvi file ip curl; do command -v "${cmd}" >/dev/null || { echo "missing: ${cmd}"; exit 1; }; done'
        ;;
    develop|dev|testing|sid|unstable)
        assert_cmd "develop packages installed (git, yq, nvim, file, ip, curl, nmap, gcc, pkg-config)" \
            drun "${IMAGE}" sh -c 'for cmd in git yq nvim file ip curl nmap gcc pkg-config; do command -v "${cmd}" >/dev/null || { echo "missing: ${cmd}"; exit 1; }; done'
        ;;
    baremin)
        pass "baremin flavour skips extra package checks"
        ;;
    *)
        fail "Unknown debian flavour '${FLAVOUR}'"
        ;;
esac
