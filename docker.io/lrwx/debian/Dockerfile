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
