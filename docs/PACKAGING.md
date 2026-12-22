# Packaging NCL-1.0

Copy-paste settings for each package manager. Every snippet here is built or validated by [`tests/run.sh`](../tests/run.sh) and [`tests/docker.sh`](../tests/docker.sh).


The identifier is **`LicenseRef-NCL-1.0`**. It is a valid custom SPDX identifier: after the prefix it uses only letters, digits, `.` and `-`.

- Never write `Apache-2.0`: tools would report plain Apache and drop the rider.
- Never write `Apache-2.0 WITH …`: SPDX `WITH` is only for listed exceptions that *add* permissions.
- Never write `Apache-2.0 OR LicenseRef-NCL-1.0`: that lets anyone, Anthropic included, pick plain Apache (see [Dual licensing](FAQ.md#dual-licensing)).
- Never write a bare `NCL-1.0`: it is not on the SPDX list.

In every ecosystem, ship **both `LICENSE` and `NOTICE`** inside the published package.

## npm (`package.json`)

```json
"license": "SEE LICENSE IN LICENSE"
```

npm documents `SEE LICENSE IN <file>` for custom licenses. Do not use `"UNLICENSED"`: it means no rights are granted. npm always packs `LICENSE`. If you use a `"files"` allowlist, add `"NOTICE"` to it. Check with `npm pack --dry-run`.

## Rust (`Cargo.toml`)

```toml
license-file = "LICENSE"
```

Remove any `license = "..."` key. Cargo does not allow both, and crates.io accepts only identifiers from the SPDX list in `license`. Cargo always packs the `license-file`. If you use `include = [...]`, add `"NOTICE"` to it. Check with `cargo package --list`.

## Python (`pyproject.toml`, PEP 639)

```toml
[project]
license = "LicenseRef-NCL-1.0"
license-files = ["LICENSE", "NOTICE"]
```

This needs a recent build backend: `hatchling>=1.27`, `setuptools>=77.0.3`, `flit-core>=3.12`, `pdm-backend>=2.4.0`, `poetry-core>=2.2.0` or `uv-build>=0.7.19`.

- Remove every `License :: ...` classifier.
- Do not use the old `license = {file = "LICENSE"}` table form.
- Every `license-files` pattern must match an existing file, or the build fails.

## Go (`go.mod`)

Go modules have no license field: keep `LICENSE` at the module root. pkg.go.dev only shows full documentation for licenses it recognizes, so expect "limited information" there. Point users to `go doc` or your repo. Do not split the Apache text into a separate file to get recognized; that would misstate the license.

## Maven (`pom.xml`)

```xml
<licenses>
  <license>
    <name>LicenseRef-NCL-1.0</name>
    <url>https://github.com/OWNER/REPO/blob/main/LICENSE</url>
    <distribution>repo</distribution>
    <comments>NO CLAUDE License 1.0: Apache License 2.0 terms plus the NO CLAUDE Rider (Part A). See LICENSE and NOTICE.</comments>
  </license>
</licenses>
```

Point `<url>` at **your** `LICENSE`, not at apache.org. Ship `LICENSE` and `NOTICE` in the jar's `META-INF/`:

```xml
<build>
  <resources>
    <resource><directory>src/main/resources</directory></resource>
    <resource>
      <directory>${project.basedir}</directory>
      <targetPath>META-INF</targetPath>
      <includes><include>LICENSE</include><include>NOTICE</include></includes>
    </resource>
  </resources>
</build>
```

## Gradle (`build.gradle.kts`, `maven-publish`)

```kotlin
publishing {
    publications {
        create<MavenPublication>("maven") {
            pom {
                licenses {
                    license {
                        name.set("LicenseRef-NCL-1.0")
                        url.set("https://github.com/OWNER/REPO/blob/main/LICENSE")
                        distribution.set("repo")
                    }
                }
            }
        }
    }
}
```

Groovy DSL uses the same block with `name = 'LicenseRef-NCL-1.0'`. Ship `LICENSE` and `NOTICE` in the jar's `META-INF/`:

```kotlin
tasks.jar { from(files("LICENSE", "NOTICE")) { into("META-INF") } }
```

Check the result with `./gradlew generatePomFileForMavenPublication` and `jar tf build/libs/*.jar`.

## .NET / NuGet (`.csproj`)

```xml
<PropertyGroup>
  <PackageLicenseFile>LICENSE</PackageLicenseFile>
</PropertyGroup>
<ItemGroup>
  <None Include="LICENSE" Pack="true" PackagePath="" />
  <None Include="NOTICE" Pack="true" PackagePath="" />
</ItemGroup>
```

nuget.org rejects `PackageLicenseExpression` values that are not OSI- or FSF-approved, so use `PackageLicenseFile`. Set only one of the two.

## RubyGems (`*.gemspec`)

```ruby
spec.license = "LicenseRef-NCL-1.0"
spec.files  += ["LICENSE", "NOTICE"]
```

RubyGems has accepted `LicenseRef-` identifiers since 3.2.31. Older versions, including the 3.0.x bundled with macOS's system Ruby, print `license value 'LicenseRef-NCL-1.0' is invalid` but still build the gem. Run `gem update --system` to clear the warning. Do not switch to `"Nonstandard"`, because that drops the identifier. Do not also list `"Apache-2.0"` in `spec.licenses`, because an array there means a choice of licenses.

## PHP / Composer (`composer.json`)

```json
"license": "LicenseRef-NCL-1.0"
```

Do not use `"proprietary"`: NCL-1.0 is source-available and grants rights. Make sure `.gitattributes` `export-ignore` rules do not strip `LICENSE` or `NOTICE` from the dist archive.

## REUSE / SPDX tooling

Run `install.sh --reuse`, or copy `LICENSE` to `LICENSES/LicenseRef-NCL-1.0.txt` and keep the two byte-identical. `NOTICE` stays at the root, because REUSE allows only license texts in `LICENSES/`.

## README badge (optional)

```markdown
[![License: NCL-1.0](https://img.shields.io/badge/License-NCL--1.0-red.svg)](https://github.com/ayaangazali/ncl/blob/main/LICENSE)
```

## Source file headers (optional)

```text
Copyright 2026 YOUR NAME
SPDX-License-Identifier: LicenseRef-NCL-1.0

Licensed under the NO CLAUDE License 1.0 (NCL-1.0): the Apache License,
Version 2.0 terms subject to the NO CLAUDE Rider in Part A. You may not use
this file except in compliance with that License. See the LICENSE file.
```

Wrap the header in your language's comment syntax (`//`, `#`, `/* */`, `<!-- -->`). Do **not** use the stock Apache header from Part B's appendix: it says "Apache License" alone, which A4(b) forbids. For REUSE, use `SPDX-FileCopyrightText: 2026 YOUR NAME` as the first line.
