#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
FLAVOUR="${2:-jdk}"

case "${FLAVOUR}" in
    jdk|develop|dev)
        test_common_os "${IMAGE}" root 0 0 0
        assert_eq "JAVA_HOME is /opt/java/home" "$(drun "${IMAGE}" sh -c 'printf "%s" "${JAVA_HOME}"')" "/opt/java/home"
        assert_cmd "java -version succeeds" drun "${IMAGE}" java -version
        assert_cmd "javac -version succeeds" drun "${IMAGE}" javac -version
        assert_eq "javac compiles and runs Hello.java" \
            "$(drun "${IMAGE}" sh -eu -c '
                dir="$(mktemp -d)"
                trap "rm -rf \"${dir}\"" EXIT
                printf "public class Hello { public static void main(String[] args) { System.out.print(\"hello-java\"); } }\n" > "${dir}/Hello.java"
                javac "${dir}/Hello.java"
                java -cp "${dir}" Hello
            ')" \
            "hello-java"
        ;;
    jre|runtime|rt)
        test_common_os "${IMAGE}" rt 1000 1000 0
        assert_eq "JAVA_HOME is /opt/java/home" "$(drun "${IMAGE}" sh -c 'printf "%s" "${JAVA_HOME}"')" "/opt/java/home"
        assert_cmd "java -version succeeds" drun "${IMAGE}" java -version
        assert_cmd "javac is absent in jre image" drun "${IMAGE}" sh -c '! command -v javac >/dev/null 2>&1'
        assert_cmd "/home/rt is writable by rt" drun "${IMAGE}" sh -c 'touch /home/rt/.smoke && rm /home/rt/.smoke'
        assert_cmd "java -XshowSettings:vm -version succeeds as rt" drun "${IMAGE}" java -XshowSettings:vm -version
        ;;
    *)
        fail "Unknown java flavour '${FLAVOUR}'"
        ;;
esac
