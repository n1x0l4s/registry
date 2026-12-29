ARG BASE_TAG="develop"
FROM lrwx/debian:${BASE_TAG}

ENV NVM_DIR=/opt/nvm
ENV UV_INSTALL_DIR=/opt/uv
ENV UV_NO_MODIFY_PATH=1 UV_PYTHON_INSTALL_BIN=1 \
    UV_TOOL_DIR="${UV_INSTALL_DIR}/tools" \
    UV_TOOL_BIN_DIR="${UV_INSTALL_DIR}/bin" \
    UV_PYTHON_INSTALL_DIR="${UV_INSTALL_DIR}/python" \
    UV_PYTHON_BIN_DIR="${UV_INSTALL_DIR}/bin"
ENV PATH="${NVM_DIR}/current/bin:${UV_TOOL_BIN_DIR}:${UV_INSTALL_DIR}:${PATH}"

COPY <<-EOF /etc/profile.d/nvm.sh
{
if [ -s "${NVM_DIR}/nvm.sh" ]; then . "${NVM_DIR}/nvm.sh"; fi
if [ -n "\${BASH_VERSION:-}" ] && [ -s "${NVM_DIR}/bash_completion" ]; then . "${NVM_DIR}/bash_completion"; fi
} >/dev/null 2>&1
EOF

ARG DEBIAN_FRONTEND=noninteractive
ARG NVM_VERSION="" NODE_VERSION="node"
RUN <<-EOF
set -eu
apt-get update
apt-get install libatomic1
apt-get clean
rm -rf /var/lib/apt/lists/*
mkdir -p "${NVM_DIR}"
NVM_TAG="${NVM_VERSION}"
if [ -z "${NVM_TAG}" ]; then
    NVM_TAG="$(basename "$(curl -LsSo /dev/null -w '%{url_effective}' https://github.com/nvm-sh/nvm/releases/latest)")"
fi
[ -n "${NVM_TAG}" ] && [ "${NVM_TAG}" != "latest" ]
curl -LsSf "https://github.com/nvm-sh/nvm/archive/refs/tags/${NVM_TAG}.tar.gz" | tar -xz --strip-components=1 -C "${NVM_DIR}"
NODE_VERSION="${NODE_VERSION}" bash -c '
. "${NVM_DIR}/nvm.sh"
nvm install --latest-npm --no-progress --default "${NODE_VERSION}" || exit 1
set -eu
ln -sfn "$(dirname "$(dirname "$(command -v node)")")" "${NVM_DIR}/current"
npm install --global --allow-scripts=pnpm,yarn pnpm yarn
'
EOF

ARG PYTHON_SOURCE="uv" UV_VERSION="" PYTHON_VERSION="cpython"
RUN <<-EOF
set -eu
if [ -n "${UV_VERSION}" ]; then
    curl -LsSf "https://astral.sh/uv/${UV_VERSION}/install.sh" | bash
else
    curl -LsSf "https://astral.sh/uv/install.sh" | bash
fi
if [ "${PYTHON_SOURCE}" = "apt" ]; then
    apt-get update
    apt-get install python3
    apt-get clean
    rm -rf /var/lib/apt/lists/*
    mkdir -p /etc/uv
    printf 'python-preference = "only-system"\n' > /etc/uv/uv.toml
else
    if [ -n "${PYTHON_VERSION}" ] && [ "${PYTHON_VERSION}" != "cpython" ]; then
        uv python install --no-progress --default "cpython@${PYTHON_VERSION}"
    else
        uv python install --upgrade --no-progress --default cpython
    fi
    uv cache clean
fi
EOF

ARG RUN_USER="root"
RUN <<-EOF
set -eu
if [ "${RUN_USER}" != "root" ]; then
    groupadd -g 1000 "${RUN_USER}"
    useradd -u 1000 -g "${RUN_USER}" -m -s /bin/bash "${RUN_USER}"
    chown -R "${RUN_USER}:${RUN_USER}" "${NVM_DIR}" "${UV_INSTALL_DIR}"
fi
EOF

USER ${RUN_USER}
