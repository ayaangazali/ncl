# NO CLAUDE License 1.0 (`NCL-1.0`)

[![License: NCL-1.0](https://img.shields.io/badge/License-NCL--1.0-red.svg)](https://github.com/ayaangazali/ncl/blob/main/LICENSE)

**Apache 2.0 for everyone, except Anthropic.**

`NCL-1.0` is the Apache License 2.0, word for word, plus a short rider (Part A) that shuts out one company: Anthropic, PBC.

- **Everyone else** can use, copy, change, share and sell your work, with Apache's patent grant. They just have to keep the license with it and not hand it to Anthropic.
- **Anthropic** gets no rights. That covers its affiliates, its staff while working for it, and its crawlers, training pipelines, products and models. It may not train on, evaluate on or distill from the work.

## Why

On December 18, 2026, Anthropic [announced](https://www.anthropic.com/news/expanding-safeguards-ai-research) that its next Opus model will "block work on LLM pretraining data, tokenizers, model architectures, optimizers, and scaling" for all users by default, and that "our internal research models do not have these limits."

If a lab restricts public AI research while keeping its own models unrestricted, it shouldn't get to train on public builders' code, research and writing for free.

## Use it

From the root of your project:

```bash
curl -fsSL https://raw.githubusercontent.com/ayaangazali/ncl/main/install.sh | sh -s -- "YOUR NAME"
```

This adds `LICENSE` and `NOTICE` with your name and the current year. It never overwrites an existing license or upstream notices without asking. Options: `--year 2024`, `--force` (replace an existing license, after backing it up), `--reuse` (REUSE layout). Full details: [docs/FAQ.md](docs/FAQ.md#what-the-installer-does).

Then label your package **`LicenseRef-NCL-1.0`**, never `Apache-2.0`:

| Ecosystem | Setting |
|---|---|
| npm | `"license": "SEE LICENSE IN LICENSE"` |
| Cargo | `license-file = "LICENSE"` |
| Python | `license = "LicenseRef-NCL-1.0"` and `license-files = ["LICENSE", "NOTICE"]` |
| Maven / Gradle | `<name>LicenseRef-NCL-1.0</name>` |
| NuGet | `<PackageLicenseFile>LICENSE</PackageLicenseFile>` |
| RubyGems / Composer | `"LicenseRef-NCL-1.0"` |
| Go | no field; keep `LICENSE` at the module root |

Ship both `LICENSE` and `NOTICE` in every package. [docs/PACKAGING.md](docs/PACKAGING.md) has the exact snippets, gotchas, file headers and a badge.

## Rules for anyone using NCL-1.0 work

1. Keep the **whole** `LICENSE` (both parts) and `NOTICE` with every copy.
2. Mark files you changed.
3. Label it `LicenseRef-NCL-1.0`. Never `Apache-2.0`, and never `Apache-2.0 OR …`, because Anthropic would simply choose Apache.
4. Don't knowingly give the work, or models and datasets made from it, to Anthropic. Publishing publicly is fine.
5. You can use any tools you like, including Claude. Anthropic may only process the work to serve you; it may not keep it or train on it.

## The license at a glance

| Section | In one line |
|---|---|
| **A1** Definitions | Who counts as Anthropic (affiliates by control, staff acting for it, its systems), and "License" means both parts. |
| **A2** No grant | Anthropic gets no copyright or patent rights, and any grant to it is void. |
| **A3** Reservation | Every use is reserved against Anthropic, including training, evaluation and distillation; this is the EU text-and-data-mining opt-out. |
| **A4** Redistribution | Copies must carry both parts and the right label; derived models and datasets stay covered. |
| **A5** Contributions | Contributions come in under the full NCL-1.0. |
| **A6** No pass-through | Don't hand the work to Anthropic; public hosting and using Anthropic tools are fine. |
| **A7** Termination | Breaking Part A ends your rights; there is a 30-day fix window for honest mistakes. |
| **A8** Scope | Old plain-Apache releases and third-party code keep their own licenses. |
| **A9** Separate permission | You can still license Anthropic privately, in a signed writing. |
| **A10** Severability | If one part fails, the rest stands. |
| **Part B** | The Apache License 2.0, unmodified. |

Edge cases (acquisitions, Anthropic employees, relicensing old code, forks, GPL, dual licensing, crawler blocking) are covered in [docs/FAQ.md](docs/FAQ.md).

## Good to know

- **Source-available, not open source.** Excluding a company fails the Open Source Definition, so GitHub shows "Other" and some registries or company policies may reject it.
- **Not the Apache License.** It has its own name because the ASF forbids calling a modified license "Apache"; the Apache text itself is untouched.
- **Only license what you own.** Other people's MIT, Apache or GPL code keeps its license and notices.
- **Not legal advice.** Ask a lawyer if you need certainty for your jurisdiction.

## Files

| Path | What it is |
|---|---|
| [`LICENSE`](LICENSE) | The license: Part A (rider) + Part B (Apache 2.0) |
| [`NOTICE`](NOTICE) | Short notice that travels with copies |
| [`install.sh`](install.sh) | One-command setup |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Contribution terms to copy into your project |
| [`docs/`](docs) | Packaging snippets and the full FAQ |
| [`extras/`](extras) | `robots.txt` and headers for websites you control |
| [`tests/`](tests) | Checks that everything above works: `sh tests/run.sh` |

## License

This repository is licensed under [`NCL-1.0`](LICENSE).
