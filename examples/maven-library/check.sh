#!/usr/bin/env bash
# Reproduce each step and each failure of the page.
set -euo pipefail
cd "$(dirname "$0")"
unset CLASSPATH

fail() {
  echo "check failed: $1" >&2
  exit 1
}

command -v mvn >/dev/null || fail "mvn is not installed"

# This script looks for English messages. Set the language for Maven and java.
export MAVEN_OPTS="${MAVEN_OPTS:-} -Duser.language=en"
java() { command java -Duser.language=en "$@"; }

# Usage: expect_failure "message" command...
expect_failure() {
  local message="$1" output
  shift
  if output=$("$@" 2>&1); then
    fail "this command must fail: $*"
  fi
  case "$output" in
    *"$message"*) ;;
    *) printf '%s\n' "$output" >&2
       fail "expected this message: $message" ;;
  esac
}

# Usage: expect_output "text" command...
expect_output() {
  local text="$1" output
  shift
  output=$("$@") || { printf '%s\n' "$output" >&2; fail "command failed: $*"; }
  case "$output" in
    *"$text"*) ;;
    *) printf '%s\n' "$output" >&2
       fail "expected this text: $text" ;;
  esac
}

# The page types "dependency:tree". The long name fixes the plugin version, so
# that this script also works offline.
dependency=org.apache.maven.plugins:maven-dependency-plugin:3.11.0
with_libraries="target/greet-1.0.jar:target/dependency/*"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Step 1: the code uses Commons Lang, but the POM does not list it.
cp -R src "$work/src"
cp one-library/Greeting.java "$work/src/main/java/guide/text/Greeting.java"
sed '/<dependencies>/,/<\/dependencies>/d' one-library/pom.xml > "$work/pom.xml"
cd "$work"
expect_failure "package org.apache.commons.lang3 does not exist" mvn -B compile
cd "$OLDPWD"

# Step 2: with the dependency, the build works. java -jar does not find it.
cp one-library/pom.xml "$work/pom.xml"
cd "$work"
mvn -B -q clean package "$dependency:copy-dependencies"
expect_failure "java.lang.NoClassDefFoundError: org/apache/commons/lang3/StringUtils" \
  java -jar target/greet-1.0.jar ada
diff <(java -cp target/greet-1.0.jar:target/dependency/commons-lang3-3.22.0.jar \
  guide.app.Main ada) "$OLDPWD/expected.txt"
cd "$OLDPWD"

# Step 3: two libraries. The project in this directory.
rm -rf target
mvn -B -q package "$dependency:copy-dependencies"
diff <(java -cp "$with_libraries" guide.app.Main ada) expected.txt
diff <(java -cp "$with_libraries" guide.app.Main '<ada>') <(echo 'Hello, &lt;ada&gt;.')
expect_output "commons-lang3:jar:3.20.0:compile - omitted for conflict with 3.22.0" \
  mvn -B "$dependency:tree" -Dverbose

# Step 4: an old version of Commons Lang in the POM.
rm -rf "$work/src" "$work/target"
cp -R src "$work/src"
cp old-version/pom.xml "$work/pom.xml"
cd "$work"
mvn -B -q package "$dependency:copy-dependencies"
expect_failure "java.lang.NoSuchMethodError: 'org.apache.commons.lang3.Range org.apache.commons.lang3.Range.of(" \
  java -cp "$with_libraries" guide.app.Main ada
expect_output "omitted for conflict with 3.12.0" mvn -B "$dependency:tree" -Dverbose
