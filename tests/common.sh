#!/usr/bin/env bash
set -euo pipefail

PASS_COUNT=0
FAIL_COUNT=0
SKIP_COUNT=0

pass() {
    PASS_COUNT=$((PASS_COUNT + 1))
    printf 'PASS: %s\n' "$*"
}

fail() {
    FAIL_COUNT=$((FAIL_COUNT + 1))
    printf 'FAIL: %s\n' "$*" >&2
}

skip() {
    SKIP_COUNT=$((SKIP_COUNT + 1))
    printf 'SKIP: %s\n' "$*"
}

drun() {
    docker run --rm "$@"
}

assert_eq() {
    local desc="$1" actual="$2" expected="$3"
    if [ "${actual}" = "${expected}" ]; then
        pass "${desc}"
    else
        fail "${desc} (expected='${expected}', actual='${actual}')"
    fi
}

assert_contains() {
    local desc="$1" haystack="$2" needle="$3"
    if printf '%s' "${haystack}" | grep -qF -- "${needle}"; then
        pass "${desc}"
    else
        fail "${desc} (missing '${needle}' in '${haystack}')"
    fi
}

assert_regex() {
    local desc="$1" actual="$2" pattern="$3"
    if printf '%s' "${actual}" | grep -qE -- "${pattern}"; then
        pass "${desc}"
    else
        fail "${desc} (value='${actual}' did not match /${pattern}/)"
    fi
}

assert_cmd() {
    local desc="$1"
    shift
    local out
    if out="$("$@" 2>&1)"; then
        pass "${desc}"
    else
        fail "${desc} (output='${out}')"
    fi
}

print_summary() {
    printf '\nSummary: %d passed, %d failed, %d skipped\n' "${PASS_COUNT}" "${FAIL_COUNT}" "${SKIP_COUNT}"
    [ "${FAIL_COUNT}" -eq 0 ]
}

test_common_os() {
    local image="$1" expected_user="$2" expected_uid="$3" expected_gid="$4" require_ps1="${5:-0}"
    local sym='$'
    if [ "${expected_uid}" -eq 0 ]; then
        sym='#'
    fi

    assert_eq "user name is ${expected_user}" "$(drun "${image}" id -un)" "${expected_user}"
    assert_eq "uid is ${expected_uid}" "$(drun "${image}" id -u)" "${expected_uid}"
    assert_eq "gid is ${expected_gid}" "$(drun "${image}" id -g)" "${expected_gid}"

    local locales
    locales="$(drun "${image}" sh -c 'printf "%s|%s" "${LANG:-}" "${LC_ALL:-}"')"
    assert_eq "LANG and LC_ALL are C.UTF-8" "${locales}" "C.UTF-8|C.UTF-8"

    assert_cmd "/etc/apt/apt.conf.d/00-oci exists" drun "${image}" test -s /etc/apt/apt.conf.d/00-oci

    assert_cmd "APT sources use HTTPS and full components" drun "${image}" sh -eu -c '
        found=0
        for f in /etc/apt/sources.list /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources; do
            [ -s "${f}" ] || continue
            found=1
            if grep -qE "^[[:space:]]*(deb|URIs:)[[:space:]].*http://" "${f}"; then
                echo "Found plain http:// in ${f}" >&2
                exit 1
            fi
            for comp in main contrib non-free non-free-firmware; do
                if ! grep -qE "(^|[[:space:]])${comp}([[:space:]]|\$)" "${f}"; then
                    echo "Missing component ${comp} in ${f}" >&2
                    exit 1
                fi
            done
        done
        [ "${found}" -eq 1 ] || { echo "No APT source files found" >&2; exit 1; }
    '

    if drun "${image}" test -r /etc/profile.d/ps1.sh; then
        local ps1_i ps1_il ps1_sh escaped_sym
        ps1_i="$(drun -e CONTAINER_NAME=testbox "${image}" bash -ic 'printf "%s" "${PS1@P}"' 2>/dev/null || true)"
        assert_eq "bash -ic PS1 renders CONTAINER_NAME and exit 0" "${ps1_i}" "[${expected_user}@testbox] 0 ${sym} "

        ps1_il="$(drun -e CONTAINER_NAME=testbox "${image}" bash -ilc '(exit 42); printf "%s" "${PS1@P}"' 2>/dev/null || true)"
        assert_eq "bash -ilc PS1 renders exit code 42" "${ps1_il}" "[${expected_user}@testbox] 42 ${sym} "

        ps1_sh="$(drun "${image}" sh -ilc 'printf "%s" "${PS1}"' 2>/dev/null || true)"
        escaped_sym="${sym}"
        [ "${sym}" = '$' ] && escaped_sym='\$'
        assert_regex "sh -ilc PS1 is POSIX-compatible" "${ps1_sh}" "^\\[${expected_user}@\\\$\\{CONTAINER_NAME:-[^}]+\\}\\] \\\$\\? ${escaped_sym} $"
    elif [ "${require_ps1}" = "1" ]; then
        fail "/etc/profile.d/ps1.sh missing in ${image}"
    else
        skip "/etc/profile.d/ps1.sh not present in upstream base image yet"
    fi
}
