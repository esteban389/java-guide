#!/usr/bin/env bash
# Run the commands that the chapter shows, and check the results.
set -euo pipefail
cd "$(dirname "$0")"
unset CLASSPATH

# This script looks for the English messages.
export MAVEN_OPTS="${MAVEN_OPTS:-} -Duser.language=en"
java() { command java -Duser.language=en "$@"; }
javap() { command javap -J-Duser.language=en "$@"; }

fail() {
  echo "check failed: $1" >&2
  exit 1
}

command -v mvn > /dev/null || fail "mvn is not installed (see the chapter Your First Maven Build)"

# The output of the command must contain the text.
contains() {
  case "$1" in
    *"$2"*) ;;
    *) printf '%s\n' "$1" >&2
       fail "expected this text: $2" ;;
  esac
}

# The class files in the JAR of greet-text must have this major version.
major_is() {
  local output
  output=$(javap -v -cp greet-text/target/greet-text-1.0.jar guide.text.Greeting)
  contains "$output" "major version: $1"
}

run_program() {
  diff <(java -cp greet-app/target/greet-app-1.0.jar:greet-text/target/greet-text-1.0.jar \
    guide.app.Main Ada) <(echo 'Hello, Ada.')
}

# The program is the one from Building with the JDK, without changes.
old=../building-with-the-jdk
diff greet-app/src/main/java/guide/app/Main.java "$old/src/guide/app/Main.java"
diff greet-text/src/main/java/guide/text/Greeting.java "$old/src/guide/text/Greeting.java"
diff greet-text/src/main/resources/guide/text/greeting.txt "$old/resources/guide/text/greeting.txt"

# The settings file of the wrapper, which the chapter shows.
grep -q '^distributionUrl=.*apache-maven-3\.10\.3-bin\.zip' \
  .mvn/wrapper/maven-wrapper.properties || fail "wrong wrapper version"

# The full build.
output=$(mvn -B clean package) || { printf '%s\n' "$output" >&2; fail "mvn clean package"; }
contains "$output" "Reactor Build Order:"
contains "$output" "Reactor Summary for greet 1.0:"
# greet-text is the second project of the build, before greet-app.
contains "$(printf '%s\n' "$output" | tr -s ' ')" "Building greet-text 1.0 [2/3]"
contains "$output" "jar:3.5.0:jar (default-jar) @ greet-app"
run_program
major_is 69

# The profile.
mvn -B -q clean package -Pjava21
major_is 65
run_program

# A profile name with a mistake gives a warning, not a failure.
output=$(mvn -B clean package -Pjava22)
contains "$output" 'The requested profile "java22" could not be activated because it does not exist.'
major_is 69

# One module without the module that it needs. The failure does not occur if
# an earlier "mvn install" put greet-text into your local repository.
repository=$(mvn -B help:evaluate -Dexpression=settings.localRepository -q -DforceStdout)
if [[ -f "$repository/com/example/greet-text/1.0/greet-text-1.0.jar" ]]; then
  echo "note: greet-text is in your local repository, so one failure is not checked" >&2
else
  if output=$(mvn -B clean package -pl greet-app); then
    fail "mvn package -pl greet-app must fail"
  fi
  contains "$output" "Could not resolve dependencies for project com.example:greet-app:jar:1.0"
  contains "$output" "com.example:greet-text:jar:1.0"
fi
mvn -B -q clean package -pl greet-app -am
run_program

# The commands that inspect a project.
value=$(mvn -B help:evaluate -Dexpression=maven.compiler.release -q -DforceStdout)
[[ "$value" == 25 ]] || fail "the release is $value, not 25"
value=$(mvn -B help:evaluate -Dexpression=maven.compiler.release -q -DforceStdout -Pjava21)
[[ "$value" == 21 ]] || fail "the release with java21 is $value, not 21"

mvn -B -q help:effective-pom -pl greet-app -Doutput=target/effective-pom.xml
effective=$(tr -d ' \n' < greet-app/target/effective-pom.xml)
contains "$effective" "<artifactId>greet-text</artifactId><version>1.0</version><scope>compile</scope>"

contains "$(mvn -B help:all-profiles)" "Profile Id: java21 (Active: false, Source: pom)"
contains "$(mvn -B help:active-profiles -Pjava21)" "- java21 (source: com.example:greet:1.0)"
contains "$(mvn -B dependency:tree)" '\- com.example:greet-text:jar:1.0:compile'
