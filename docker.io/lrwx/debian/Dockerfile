ARG RELEASE=stable-backports
FROM debian:${RELEASE} AS base

ARG TZ
ENV LANG="C.UTF-8" LC_ALL="C.UTF-8" TZ="${TZ}"
RUN <<-EOF
set -eu
if [ -r "/usr/share/zoneinfo/${TZ}" ]; then
    echo "${TZ}" > /etc/timezone
    ln -sf "/usr/share/zoneinfo/${TZ}" /etc/localtime
fi
EOF

COPY <<-EOF /etc/apt/apt.conf.d/00-oci
Acquire::Check-Valid-Until "false";
Acquire::Languages "none";
Acquire::PDiffs "false";
APT::Get::Assume-Yes "true";
APT::Get::AutomaticRemove "true";
APT::Install-Recommends "false";
APT::Install-Suggests "false";
quiet "1";
EOF

ARG DEBIAN_FRONTEND=noninteractive APT_MIRROR EXTRA_PKG UPSTREAM_REV
RUN <<-EOF
set -eu
: "${UPSTREAM_REV:-}"
COMP="main contrib non-free non-free-firmware"
APT_FILES=""
for f in /etc/apt/sources.list /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources; do
    [ -s "${f}" ] && APT_FILES="${APT_FILES} ${f}"
done
if [ -n "${APT_MIRROR:-}" ]; then
    sed -i "s|deb.debian.org|${APT_MIRROR}|g" ${APT_FILES}
fi
apt-get update; apt-get install ca-certificates
sed -i "s|http://|https://|g;s| main\$| ${COMP}|g" ${APT_FILES}
apt-get update
[ -n "${EXTRA_PKG:-}" ] && apt-get install ${EXTRA_PKG}
apt-get full-upgrade; apt-get clean; rm -rf /var/lib/apt/lists/*
EOF

COPY <<'EOF' /etc/profile.d/ps1.sh
case "$-" in
    *i*) ;;
    *) return 0 2>/dev/null || exit 0 ;;
esac
_ps1_user="$(id -un 2>/dev/null || printf '%s' "${USER:-$(id -u 2>/dev/null || printf 'unknown')}")"
_ps1_host="$(uname -n 2>/dev/null || printf 'localhost')"
_ps1_host="${_ps1_host%%.*}"
if [ "$(id -u 2>/dev/null || printf '1')" -eq 0 ]; then
    _ps1_sym='#'
else
    _ps1_sym='$'
fi
PS1="[${_ps1_user}@\${CONTAINER_NAME:-${_ps1_host}}] \$? ${_ps1_sym} "
export PS1
unset _ps1_user _ps1_host _ps1_sym
EOF

RUN <<-EOF
set -eu
for rc in /root/.bashrc /etc/skel/.bashrc; do
    if [ -f "${rc}" ] && ! grep -q '/etc/profile.d/ps1.sh' "${rc}"; then
        printf '\n[ -r /etc/profile.d/ps1.sh ] && . /etc/profile.d/ps1.sh\n' >> "${rc}"
    fi
done
EOF
