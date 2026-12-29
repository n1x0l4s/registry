ARG BASE_TAG="develop" MAJOR="25" TEMURIN_TAG="jdk"
# Stage 1: Builder stage using official Eclipse Temurin image
FROM eclipse-temurin:${MAJOR}-${TEMURIN_TAG} AS builder

ARG JLINK_ARGS="--strip-debug --no-man-pages --no-header-files --compress 2"
ARG FLAVOUR="jdk" JAVA_MODULES="java.base"
RUN <<-EOF
set -eu
mkdir -p /opt/java
if [ "${FLAVOUR}" = "jdk" ] || [ ! -x "${JAVA_HOME}/bin/jlink" ]; then
    echo "FLAVOUR=${FLAVOUR}: Copying Java runtime from ${JAVA_HOME}..."
    cp -a "${JAVA_HOME}" /opt/java/home
else
    echo "FLAVOUR=jre: Building custom minimal JRE via jlink..."
    ${JAVA_HOME}/bin/jlink --add-modules "${JAVA_MODULES}" ${JLINK_ARGS} --output /opt/java/home
fi
EOF

# Stage 2: Final runtime strictly built on lrwx/debian base image
FROM lrwx/debian:${BASE_TAG} AS final

COPY --from=builder /opt/java/home /opt/java/home

ENV JAVA_HOME="/opt/java/home"
ENV PATH="${JAVA_HOME}/bin:${PATH}"

ARG RUN_USER="root"
RUN <<-EOF
set -eu
if [ "${RUN_USER}" != "root" ]; then
    groupadd -g 1000 "${RUN_USER}"
    useradd -u 1000 -g "${RUN_USER}" -m -s /bin/bash "${RUN_USER}"
    chown -R "${RUN_USER}:${RUN_USER}" "${JAVA_HOME}"
fi
EOF

USER ${RUN_USER}
