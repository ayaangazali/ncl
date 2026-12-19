# Cross-file consistency checks for the NCL-1.0 repository. Exit 1 on any failure.
# Copyright 2026 ayaangazali
# SPDX-License-Identifier: LicenseRef-NCL-1.0
import hashlib
import json
import pathlib
import re
import subprocess
import sys
import urllib.robotparser

repo = pathlib.Path(sys.argv[1])
APACHE_SHA256 = "cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30"
failures = []


def check(ok, msg):
    print(("ok   " if ok else "FAIL ") + msg)
    if not ok:
        failures.append(msg)


lic = (repo / "LICENSE").read_text(encoding="utf-8")
notice = (repo / "NOTICE").read_text(encoding="utf-8")
readme = (repo / "README.md").read_text(encoding="utf-8")
contributing = (repo / "CONTRIBUTING.md").read_text(encoding="utf-8")
robots = (repo / "extras" / "robots.txt").read_text(encoding="utf-8")
# tests/ is excluded: it necessarily spells out the strings it forbids.
texts = {p.relative_to(repo).as_posix(): p.read_text(encoding="utf-8")
         for p in repo.rglob("*") if p.is_file() and not {".git", "tests"} & set(p.relative_to(repo).parts)}

# Part B is the canonical Apache text, byte for byte.
marker = "PART B: APACHE LICENSE, VERSION 2.0 (UNMODIFIED)\n"
part_b = lic.split(marker, 1)[1].split("\n", 1)[1] if marker in lic else ""
check(hashlib.sha256(part_b.encode()).hexdigest() == APACHE_SHA256, "Part B is byte-identical to Apache-2.0")
part_a = lic.split(marker, 1)[0]

# Identifiers and holder line agree everywhere.
check(lic.splitlines()[1] == "SPDX-License-Identifier: LicenseRef-NCL-1.0", "LICENSE line 2 is the SPDX identifier")
check("Copyright 2026 ayaangazali" in lic.splitlines()[3], "LICENSE holder line")
check("Copyright 2026 ayaangazali" in notice.splitlines(), "NOTICE holder line matches LICENSE")
for name, body in texts.items():
    for bad in ("LicenseRef-ANC", "ANC-1.0", "Apache-2.0 + NO CLAUDE", "Apache-2.0 + No Claude"):
        check(bad not in body, f"{name}: no stale name {bad!r}")
    for bad in ("Co-Authored-By", "Generated with", "noreply@anthropic.com"):
        check(bad not in body, f"{name}: no model-authorship marker {bad!r}")
    for bad in ("mitnc", "MITNC", "the-shop"):
        check(bad not in body, f"{name}: standalone repo, no reference to {bad!r}")
log = subprocess.run(["git", "-C", str(repo), "log", "--all", "--format=%an%n%ae%n%B"], capture_output=True, text=True).stdout
for bad in ("Co-Authored-By", "Generated with", "noreply@anthropic.com"):
    check(bad.lower() not in log.lower(), f"git history: no model-authorship marker {bad!r}")
check("Apache" not in lic.splitlines()[0] and "Apache" not in readme.splitlines()[0], "license name has no 'Apache' (ASF naming rule)")
# Bare "LicenseRef-" is the prefix discussed in prose; ".txt" is the REUSE file name.
seen = {re.sub(r"\.txt.*$", "", m).rstrip(".") for m in re.findall(r"LicenseRef-[A-Za-z0-9.-]*", "\n".join(texts.values()))}
check(seen <= {"LicenseRef-NCL-1.0", "LicenseRef-"}, f"only LicenseRef-NCL-1.0 is used (saw {sorted(seen)})")

# NOTICE is informational: no operative wording (Apache 2.0 Section 4(d)).
for word in ("must not", "may not", "shall", "is void", "terminate"):
    check(word not in notice.lower(), f"NOTICE has no operative term {word!r}")

# Every Part A section reference in the prose resolves to a real section and subsection.
sections = {}
for m in re.finditer(r"^(A\d+)\. .*?(?=^A\d+\. |\Z)", part_a, re.S | re.M):
    sections[m.group(1)] = m.group(0)
check(sorted(sections, key=lambda s: int(s[1:])) == [f"A{i}" for i in range(1, len(sections) + 1)], f"Part A sections are numbered A1..A{len(sections)} without gaps")
for name in ("README.md", "CONTRIBUTING.md", "docs/FAQ.md", "docs/PACKAGING.md"):
    for ref in sorted(set(re.findall(r"\bA\d+(?:\([a-z]+\))*", texts[name]))):
        sec = re.match(r"A\d+", ref).group(0)
        ok = sec in sections
        for sub in re.findall(r"\(([a-z]+)\)", ref):
            ok = ok and f"({sub})" in sections.get(sec, "")
        check(ok, f"{name}: reference {ref} exists in LICENSE")

# The README section table lists every Part A section.
for sec in sections:
    check(f"**{sec}**" in readme, f"README table describes {sec}")

# robots.txt blocks exactly the Anthropic agents named in LICENSE and nobody else.
named = set(re.findall(r"\b(ClaudeBot|Claude-User|Claude-SearchBot|Claude-Web|anthropic-ai)\b", sections.get("A1", "")))
rp = urllib.robotparser.RobotFileParser()
rp.parse(robots.splitlines())
for ua in sorted(named):
    check(not rp.can_fetch(ua, "https://example.org/x"), f"robots.txt blocks {ua}")
for ua in ("Googlebot", "GPTBot", "Bingbot"):
    check(rp.can_fetch(ua, "https://example.org/x"), f"robots.txt allows {ua} (license excludes only Anthropic)")
robots_rules = [l for l in robots.splitlines() if l and not l.startswith("#")]
readme_robots = subprocess.run([sys.executable, str(repo / "tests" / "snippet.py"), str(repo / "docs" / "FAQ.md"), "Blocking crawlers"],
                               capture_output=True, text=True).stdout
check([l for l in readme_robots.splitlines() if l] == robots_rules, "docs/FAQ.md robots block equals extras/robots.txt rules")
check(len(named) == 5, "LICENSE A1 names all five crawler tokens")

tdm = json.loads((repo / "extras" / "tdmrep.json").read_text())
check(isinstance(tdm, list) and all(r.get("location", "").startswith("/") and r.get("tdm-reservation") in (0, 1) for r in tdm),
      "tdmrep.json is a valid TDMRep rule array")

# Relative links in Markdown point at files that exist.
for name, body in texts.items():
    if name.endswith(".md"):
        for link in re.findall(r"\]\(((?!https?:)[^)]+)\)", body):
            path, _, anchor = link.partition("#")
            target = (repo / pathlib.Path(name).parent / path) if path else repo / name
            ok = target.exists()
            if ok and anchor and target.suffix == ".md":
                slugs = {re.sub(r"[^a-z0-9 -]", "", h.strip().lower()).replace(" ", "-")
                         for h in re.findall(r"^#+ (.*)$", target.read_text(encoding="utf-8"), re.M)}
                ok = anchor in slugs
            check(ok, f"{name}: link {link} resolves")

sys.exit(1 if failures else 0)
