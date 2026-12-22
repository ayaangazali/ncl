#!/bin/sh
# Build real Maven, Gradle, NuGet and Composer packages from the docs/PACKAGING.md snippets, in containers.
# Optional companion to tests/run.sh for machines without those toolchains. Needs Docker and network.
#
# Copyright 2026 ayaangazali
# SPDX-License-Identifier: LicenseRef-NCL-1.0

set -u
REPO=$(cd "$(dirname "$0")/.." && pwd)
fail=0
ok() { printf 'ok   %s\n' "$*"; }
bad() { printf 'FAIL %s\n' "$*"; fail=1; }
snippet() { python3 "$REPO/tests/snippet.py" "$REPO/docs/PACKAGING.md" "$1"; }
nth_snippet() { python3 - "$REPO/docs/PACKAGING.md" "$1" "$2" <<'EOF'
import re,sys
t=open(sys.argv[1],encoding="utf-8").read()
sec=re.search(r"^#{2,4} "+re.escape(sys.argv[2])+r".*?$\n(.*?)(?=^#{2,4} |\Z)",t,re.S|re.M).group(1)
sys.stdout.write(re.findall(r"^```[a-z]*\n(.*?)^```",sec,re.S|re.M)[int(sys.argv[3])])
EOF
}
command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1 || { echo "docker not available"; exit 2; }

work=$(mktemp -d "${TMPDIR:-/tmp}/ncl-docker.XXXXXX")
trap 'rm -rf "$work"' EXIT INT TERM
prep() { d="$work/$1"; mkdir -p "$d"; cp "$REPO/LICENSE" "$REPO/NOTICE" "$d/"; echo "$d"; }

echo "== maven"
d=$(prep maven); mkdir -p "$d/src/main/java/p"; echo 'package p; public class A {}' > "$d/src/main/java/p/A.java"
{ printf '<project xmlns="http://maven.apache.org/POM/4.0.0">\n<modelVersion>4.0.0</modelVersion>\n<groupId>p</groupId><artifactId>ncl-probe</artifactId><version>1.0</version>\n<properties><maven.compiler.release>17</maven.compiler.release></properties>\n'
  snippet "Maven"; nth_snippet "Maven" 1; printf '</project>\n'; } > "$d/pom.xml"
if docker run --rm -v "$d":/w -w /w maven:3.9.9-eclipse-temurin-17 mvn -q -B package >"$work/mvn.log" 2>&1; then
  jar=$(ls "$d"/target/*.jar)
  unzip -l "$jar" | grep -q "META-INF/LICENSE$" && unzip -l "$jar" | grep -q "META-INF/NOTICE$" \
    && docker run --rm -v "$d":/w -w /w maven:3.9.9-eclipse-temurin-17 mvn -q -B help:effective-pom -Doutput=/w/effective-pom.xml >/dev/null 2>&1 \
    && grep -q "<name>LicenseRef-NCL-1.0</name>" "$d/effective-pom.xml" \
    && ok "maven: pom license LicenseRef-NCL-1.0, LICENSE+NOTICE in META-INF" || bad "maven contents"
else bad "maven build"; tail -20 "$work/mvn.log"; fi

echo "== gradle"
d=$(prep gradle); mkdir -p "$d/src/main/java/p"; echo 'package p; public class A {}' > "$d/src/main/java/p/A.java"
echo 'rootProject.name = "ncl-probe"' > "$d/settings.gradle.kts"
{ printf 'plugins { java; `maven-publish` }\ngroup = "p"\nversion = "1.0"\n'; snippet "Gradle"; nth_snippet "Gradle" 1; } > "$d/build.gradle.kts"
if docker run --rm -v "$d":/w -w /w gradle:8.10.2-jdk17 gradle -q --no-daemon jar generatePomFileForMavenPublication >"$work/gradle.log" 2>&1; then
  jar=$(ls "$d"/build/libs/*.jar)
  unzip -l "$jar" | grep -q "META-INF/LICENSE$" && unzip -l "$jar" | grep -q "META-INF/NOTICE$" \
    && grep -q "<name>LicenseRef-NCL-1.0</name>" "$d/build/publications/maven/pom-default.xml" \
    && ok "gradle: generated pom names LicenseRef-NCL-1.0, LICENSE+NOTICE in META-INF" || bad "gradle contents"
else bad "gradle build"; tail -20 "$work/gradle.log"; fi

echo "== nuget"
d=$(prep nuget); echo 'namespace P; public class A {}' > "$d/A.cs"
{ printf '<Project Sdk="Microsoft.NET.Sdk">\n<PropertyGroup><TargetFramework>net8.0</TargetFramework><PackageId>NclProbe</PackageId><Version>1.0.0</Version><Authors>probe</Authors><Description>probe</Description></PropertyGroup>\n'
  snippet ".NET"; printf '</Project>\n'; } > "$d/NclProbe.csproj"
if docker run --rm -v "$d":/w -w /w mcr.microsoft.com/dotnet/sdk:8.0 dotnet pack -o out >"$work/nuget.log" 2>&1; then
  pkg=$(ls "$d"/out/*.nupkg)
  unzip -l "$pkg" | grep -qE " LICENSE$" && unzip -l "$pkg" | grep -qE " NOTICE$" \
    && unzip -p "$pkg" NclProbe.nuspec | grep -q '<license type="file">LICENSE</license>' \
    && ok "nuget: <license type=\"file\">, LICENSE+NOTICE in package" || bad "nuget contents"
else bad "nuget pack"; tail -20 "$work/nuget.log"; fi

echo "== composer"
d=$(prep composer)
printf '{"name":"probe/ncl-probe","description":"probe",%s}\n' "$(snippet "PHP")" > "$d/composer.json"
if docker run --rm -v "$d":/w -w /w composer:2.8.4 composer validate --strict >"$work/composer.log" 2>&1; then
  ok "composer: validate --strict accepts LicenseRef-NCL-1.0"
else bad "composer validate"; cat "$work/composer.log"; fi

[ "$fail" = 0 ] && echo "ALL DOCKER CHECKS PASSED" || echo "SOME DOCKER CHECKS FAILED"
exit "$fail"
