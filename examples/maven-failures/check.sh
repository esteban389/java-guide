#!/usr/bin/env bash
# Break a copy of the project in each way that the chapter shows, and check the
# message that Maven prints.
set -euo pipefail
cd "$(dirname "$0")"
unset CLASSPATH

if ! command -v mvn >/dev/null 2>&1; then
  echo "This example needs Maven (the mvn command)." >&2
  exit 1
fi

# This script looks for the English messages.
export MAVEN_OPTS="${MAVEN_OPTS:-} -Duser.language=en -Duser.country=US"

# All the changes happen in a copy, so your files stay as they are.
rm -rf target
work=target/check
mkdir -p "$work"
cp -R pom.xml src broken "$work"
cd "$work"
cp pom.xml good-pom.xml

# Maven must fail, and its output must contain each message.
# Arguments: the messages, then "--", then the arguments for mvn.
fails() {
  local messages=() message output
  while [[ "$1" != "--" ]]; do
    messages+=("$1")
    shift
  done
  shift
  if output=$(mvn -B "$@" 2>&1); then
    echo "This command must fail: mvn $*" >&2
    exit 1
  fi
  for message in "${messages[@]}"; do
    if [[ "$output" != *"$message"* ]]; then
      printf 'No "%s" in the output of: mvn %s\n%s\n' \
        "$message" "$*" "$output" >&2
      exit 1
    fi
  done
}

# The output must contain the message, and Maven must succeed.
succeeds() {
  local message="$1" output
  shift
  if ! output=$(mvn -B "$@" 2>&1); then
    printf 'This command must succeed: mvn %s\n%s\n' "$*" "$output" >&2
    exit 1
  fi
  if [[ "$output" != *"$message"* ]]; then
    printf 'No "%s" in the output of: mvn %s\n%s\n' \
      "$message" "$*" "$output" >&2
    exit 1
  fi
}

succeeds "BUILD SUCCESS" clean package
[[ -f target/greet-1.0.jar ]]

# A compile error: one semicolon is missing.
greeting=src/main/java/guide/text/Greeting.java
cp "$greeting" Greeting.good
sed 's/formatted(name);/formatted(name)/' Greeting.good > "$greeting"
fails "COMPILATION ERROR" "Greeting.java:[10,42] ';' expected" \
  "maven-compiler-plugin" "Compilation failure" -- package
fails "LifecycleExecutionException" -- -e package
cp Greeting.good "$greeting"

# -X shows the arguments that Maven gives to the compiler.
succeeds "--release 25" -X clean package
succeeds "Command line options:" -X clean package

# The wrong directory, and a wrong phase name.
(cd src && fails "there is no POM in this directory" \
  "MissingProjectException" -- package)
fails 'Unknown lifecycle phase "pakage"' -- pakage

# A broken pom.xml.
cp broken/pom-syntax.xml pom.xml
fails "[FATAL] Non-parseable POM" "line 6, column 24" -- package
cp good-pom.xml pom.xml

# A release that the JDK cannot make. Without clean, Maven does not compile
# again and does not see the problem.
succeeds "BUILD SUCCESS" clean package
cp broken/pom-release.xml pom.xml
succeeds "Nothing to compile" package
fails "release version 99 not supported" -- clean package
cp good-pom.xml pom.xml

# A dependency with a wrong name. The first message can also be the second one,
# when an earlier run left the failure in the local repository.
cp broken/pom-dependency.xml pom.xml
fails "Could not resolve dependencies" \
  "org.apache.commons:commons-lang:jar:3.22.0" -- package
second=$(mvn -B package 2>&1) && {
  echo "The build with the wrong dependency must fail" >&2
  exit 1
}
# Without a network, or with -o, Maven prints a different message.
if [[ "$second" != *"during a previous attempt"* &&
      "$second" != *"Could not transfer artifact"* &&
      "$second" != *"in offline mode"* ]]; then
  printf 'Wrong second error:\n%s\n' "$second" >&2
  exit 1
fi
# -U makes Maven ask again. Without a network, the question cannot reach Central.
third=$(mvn -B -U package 2>&1) && {
  echo "The build with the wrong dependency must fail" >&2
  exit 1
}
if [[ "$third" != *"Could not find artifact org.apache.commons:commons-lang:jar:3.22.0"* &&
      "$third" != *"Could not transfer artifact org.apache.commons:commons-lang:"* ]]; then
  printf 'Wrong error with -U:\n%s\n' "$third" >&2
  exit 1
fi
cp good-pom.xml pom.xml

# Offline, with an empty local repository.
fails "in offline mode" "has not been downloaded from it before" \
  -- -o -Dmaven.repo.local=target/empty-repo package
