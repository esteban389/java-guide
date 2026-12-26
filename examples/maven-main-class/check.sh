#!/usr/bin/env bash
# Run the steps of the page one by one, then check the failure and the fix.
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

rm -rf target

# compile stops before the JAR.
mvn -B -q compile
[[ -f target/classes/guide/app/Main.class ]] || fail "compile made no class file"
[[ -f target/classes/guide/text/greeting.txt ]] || fail "compile did not copy the resource"
[[ ! -e target/greet-1.0.jar ]] || fail "compile made a JAR"

mvn -B -q test
mvn -B -q package
diff <(java -jar target/greet-1.0.jar Ada) expected.txt

mvn -B -q clean
[[ ! -e target ]] || fail "clean did not delete target/"

# Without the plugin settings, the JAR has no main class.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R src "$work/src"
sed '/<build>/,/<\/build>/d' pom.xml > "$work/pom.xml"
(cd "$work" && mvn -B -q package)
if output=$(cd "$work" && java -jar target/greet-1.0.jar Ada 2>&1); then
  fail "java -jar must fail without a main class"
fi
[[ "$output" == *"no main manifest attribute, in target/greet-1.0.jar"* ]] ||
  fail "wrong error from java -jar: $output"

mvn -B -q clean package
diff <(java -jar target/greet-1.0.jar Ada) expected.txt

# This script does not run "mvn install", which writes to your ~/.m2 directory.
