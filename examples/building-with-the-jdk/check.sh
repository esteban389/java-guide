#!/usr/bin/env bash
# Run the commands that the chapter shows, and check the results.
set -euo pipefail
cd "$(dirname "$0")"
unset CLASSPATH
rm -rf out

# This script looks for the English messages. java and javac can use the
# language of your system, so set the language for each call.
java() { command java -Duser.language=en "$@"; }
javac() { command javac -J-Duser.language=en "$@"; }

# The command must print the line in expected.txt.
prints() {
  diff <("$@") expected.txt
}

# The command must fail, and its error output must contain the message.
fails() {
  local message="$1" output
  shift
  if output=$("$@" 2>&1); then
    echo "This command must fail: $*" >&2
    exit 1
  fi
  if [[ "$output" != *"$message"* ]]; then
    printf 'Wrong error from: %s\n%s\n' "$*" "$output" >&2
    exit 1
  fi
}

# One source file.
prints java one-file/Greet.java Ada
javac -d out/one-file one-file/Greet.java
prints java --class-path out/one-file Greet Ada

# Two packages.
fails "package guide.text does not exist" \
  javac -d out/classes src/guide/app/Main.java
javac -d out/classes --source-path src src/guide/app/Main.java
diff <(find out/classes -type f | sort) - <<'END'
out/classes/guide/app/Main.class
out/classes/guide/text/Greeting.class
END
find src -name '*.java' | sort > out/sources.txt
javac -d out/classes @out/sources.txt

# The class path and the resource.
fails "ClassNotFoundException: Main" java --class-path out/classes Main
fails "greeting.txt is not on the class path" \
  java --class-path out/classes guide.app.Main Ada
cp -R resources/. out/classes
prints java --class-path out/classes guide.app.Main Ada
prints java --class-path resources src/guide/app/Main.java Ada

# The JAR. The first jar command is the one without a manifest file.
jar --create --file out/app.jar --main-class guide.app.Main -C out/classes .
prints java -jar out/app.jar Ada
diff <(jar --list --file out/app.jar | grep -v DS_Store | LC_ALL=C sort) - <<'END'
META-INF/
META-INF/MANIFEST.MF
guide/
guide/app/
guide/app/Main.class
guide/text/
guide/text/Greeting.class
guide/text/greeting.txt
END
jar --extract --file out/app.jar --dir out/unpacked META-INF/MANIFEST.MF
grep -q '^Main-Class: guide.app.Main' out/unpacked/META-INF/MANIFEST.MF

# The same JAR with the lines from manifest.txt.
jar --create --file out/app.jar --main-class guide.app.Main \
    --manifest manifest.txt -C out/classes .
jar --extract --file out/app.jar --dir out/unpacked META-INF/MANIFEST.MF
grep -q '^Implementation-Version: 1.0' out/unpacked/META-INF/MANIFEST.MF
grep -q '^Main-Class: guide.app.Main' out/unpacked/META-INF/MANIFEST.MF

jar --create --file out/no-main.jar -C out/classes .
fails "no main manifest attribute" java -jar out/no-main.jar
prints java --class-path out/no-main.jar guide.app.Main Ada

# jar drops a last manifest line that has no newline.
printf 'Implementation-Version: 1.0' > out/no-newline.txt
jar --create --file out/no-newline.jar --manifest out/no-newline.txt \
  -C out/classes .
jar --extract --file out/no-newline.jar --dir out/no-newline \
  META-INF/MANIFEST.MF
if grep -q '^Implementation-Version' out/no-newline/META-INF/MANIFEST.MF; then
  echo "jar kept a manifest line that has no newline" >&2
  exit 1
fi

# The build script, run from a clean out/ directory.
./build.sh
prints java -jar out/app.jar Ada
jar --extract --file out/app.jar --dir out/unpacked META-INF/MANIFEST.MF
grep -q '^Implementation-Version: 1.0' out/unpacked/META-INF/MANIFEST.MF
# The JAR holds the resource, so it runs from a different directory.
(cd out && java -jar app.jar Ada) | diff - expected.txt
