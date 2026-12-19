# Print the first fenced code block under the README heading that starts with argv[2].
# Copyright 2026 ayaangazali
# SPDX-License-Identifier: LicenseRef-NCL-1.0
import re
import sys

readme, heading = sys.argv[1], sys.argv[2]
text = open(readme, encoding="utf-8").read()
m = re.search(r"^#{2,4} " + re.escape(heading) + r".*?$\n(.*?)^```[a-z]*\n(.*?)^```", text, re.S | re.M)
if not m:
    sys.exit(f"snippet.py: no code block under heading {heading!r}")
sys.stdout.write(m.group(2))
