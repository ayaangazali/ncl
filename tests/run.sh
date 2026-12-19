#!/bin/sh
# Rerunnable checks for the NCL-1.0 repository. Exit 0 = all checks passed.
#   sh tests/run.sh             test this checkout
#   NCL_REPO=/path sh tests/run.sh   test another copy (used for mutation checks)
#   PYTHON=/path/to/python      interpreter with hatchling and setuptools>=77 for build checks
#
# Copyright 2026 ayaangazali
# SPDX-License-Identifier: LicenseRef-NCL-1.0

set -u
here=$(cd "$(dirname "$0")/.." && pwd)
REPO="${NCL_REPO:-$here}"
PY="${PYTHON:-python3}"
fail=0
skips=""
ok() { printf 'ok   %s\n' "$*"; }
bad() { printf 'FAIL %s\n' "$*"; fail=1; }
skip() { printf 'SKIP %s\n' "$*"; skips="$skips
  $*"; }
snippet() { python3 "$REPO/tests/snippet.py" "$REPO/docs/PACKAGING.md" "$1"; }

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT INT TERM
BASE="file://$REPO"

echo "== consistency"
if python3 "$REPO/tests/consistency.py" "$REPO" > "$work/consistency.log"; then
  ok "consistency.py ($(grep -c '^ok ' "$work/consistency.log") checks)"
else
  grep '^FAIL' "$work/consistency.log"; bad "consistency.py"
fi

echo "== installer"
sh -n "$REPO/install.sh" && ok "install.sh parses" || bad "install.sh syntax"

d="$work/fresh"; mkdir "$d"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" --year 2025 "Jane Doe" >/dev/null 2>&1) \
  && grep -qx "Copyright 2025 Jane Doe" "$d/LICENSE" && grep -qx "Copyright 2025 Jane Doe" "$d/NOTICE" \
  && ! grep -q "ayaangazali" "$d/LICENSE" "$d/NOTICE" \
  && ok "fresh install writes holder into LICENSE and NOTICE" || bad "fresh install"
python3 - "$d/LICENSE" <<'EOF' && ok "installed Part B still byte-identical" || bad "installed Part B changed"
import hashlib,sys
t=open(sys.argv[1],encoding="utf-8").read().split("PART B: APACHE LICENSE, VERSION 2.0 (UNMODIFIED)\n",1)[1].split("\n",1)[1]
sys.exit(hashlib.sha256(t.encode()).hexdigest()!="cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30")
EOF
[ "$(grep -c 'Copyright \[yyyy\] \[name of copyright owner\]' "$d/LICENSE")" = 1 ] \
  && ok "Apache appendix placeholder untouched" || bad "Apache appendix placeholder altered"

d="$work/pipe"; mkdir "$d"
(cd "$d" && cat "$REPO/install.sh" | NCL_BASE="$BASE" sh -s -- "Pipe User" >/dev/null 2>&1) \
  && grep -q "^Copyright [0-9]\{4\} Pipe User\$" "$d/LICENSE" && ok "curl | sh -s -- NAME form works" || bad "piped install"

d="$work/special"; mkdir "$d"
name='O'"'"'Brien & Sons / "Quoted" \n \\ Ünïcødé $HOME `x`'
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" --year=2019-2026 "$name" >/dev/null 2>&1) \
  && grep -qxF "Copyright 2019-2026 $name" "$d/LICENSE" && grep -qxF "Copyright 2019-2026 $name" "$d/NOTICE" \
  && ok "special characters in holder name survive verbatim" || bad "special-character holder name"

d="$work/existing"; mkdir "$d"
printf 'Upstream Project\nCopyright 2010 Upstream Authors\n' > "$d/NOTICE"
printf 'old license\n' > "$d/LICENSE"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" "Me" >/dev/null 2>&1) && bad "non-NCL LICENSE replaced without --force" || ok "non-NCL LICENSE refused without --force"
[ "$(cat "$d/LICENSE")" = "old license" ] && [ "$(grep -c NCL "$d/NOTICE")" = 0 ] && [ ! -e "$d/LICENSE.bak" ] \
  && ok "refused run writes nothing" || bad "refused run changed files"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" --force --year 2025 "Me" >/dev/null 2>&1)
cp "$d/LICENSE" "$work/lic.before"; cp "$d/NOTICE" "$work/notice.before"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" --year 2025 "Me" >/dev/null 2>&1) \
  && cmp -s "$d/LICENSE" "$work/lic.before" && cmp -s "$d/NOTICE" "$work/notice.before" && [ ! -e "$d/LICENSE.bak.1" ] \
  && ok "rerun with the same holder and year changes nothing" || bad "same-holder rerun"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" --year 2027 "Someone Else" >/dev/null 2>&1) \
  && bad "different holder on an NCL LICENSE accepted without --force" || ok "different holder on an NCL LICENSE refused without --force (fork safety)"
cmp -s "$d/LICENSE" "$work/lic.before" && cmp -s "$d/NOTICE" "$work/notice.before" \
  && ok "fork-safety refusal writes nothing" || bad "fork-safety refusal changed files"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" --force --year 2027 "Someone Else" >/dev/null 2>&1)
grep -q "Upstream Authors" "$d/NOTICE" && [ "$(grep -c 'LicenseRef-NCL-1.0' "$d/NOTICE")" = 1 ] \
  && ok "existing NOTICE kept, NCL notice appended once (idempotent)" || bad "existing NOTICE handling"
grep -qx "Copyright 2027 Someone Else" "$d/LICENSE" && grep -qx "Copyright 2027 Someone Else" "$d/NOTICE" \
  && ! grep -q "Copyright 2025 Me" "$d/NOTICE" && grep -qx "Copyright 2010 Upstream Authors" "$d/NOTICE" \
  && ok "rerun with a new holder updates LICENSE and NOTICE together, upstream notice intact" || bad "rerun holder update"
[ "$(cat "$d/LICENSE.bak")" = "old license" ] && grep -qx "Copyright 2025 Me" "$d/LICENSE.bak.1" \
  && ok "original LICENSE.bak never overwritten; forced holder change backed up to LICENSE.bak.1" || bad "LICENSE backup"
printf 'another license\n' > "$d/LICENSE"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" --force "Me" >/dev/null 2>&1)
[ "$(cat "$d/LICENSE.bak")" = "old license" ] && [ "$(cat "$d/LICENSE.bak.2")" = "another license" ] \
  && ok "next forced replace goes to LICENSE.bak.2" || bad "numbered backup"

d="$work/roreuse"; mkdir -p "$d/LICENSES"; chmod 555 "$d/LICENSES"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" --reuse "Me" >/dev/null 2>&1) && bad "read-only LICENSES/ should fail" || ok "read-only LICENSES/ fails with non-zero exit"
[ ! -e "$d/LICENSE" ] && [ ! -e "$d/NOTICE" ] && ok "read-only LICENSES/ caught before any write" || bad "read-only LICENSES/ partial write"
chmod 755 "$d/LICENSES"

d="$work/notafile"; mkdir -p "$d/NOTICE"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" "Me" >/dev/null 2>&1) && bad "NOTICE directory should fail preflight" || ok "preflight rejects NOTICE that is a directory"
[ ! -e "$d/LICENSE" ] && ok "failed preflight writes nothing" || bad "preflight wrote LICENSE"

d="$work/failure"; mkdir "$d"; printf 'keep me\n' > "$d/LICENSE"
(cd "$d" && NCL_BASE="file://$work/does-not-exist" sh "$REPO/install.sh" "Me" >/dev/null 2>&1) \
  && bad "failed download should exit non-zero" || ok "failed download exits non-zero"
[ "$(cat "$d/LICENSE")" = "keep me" ] && [ ! -e "$d/NOTICE" ] && [ -z "$(ls "$d" | grep -v '^LICENSE$')" ] \
  && ok "failed download leaves project untouched" || bad "failed download modified project"

d="$work/noname"; mkdir "$d"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" >/dev/null 2>&1) && bad "missing name should fail" || ok "missing holder name rejected"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" --year 26 "X" >/dev/null 2>&1) && bad "bad year should fail" || ok "malformed year rejected"
[ -z "$(ls -A "$d")" ] && ok "rejected runs write nothing" || bad "rejected run wrote files"

mut="$work/mutant"; mkdir "$mut"; cp "$REPO/LICENSE" "$REPO/NOTICE" "$mut/"
sed 's/Version 2.0, January 2004/Version 2.1, January 2004/' "$REPO/LICENSE" > "$mut/LICENSE"
cmp -s "$REPO/LICENSE" "$mut/LICENSE" && bad "mutation did not change LICENSE"
d="$work/mutinstall"; mkdir "$d"
(cd "$d" && NCL_BASE="file://$mut" sh "$REPO/install.sh" "Me" >/dev/null 2>&1) && bad "tampered Part B should be refused" || ok "tampered Part B refused"
[ -z "$(ls -A "$d")" ] && ok "tampered source writes nothing" || bad "tampered source wrote files"

d="$work/reuse"; mkdir "$d"
(cd "$d" && NCL_BASE="$BASE" sh "$REPO/install.sh" --reuse "Me" >/dev/null 2>&1) \
  && cmp -s "$d/LICENSE" "$d/LICENSES/LicenseRef-NCL-1.0.txt" && [ "$(ls "$d/LICENSES")" = "LicenseRef-NCL-1.0.txt" ] \
  && ok "--reuse writes identical LICENSES/LicenseRef-NCL-1.0.txt only" || bad "--reuse"

d="$work/manual"; mkdir "$d"
python3 "$REPO/tests/snippet.py" "$REPO/README.md" "Use it" | grep -q "install.sh | sh -s --" && (cd "$d" && for f in LICENSE NOTICE; do curl -fsSLO "$BASE/$f"; done) \
  && cmp -s "$d/LICENSE" "$REPO/LICENSE" && ok "manual download fetches the same files" || bad "manual download"

echo "== package metadata (snippets taken verbatim from docs/PACKAGING.md)"
pkgdir() { p="$work/pkg-$1"; mkdir -p "$p"; cp "$REPO/LICENSE" "$REPO/NOTICE" "$p/"; echo "$p"; }

if command -v npm >/dev/null 2>&1; then
  p=$(pkgdir npm); echo 'module.exports = 1;' > "$p/index.js"
  lic=$(snippet "npm")
  printf '{"name":"ncl-probe","version":"1.0.0","main":"index.js","files":["index.js","NOTICE"],%s}\n' "$lic" > "$p/package.json"
  out=$(cd "$p" && npm pack --dry-run --json 2>"$work/npm.err")
  # npm <11 prints a list, npm >=11 an object keyed by package name.
  echo "$out" | python3 -c 'import json,sys; d=json.load(sys.stdin); d=d[0] if isinstance(d,list) else next(iter(d.values())); f={x["path"] for x in d["files"]}; sys.exit(not {"LICENSE","NOTICE"}<=f)' \
    && ! grep -qi "license" "$work/npm.err" && ok "npm: SEE LICENSE IN LICENSE, packs LICENSE+NOTICE, no license warning" || bad "npm packaging"
else skip "npm not installed"; fi

if command -v cargo >/dev/null 2>&1; then
  p=$(pkgdir cargo); mkdir -p "$p/src"; echo 'pub fn f() {}' > "$p/src/lib.rs"
  { printf '[package]\nname = "ncl-probe"\nversion = "0.1.0"\nedition = "2021"\ndescription = "probe"\n'; snippet "Rust"; } > "$p/Cargo.toml"
  files=$(cd "$p" && cargo package --list --allow-dirty 2>"$work/cargo.err")
  echo "$files" | grep -qx LICENSE && echo "$files" | grep -qx NOTICE && ! grep -qi "warning.*licen" "$work/cargo.err" \
    && (cd "$p" && cargo metadata --no-deps --format-version 1 2>/dev/null) | grep -q '"license_file":"LICENSE"' \
    && ok "cargo: license-file packs LICENSE+NOTICE, no license warning" || { bad "cargo packaging"; cat "$work/cargo.err"; }
else skip "cargo not installed"; fi

if "$PY" -c "import hatchling, build, setuptools; assert int(setuptools.__version__.split('.')[0]) >= 77" 2>/dev/null; then
  for backend in hatchling setuptools; do
    p=$(pkgdir "py-$backend"); mkdir -p "$p/ncl_probe"; touch "$p/ncl_probe/__init__.py"
    if [ "$backend" = hatchling ]; then req='"hatchling>=1.27"'; be="hatchling.build"; else req='"setuptools>=77.0.3"'; be="setuptools.build_meta"; fi
    { printf '[build-system]\nrequires = [%s]\nbuild-backend = "%s"\n\n' "$req" "$be"; snippet "Python" | sed '1s/^\[project\]$/[project]\nname = "ncl-probe"\nversion = "0.1.0"/'; } > "$p/pyproject.toml"
    if (cd "$p" && "$PY" -m build --no-isolation --wheel --outdir dist . >"$work/py.log" 2>&1); then
      "$PY" - "$p/dist" <<'EOF' && ok "python/$backend: License-Expression + LICENSE and NOTICE in wheel" || bad "python/$backend metadata"
import sys,zipfile,glob
w=zipfile.ZipFile(glob.glob(sys.argv[1]+"/*.whl")[0]); names=w.namelist()
meta=w.read([n for n in names if n.endswith(".dist-info/METADATA")][0]).decode()
ok="License-Expression: LicenseRef-NCL-1.0" in meta and "License-File: LICENSE" in meta and "License-File: NOTICE" in meta
ok=ok and any(n.endswith("licenses/LICENSE") for n in names) and any(n.endswith("licenses/NOTICE") for n in names)
sys.exit(not ok)
EOF
    else bad "python/$backend build failed"; tail -5 "$work/py.log"; fi
  done
  "$PY" -c "from packaging.licenses import canonicalize_license_expression as c; assert c('LicenseRef-NCL-1.0')=='LicenseRef-NCL-1.0'" \
    && ok "packaging: LicenseRef-NCL-1.0 is a valid SPDX expression" || bad "packaging SPDX parse"
else skip "python build backends (set PYTHON to an interpreter with hatchling, build, setuptools>=77)"; fi

if command -v gem >/dev/null 2>&1; then
  p=$(pkgdir gem); mkdir -p "$p/lib"; echo '' > "$p/lib/ncl_probe.rb"
  { printf 'Gem::Specification.new do |spec|\n  spec.name = "ncl_probe"\n  spec.version = "0.1.0"\n  spec.summary = "probe"\n  spec.authors = ["probe"]\n  spec.files = ["lib/ncl_probe.rb"]\n'; snippet "RubyGems" | sed 's/^/  /'; printf 'end\n'; } > "$p/ncl_probe.gemspec"
  gv=$(gem --version)
  # RubyGems accepts LicenseRef- from 3.2.31; older versions print a harmless warning.
  if ruby -e 'exit(Gem::Version.new(ARGV[0]) >= Gem::Version.new("3.2.31"))' "$gv"; then want_warn=0; else want_warn=1; fi
  if (cd "$p" && gem build ncl_probe.gemspec >"$work/gem.log" 2>&1) \
    && tar -xOf "$p"/ncl_probe-0.1.0.gem data.tar.gz | tar -tz | grep -qx NOTICE; then
    if grep -qi "license value" "$work/gem.log"; then warned=1; else warned=0; fi
    if [ "$warned" = "$want_warn" ]; then ok "rubygems $gv: builds, NOTICE packed, license warning=$warned as documented"
    else bad "rubygems $gv: license warning=$warned, expected $want_warn"; fi
  else bad "rubygems build"; cat "$work/gem.log"; fi
else skip "gem not installed"; fi

# Ecosystems without a local toolchain: check the README snippets are well-formed.
python3 - "$REPO" <<'EOF' && ok "maven/gradle/nuget/composer snippets well-formed" || bad "snippet syntax"
import json,subprocess,sys,xml.dom.minidom as x
r=sys.argv[1]; s=lambda h: subprocess.run([sys.executable,r+"/tests/snippet.py",r+"/docs/PACKAGING.md",h],capture_output=True,text=True,check=True).stdout
pom=x.parseString(s("Maven")); assert pom.getElementsByTagName("name")[0].firstChild.data=="LicenseRef-NCL-1.0"
x.parseString("<Project>"+s(".NET")+"</Project>")
assert json.loads("{"+s("PHP")+"}")["license"]=="LicenseRef-NCL-1.0"
g=s("Gradle"); assert 'name.set("LicenseRef-NCL-1.0")' in g and g.count("{")==g.count("}")
EOF
for t in mvn gradle dotnet composer; do command -v "$t" >/dev/null 2>&1 || skip "$t not installed (snippet syntax checked only)"; done

echo
if [ -n "$skips" ]; then printf 'skipped:%s\n' "$skips"; fi
if [ "$fail" = 0 ]; then echo "ALL CHECKS PASSED"; else echo "SOME CHECKS FAILED"; fi
exit "$fail"
