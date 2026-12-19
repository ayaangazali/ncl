# NCL-1.0 in detail

The full explanation behind the [README](../README.md). Section numbers (A1–A10) refer to Part A of [`LICENSE`](../LICENSE).

## What each section of the license says

| Part | Content |
|---|---|
| Preamble | Says that Part B applies subject to Part A, that Part A only narrows Part B, and that Part A wins where the two conflict. Also says this is **not** the Apache License. |
| **A1** Definitions | Makes "This License", "the License" and "License" mean Parts A and B together, everywhere they appear, including inside Part B. Extends "Work" to research, prose, documentation, benchmarks, datasets, weights, prompts and configurations. Defines *Anthropic*, *Affiliate* and *Excluded Party*. An Affiliate is any entity in a control relationship with Anthropic, using Apache's own "Legal Entity" control test: power to direct management by contract or otherwise, 50% or more of shares, or beneficial ownership. Excluded Party status is decided at the time of each act. An entity that becomes an Affiliate loses its rights and must delete the Work and the datasets and model weights derived from it. |
| **A2** No grant | An Excluded Party is never "You". It gets no §2 copyright license, no §3 patent license, and no implied or estoppel rights. Any grant to it, by anyone, is void. The exceptions are a permission under A9, the processing allowed by A6(c), and licenses A8 preserves. |
| **A3** Reservation / TDM | Reserves every use against Excluded Parties: crawling, training, fine-tuning, RL, distillation, evaluation, benchmarking, synthetic data, algorithmic or compute-multiplier research, internal research. This is the express opt-out under DSM Art. 4(3). |
| **A4** Redistribution | Every copy must ship both parts. License notices must name NCL-1.0 and never "Apache-2.0" alone. Derivative works, including weights, datasets and benchmarks, stay under Part A, and §4's "different terms for your modifications" cannot let Anthropic in. §4(d) attribution notices must be carried into derivative works, but your obligations under Part A do not depend on `NOTICE`. |
| **A5** Contributions | Contributions come in under the full NCL-1.0 (closes the §5 "no additional terms" gap). A contributor can opt out in writing, and the maintainer may then decline the contribution. |
| **A6** No pass-through | You must not knowingly hand the Work, or datasets and weights made from it, to an Excluded Party. Publishing it publicly is fine. Independent users may use any tools, including Anthropic's. The provider may only process the Work transiently to serve that user; it may not retain or train on it, and the user cannot opt it in. |
| **A7** Termination | A breach of Part A ends the breaching party's rights. Compliant downstream recipients keep theirs. Non-excluded parties can cure an unintentional breach within 30 days of written notice. Apache's §3 patent termination still applies on top. |
| **A8** Scope | Earlier releases under plain Apache 2.0 stay Apache 2.0. Third-party material keeps its own license. |
| **A9** Separate permission | You may still license Anthropic separately, but only in a separate signed writing that refers to NCL-1.0 and names the party, and only for copyright you own or are authorized to license. Not enforcing the license is not a waiver. |
| **A10** Severability | If a provision fails, everything else stands, and Anthropic still gets nothing beyond A6(c). |
| **Part B** | The Apache License 2.0, byte-identical to <https://www.apache.org/licenses/LICENSE-2.0.txt>. |

[`NOTICE`](../NOTICE) names the license and points to Part A. It is informational only, as Apache §4(d) itself states. The rider binds because it is part of `LICENSE`, not because of `NOTICE`.

## Who is excluded

- **Excluded:**
  - Anthropic, PBC, its successors and assigns, and every Affiliate (control by contract, 50%-or-more ownership, or beneficial ownership).
  - Their officers, directors, employees, contractors and agents, **while acting for them**.
  - Any crawler, pipeline, model, product or service they run, **to the extent it works for their benefit**.

  The exclusion covers code, research, prose, documentation, benchmarks, datasets, weights, prompts and configurations.
- **Not excluded:** everyone else, with Apache 2.0 permissions subject to Part A's conditions (A4, A6, A7).

## Edge cases

| Situation | Result |
|---|---|
| You use Claude, Claude Code or another Anthropic product to work on NCL-1.0 code in your own project | Allowed (A6(c)). Anthropic may process the code transiently to serve you, and nothing more. It may not retain, train on, evaluate on or distill from it. Your training opt-in settings cannot grant that right. |
| An Anthropic employee contributes to an NCL project on personal time, for their own purposes | Not an Excluded Party at that moment (A1(g)). |
| The same person uses the Work for Anthropic | Excluded (A1(f)(ii)). |
| Your company, an NCL licensee, is acquired by Anthropic | Becomes an Excluded Party on acquisition. Its rights end then, and it must delete the Work and derived datasets and weights (A1(g)). Copies it already passed to others stay licensed (A1(g)); Part B grants come from each Contributor directly. |
| Anthropic gets the Work through a third party's sublicense | Void (A2). The third party is also in breach (A6(a)). |
| Anthropic downloads an older release you published under plain Apache-2.0 | Allowed. Earlier grants are not revoked (A8(a)). |
| A licensee trains a model on NCL-1.0 code and gives the weights to Anthropic | Breach: a licensee may not knowingly provide weights or datasets made from the Work to an Excluded Party, whether or not training needed a license (A6(d)). Publishing them publicly is not by itself a breach (A6(b)). Enforcing this against someone who never accepted the license depends on local copyright law. |
| Your repo is public on GitHub, npm, PyPI and similar | Hosting is not a breach (A6(b)). The license is a legal reservation and does not stop crawling technically. |
| You want to let Anthropic use it after all | Give Anthropic a separate signed permission that refers to NCL-1.0 and names it (A9). The public license does not change. |

## Redistributing and forking

Anyone who redistributes NCL-1.0 work, in source or binary form, modified or not:

1. Ships the **whole** `LICENSE`, both parts (A4(a), Apache §4(a)).
2. Keeps all copyright, patent, trademark and attribution notices, and carries the `NOTICE` attribution notices into derivative works (§4(c)–(d), A4(d)).
3. Marks files they changed with a prominent notice (§4(b)).
4. Labels the work `LicenseRef-NCL-1.0`, never just `Apache-2.0` (A4(b)).
5. Does not provide the Work to an Excluded Party (A6(a)).

Forks stay under NCL-1.0. A fork may license its own new code on any terms, but those terms can never give an Excluded Party rights in the NCL-1.0 Work or the parts derived from it (A4(c)).

## Applying NCL-1.0 to existing code

| Your situation | What you can do |
|---|---|
| Code you wrote and fully own | License it under NCL-1.0. Releases already published under other terms keep those terms (A8(a)). |
| Your project, previously Apache-2.0, with outside contributors | Their contributions were licensed to you under Apache-2.0, so you cannot narrow their grants. Relicense only what you own. For the rest, get each contributor's written consent or rely on a CLA that allows relicensing. Until then, the mixed project is NCL-1.0 for your parts and Apache-2.0 for theirs. |
| Someone else's Apache-2.0 project | You cannot put the rider on their code: upstream's grants are irrevocable, and Anthropic can always get the code from upstream. You can license **your modifications** under NCL-1.0 (Apache §4, last paragraph). Keep upstream's `LICENSE` and `NOTICE`, mark changed files, and list the upstream material in `NOTICE` as third-party Apache-2.0 (A8(b)). |
| MIT, BSD or ISC code from others | The same rule applies: their code keeps their license and notices. NCL-1.0 covers only what you add. |
| GPL code | Not compatible. GPLv3 forbids further restrictions such as Part A, and GPLv2 is already incompatible with Apache-2.0. Do not combine NCL-1.0 code with GPL code in one distribution. |

Never strip upstream MIT, Apache-2.0, BSD or GPL notices from third-party code or forks.

## Dual licensing

Do **not** offer `Apache-2.0 OR LicenseRef-NCL-1.0`. With a choice of licenses, Anthropic would simply pick Apache-2.0. Separate written deals with named parties are fine (A9). So is a commercial license for others, provided it also excludes Anthropic.

## Contributions

[`CONTRIBUTING.md`](../CONTRIBUTING.md) tells contributors that their pull requests come in under NCL-1.0, Parts A and B (A5). Copy it into your project. Apache §5 already defaults inbound contributions to "this License", and A1(b) defines that as the whole NCL-1.0.

## Blocking crawlers on your own sites (optional)

`robots.txt` and HTTP headers only work on hosts you control. They do nothing for GitHub-hosted repositories, including `*.github.io`, because GitHub controls those hosts. For repos, the protection is the `LICENSE` text and the SPDX identifier.

For your own websites and docs, [`extras/robots.txt`](../extras/robots.txt) blocks the user agents Anthropic documents publicly, plus two legacy tokens, and leaves every other crawler alone:

```text
User-agent: ClaudeBot
User-agent: Claude-User
User-agent: Claude-SearchBot
Disallow: /

User-agent: Claude-Web
User-agent: anthropic-ai
Disallow: /

User-agent: *
Allow: /
```

- **ClaudeBot** collects content that may be used for training.
- **Claude-User** fetches pages when a user asks.
- **Claude-SearchBot** indexes pages for search.

Serve one file per host and subdomain. It affects future crawling only.

This is close to the license but not identical to it:
- **Stricter:** `Claude-User` also serves fetches that independent users request, which A6(c) allows. Remove the `Claude-User` line if you want those fetches to work.
- **Narrower:** the license covers Anthropic systems that `robots.txt` cannot name.

[`extras/headers.md`](../extras/headers.md) covers the broader signals: TDMRep `tdm-reservation`, the IETF aipref `Content-Usage` draft, Spawning `ai.txt`, `noai`, and why `llms.txt` is not an opt-out. Those signals cannot name one company, so they reserve rights against **everyone**. That is stricter than NCL-1.0, so use them only if that is what you want.

## Legal notes

- **Source-available, not open source.** The [Open Source Definition](https://opensource.org/osd) forbids discriminating against persons or groups (§5) and restricting fields of endeavor (§6). NCL-1.0 is therefore not OSI open source and not FSF free software. Registries, Linux distributions and corporate policies that require an OSI license may refuse it.
- **Not the Apache License.** The ASF says a modified license is a new license and must not use "Apache" in its name. NCL-1.0 therefore has its own name, leaves the Apache text untouched in Part B, and keeps every added condition in Part A. The ASF has not endorsed NCL-1.0.
- **How tools will see it.** GitHub shows the license as "Other". pkg.go.dev shows limited information. Some license scanners will flag it as unknown. All of that is expected. Do not rearrange `LICENSE` to get an "Apache-2.0" badge; that would misreport the license.
- **Enforceability.** Restrictions on parties who never accepted a license, and TDM reservations, are untested in many jurisdictions. EU AI Act Art. 53(1)(c) requires providers of general-purpose AI models to have a policy to identify and respect Art. 4(3) reservations, which gives A3 weight in the EU.
- **Not legal advice.** NCL-1.0 comes as-is, with no legal representation. Ask qualified counsel if you need formal advice for your jurisdiction.

## What the installer does

The script makes these changes:

1. It downloads `LICENSE` and `NOTICE`.
2. It checks that Part B is byte-identical to the Apache License 2.0 (SHA-256 `cfc7749b…3d30`).
3. It writes your name and the current year into the copyright line.
4. It writes the files.
   - If you already have a `LICENSE` under another license, the script **refuses** unless you pass `--force`. With `--force`, it saves the old file as `LICENSE.bak` (or `LICENSE.bak.1`, `.2` and so on; it never overwrites a backup).
   - If you already have a `NOTICE`, the NCL-1.0 notice is **appended** to it, because Apache 2.0 §4(d) requires upstream attribution notices to be kept.

If a download or check fails, nothing in your project changes. Before writing, the script checks that every target can be written. Each file is then replaced atomically. If a write still fails partway through, for example on a full disk, the script stops with an error that names what was written, and running it again finishes the job.

Running the script again with the same name and year changes nothing. To change the name or year on an existing NCL-1.0 `LICENSE`, pass `--force`. The old file is backed up and both files are updated together. Without `--force`, the script refuses, so that an upstream author's copyright line in a fork is never replaced silently.

**Do not run the installer in a fork of someone else's project.** Their code stays under their license; follow [Applying NCL-1.0 to existing code](#applying-ncl-10-to-existing-code) instead.

| Option | Effect |
|---|---|
| `--year 2024` or `--year 2019-2026` | Sets the copyright year instead of the current year. |
| `--force` | Replaces an existing `LICENSE` that is not NCL-1.0, or changes the holder or year on an existing NCL-1.0 one. The old file is backed up first. |
| `--reuse` | Also writes `LICENSES/LicenseRef-NCL-1.0.txt` for [REUSE](https://reuse.software/) compliance. |
| `NCL_BASE=<url>` (environment) | Fetches from a mirror or a local `file://` copy instead of GitHub. |

You should read a script before piping it to `sh`. [`install.sh`](../install.sh) is a short `sh` script. It needs `curl`, `awk`, `shasum` or `sha256sum`, `mktemp`, and standard utilities (`grep`, `cmp`, `cp`, `mv`, `cut`, `date`). You can also install manually:

```bash
curl -fsSLO https://raw.githubusercontent.com/ayaangazali/ncl/main/LICENSE
curl -fsSLO https://raw.githubusercontent.com/ayaangazali/ncl/main/NOTICE
# then change "Copyright 2026 ayaangazali" in both files to your own year and name
```
