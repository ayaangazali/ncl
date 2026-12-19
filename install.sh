#!/bin/sh
# Apply the NO CLAUDE License 1.0 (NCL-1.0) to the current directory.
#
# Usage: install.sh [--reuse] [--force] [--year YYYY] "COPYRIGHT HOLDER"
#   --reuse      also write LICENSES/LicenseRef-NCL-1.0.txt (REUSE spec)
#   --force      replace an existing LICENSE that is not NCL-1.0 (it is backed up first)
#   --year YYYY  copyright year (default: current year)
#
# Environment: NCL_BASE overrides where LICENSE and NOTICE are fetched from
# (any URL curl accepts, including file://).
#
# Copyright 2026 ayaangazali
# SPDX-License-Identifier: LicenseRef-NCL-1.0

set -eu

NCL_BASE="${NCL_BASE:-https://raw.githubusercontent.com/ayaangazali/ncl/main}"
# SHA-256 of https://www.apache.org/licenses/LICENSE-2.0.txt. Part B must match it byte for byte.
APACHE_SHA256="cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30"
TEMPLATE_LINE="Copyright 2026 ayaangazali"
POINTER_MARK="LicenseRef-NCL-1.0"

die() { printf 'ncl: %s\n' "$*" >&2; exit 1; }

reuse=0
force=0
year=""
holder=""
while [ $# -gt 0 ]; do
  case "$1" in
    --reuse) reuse=1 ;;
    --force) force=1 ;;
    --year) [ $# -ge 2 ] || die "--year needs a value"; year="$2"; shift ;;
    --year=*) year="${1#--year=}" ;;
    -h|--help) sed -n '2,11p' "$0" 2>/dev/null || true; exit 0 ;;
    --) shift; holder="$*"; break ;;
    -*) die "unknown option: $1" ;;
    *) [ -z "$holder" ] || die "pass the holder name as one quoted argument"; holder="$1" ;;
  esac
  shift
done

[ -n "$holder" ] || die 'usage: install.sh [--reuse] [--force] [--year YYYY] "COPYRIGHT HOLDER"'
case "$holder" in *"
"*) die "holder name must be a single line" ;; esac
[ -n "$year" ] || year=$(date +%Y)
case "$year" in [0-9][0-9][0-9][0-9]|[0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]) ;; *) die "year must be YYYY or YYYY-YYYY" ;; esac

command -v curl >/dev/null 2>&1 || die "curl is required"
if command -v sha256sum >/dev/null 2>&1; then sha() { sha256sum | cut -d' ' -f1; }
elif command -v shasum >/dev/null 2>&1; then sha() { shasum -a 256 | cut -d' ' -f1; }
else die "sha256sum or shasum is required"; fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT INT TERM

curl -fsSL "$NCL_BASE/LICENSE" -o "$tmp/LICENSE" || die "download failed: $NCL_BASE/LICENSE (nothing was changed)"
curl -fsSL "$NCL_BASE/NOTICE" -o "$tmp/NOTICE" || die "download failed: $NCL_BASE/NOTICE (nothing was changed)"

grep -q "^SPDX-License-Identifier: LicenseRef-NCL-1.0\$" "$tmp/LICENSE" || die "downloaded LICENSE is not NCL-1.0 (nothing was changed)"
partb=$(awk '/^PART B: APACHE LICENSE/{f=1;getline;next} f' "$tmp/LICENSE" | sha)
[ "$partb" = "$APACHE_SHA256" ] || die "Part B is not the unmodified Apache License 2.0 (nothing was changed)"

# ENVIRON avoids awk -v backslash processing, so names like O'Brien & "Co" \ survive verbatim.
new_line="Copyright $year $holder"
for f in LICENSE NOTICE; do
  NEW="$new_line" OLD="$TEMPLATE_LINE" awk '
    !done && $0 == ENVIRON["OLD"] { print ENVIRON["NEW"]; done = 1; next }
    { print }
    END { if (!done) exit 3 }
  ' "$tmp/$f" > "$tmp/$f.new" || die "$f has no template copyright line (nothing was changed)"
  mv "$tmp/$f.new" "$tmp/$f"
done

partb=$(awk '/^PART B: APACHE LICENSE/{f=1;getline;next} f' "$tmp/LICENSE" | sha)
[ "$partb" = "$APACHE_SHA256" ] || die "internal error: Part B changed during substitution (nothing was changed)"

chmod 644 "$tmp/LICENSE" "$tmp/NOTICE"

# Decide everything before touching the project.
backup=""
if [ -f LICENSE ] && ! cmp -s LICENSE "$tmp/LICENSE"; then
  if ! grep -q "^SPDX-License-Identifier: LicenseRef-NCL-1.0\$" LICENSE; then
    # A non-NCL LICENSE may be upstream's license in a fork; replacing it would mislabel their code.
    [ "$force" = 1 ] || die "LICENSE exists and is not NCL-1.0; rerun with --force to replace it (it will be backed up). Do not do this in a fork of someone else's project."
  else
    old_line=$(sed -n '4p' LICENSE)
    # A different holder may be the upstream author of an NCL project you forked: never drop their line silently.
    [ "$old_line" = "$new_line" ] || [ "$force" = 1 ] || die "LICENSE is NCL-1.0 with \"$old_line\"; rerun with --force to change it to \"$new_line\". In a fork, keep the upstream line instead."
  fi
  backup=LICENSE.bak; n=0
  while [ -e "$backup" ]; do n=$((n + 1)); backup="LICENSE.bak.$n"; done
fi

if [ -f NOTICE ]; then
  if grep -q "$POINTER_MARK" NOTICE; then
    old_line=$(awk 'prev == "NO CLAUDE License 1.0 (NCL-1.0)" && /^Copyright / { print; exit } { prev = $0 }' NOTICE)
    [ -z "$old_line" ] || [ "$old_line" = "$new_line" ] || [ "$force" = 1 ] \
      || die "NOTICE carries the NCL-1.0 notice with \"$old_line\"; rerun with --force to change it. In a fork, keep the upstream line instead."
    # Rerun: refresh the copyright line that follows our header, leave everything else alone.
    NEW="$new_line" awk '
      prev == "NO CLAUDE License 1.0 (NCL-1.0)" && /^Copyright / { print ENVIRON["NEW"]; prev = ""; next }
      { print; prev = $0 }
    ' NOTICE > "$tmp/NOTICE.final"
  else
    # Keep upstream attribution notices (Apache 2.0 Section 4(d)); add ours after them.
    { cat NOTICE; printf '\n'; cat "$tmp/NOTICE"; } > "$tmp/NOTICE.final"
  fi
else
  cp "$tmp/NOTICE" "$tmp/NOTICE.final"
fi

[ -w . ] || die "current directory is not writable (nothing was changed)"
for f in LICENSE NOTICE; do
  [ ! -e "$f" ] || [ -f "$f" ] || die "$f exists and is not a regular file (nothing was changed)"
done
if [ "$reuse" = 1 ] && [ -e LICENSES ]; then
  [ -d LICENSES ] || die "LICENSES exists and is not a directory (nothing was changed)"
  [ -w LICENSES ] || die "LICENSES is not writable (nothing was changed)"
fi
for f in LICENSE NOTICE; do
  [ ! -e "$f" ] || [ -w "$f" ] || die "$f is not writable (nothing was changed)"
done

# Each write below is an atomic rename of a complete file.
if [ -n "$backup" ]; then
  cp -p LICENSE "$backup" || die "could not back up LICENSE (nothing was changed)"
  printf 'ncl: existing LICENSE saved as %s\n' "$backup" >&2
fi
{ cp "$tmp/LICENSE" ./LICENSE.ncl-tmp && mv ./LICENSE.ncl-tmp LICENSE; } || die "writing LICENSE failed (backup, if any: ${backup:-none})"
{ cp "$tmp/NOTICE.final" ./NOTICE.ncl-tmp && mv ./NOTICE.ncl-tmp NOTICE; } || die "writing NOTICE failed after LICENSE was written; rerun to finish"

if [ "$reuse" = 1 ]; then
  { mkdir -p LICENSES && cp LICENSE LICENSES/LicenseRef-NCL-1.0.txt.ncl-tmp \
      && mv LICENSES/LicenseRef-NCL-1.0.txt.ncl-tmp LICENSES/LicenseRef-NCL-1.0.txt; } \
    || die "writing LICENSES/LicenseRef-NCL-1.0.txt failed after LICENSE and NOTICE were written; rerun to finish"
fi

printf 'ncl: applied NCL-1.0 (%s)\n' "$new_line"
