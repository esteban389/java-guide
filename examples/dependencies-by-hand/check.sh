#!/usr/bin/env bash
# Reproduce each failure from the chapter, then check the builds that work.
set -euo pipefail
cd "$(dirname "$0")"
unset CLASSPATH

# This script looks for the English messages. java and javac can use the
# language of your system, so set the language for each call.
java() { command java -Duser.language=en "$@"; }
javac() { command javac -J-Duser.language=en "$@"; }

fail() {
    echo "check failed: $1" >&2
    exit 1
}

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

./build-libs.sh

greeting=out/lib/greeting-1.0.jar
text1=out/lib/text-1.0.jar
text2=out/lib/text-2.0.jar
no_method="java.lang.NoSuchMethodError: 'java.lang.String text.Text.capitalizeWords(java.lang.String)'"

# Compile time.
expect_failure "package greeting does not exist" \
    javac -d out/app app/demo/Main.java
javac -cp "$greeting" -d out/app app/demo/Main.java

# Run time: a library is missing, or has the wrong version.
expect_failure "java.lang.NoClassDefFoundError: greeting/Greeting" \
    java -cp out/app demo.Main
expect_failure "java.lang.NoClassDefFoundError: text/Text" \
    java -cp "out/app:$greeting" demo.Main
expect_failure "$no_method" \
    java -cp "out/app:$greeting:$text1" demo.Main
diff <(java -cp "out/app:$greeting:$text2" demo.Main) expected.txt

# Two versions of one library: the first one on the class path wins.
expect_failure "$no_method" \
    java -cp "out/app:$greeting:$text1:$text2" demo.Main
diff <(java -cp "out/app:$greeting:$text2:$text1" demo.Main) expected.txt

# java does not read a JAR that is inside another JAR.
mkdir -p out/nested
cp "$greeting" "$text2" out/nested/
jar --create --file out/nested.jar --main-class demo.Main \
    -C out/app . -C out nested
expect_failure "java.lang.NoClassDefFoundError: greeting/Greeting" \
    java -jar out/nested.jar

# java -jar ignores -cp.
jar --create --file out/app.jar --main-class demo.Main -C out/app .
expect_failure "java.lang.NoClassDefFoundError: greeting/Greeting" \
    java -cp "$greeting:$text2" -jar out/app.jar

# The program for Commons Lang. This script downloads nothing, so it runs the
# program only if you downloaded the JAR into lib/.
commons=lib/commons-lang3-3.22.0.jar
expect_failure "package org.apache.commons.lang3 does not exist" \
    javac -d out/commons commons/UseCommons.java
if [[ -f "$commons" ]]; then
    javac -cp "$commons" -d out/commons commons/UseCommons.java
    diff <(java -cp "out/commons:$commons" UseCommons) <(echo Ada)
fi

# One JAR with all classes runs, but keeps only one of the two notice files.
./one-jar.sh
diff <(java -jar out/one.jar) expected.txt
diff out/one/META-INF/NOTICE.txt text-2.0/META-INF/NOTICE.txt
