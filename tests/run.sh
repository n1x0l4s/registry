#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
    echo "Usage: $0 <debian|java|uv-nvm|tccli> <image-ref> [flavour]" >&2
    exit 1
fi

IMAGE_TYPE="$1"
IMAGE_REF="$2"
FLAVOUR="${3:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=tests/common.sh
. "${SCRIPT_DIR}/common.sh"

TEST_SCRIPT="${SCRIPT_DIR}/${IMAGE_TYPE}.sh"
case "${IMAGE_TYPE}" in
    debian|java|uv-nvm|tccli) ;;
    *)
        echo "ERR: Unknown image type '${IMAGE_TYPE}'" >&2
        exit 1
        ;;
esac

if [ ! -f "${TEST_SCRIPT}" ]; then
    echo "ERR: Missing test script '${TEST_SCRIPT}'" >&2
    exit 1
fi

printf '=== Smoke testing %s (%s%s) ===\n' "${IMAGE_TYPE}" "${IMAGE_REF}" "${FLAVOUR:+, flavour=${FLAVOUR}}"
# shellcheck source=/dev/null
. "${TEST_SCRIPT}" "${IMAGE_REF}" "${FLAVOUR}"
print_summary
