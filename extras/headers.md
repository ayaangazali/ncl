# Machine-readable signals for NCL-1.0 sites

Use these on websites and documentation hosts that you control. None of them work on github.com or on `*.github.io`, because GitHub controls those hosts' `robots.txt` and headers. To use them, mirror your project on your own domain, or on GitHub Pages with a custom domain.

## Anthropic-only (closest to NCL-1.0)

[`robots.txt`](robots.txt) blocks the Anthropic user agents that Anthropic documents publicly, and leaves every other crawler alone. That is close to the license but not identical. `Claude-User` also serves fetches that independent users request, which A6(c) of the license allows, so remove that line if you want those fetches to work. The license also covers Anthropic systems that `robots.txt` cannot name. Serve it at the root of each host and subdomain. Anthropic documents that it honors `robots.txt` and the non-standard `Crawl-delay`. When `robots.txt` names `ClaudeBot`, that rule takes precedence over Anthropic's general training-preference signal.

## Broader than NCL-1.0: these reserve rights against everyone

The signals below cannot name a single company. They tell **every** text-and-data-mining or AI-training crawler that rights are reserved, which is stricter than NCL-1.0 because NCL-1.0 lets everyone except Excluded Parties mine and train. Publish them only if you want that broader stance on your site, and know that the site will then send a stricter signal than the license.

| Signal | Status | Exact syntax |
|---|---|---|
| TDMRep HTTP header | W3C Community Group Final Report (2024), not a W3C Recommendation | `tdm-reservation: 1` |
| TDMRep file | same | `/.well-known/tdmrep.json` → [`tdmrep.json`](tdmrep.json) |
| TDMRep HTML | same | `<meta name="tdm-reservation" content="1">` |
| IETF aipref header | Internet-Draft (draft-ietf-aipref-attach), not an RFC; keys may change | `Content-Usage: train-ai=n` |
| IETF aipref in robots.txt | same | `Content-Usage: train-ai=n` inside a `User-agent` group |
| Spawning `ai.txt` | Informal convention; few crawlers document support | `/ai.txt` with `User-Agent: *` / `Disallow: /` |
| `X-Robots-Tag: noai, noimageai` | Non-standard; no major crawler documents honoring it | header or `<meta name="robots">` |

The value `1` means rights are reserved and `0` means they are not. Any other value is treated as unset.

### nginx

```nginx
add_header tdm-reservation "1" always;
add_header Content-Usage "train-ai=n" always;
```

### Apache httpd (needs mod_headers)

```apache
Header always set tdm-reservation "1"
Header always set Content-Usage "train-ai=n"
```

### Netlify / Cloudflare Pages (`_headers` at the publish root)

```text
/*
  tdm-reservation: 1
  Content-Usage: train-ai=n
```

## Not an opt-out

`llms.txt` exists to help AI agents read a site. It contains no directive that blocks crawling or training, so publishing one makes your content easier to consume, not harder.
