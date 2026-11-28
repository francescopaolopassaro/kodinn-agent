# Provider catalog

The list of free-tier AI providers and models used by the Free Router in Kodinn and KodinnCli. Both apps download it by themselves, so a new provider or a changed limit reaches users without an app update.

## Files

| File | What it holds |
|---|---|
| `index.json` | Catalog `version`, update date, counts, and the SHA-256 of every other file. Fetched first. |
| `providers.json` | One entry per provider: transport, base URL, whether a key is needed, sign-up guide, trust level, last check result, summary of its free models. |
| `models.json` | The free models: limits, context window, and what each one can do. |

URL used by the apps:

```
https://raw.githubusercontent.com/francescopaolopassaro/kodinn-agent/main/catalog/index.json
```

## How the apps update themselves

1. Download `index.json` (at start-up, then every 12 hours).
2. If its `version` is not newer than the one in use, stop. Versions are compared segment by segment as numbers (`2026.11.28.2` is newer than `2026.11.28.1`).
3. Otherwise download `providers.json` and `models.json` and check each file against the SHA-256 in the index.
4. Only if every check passes, install the new files atomically. A failed or partial download never replaces a working catalog.

Only `https` addresses are accepted, and the catalog never moves back to an older version. The apps also ship a copy of the catalog inside the program, used until a newer one has been downloaded.

On top of this catalog, each app reads the model list of every provider the user has connected (`GET /models`) and keeps only the models that are really free, so the catalog can be a little behind without breaking anything.

## `providers.json`

| Field | Meaning |
|---|---|
| `id`, `name` | Stable id and display name. |
| `transport` | `openai` for an OpenAI-compatible API, `native` otherwise. Only `openai` providers are routed today. |
| `kind` | `chat`, `search`, `speech`, `media`, `vision` or `decision`. |
| `baseUrl` | API root. `{name}` placeholders are filled from the key's settings (for example `{accountId}`). |
| `requiresKey` | `false` when the provider works without a key. |
| `settings` | Extra values needed besides the key. |
| `signup` | Sign-up help: `url`, `keyUrl`, `needsCard`, `needsPhone`, `noSignup`, a `free` note and numbered `steps`. Texts are objects with an `en` and an `it` entry. |
| `trust` | `official` (the model maker or a cloud), `gateway` (a well-known aggregator), `community` (an unofficial third-party gateway: prompts pass through an intermediary). |
| `warning` | Text shown before connecting: unofficial gateways, and free tiers that may log or train on prompts. |
| `access` | Result of the last check: `public-list` (model list readable without a key), `key-required` (alive, a key is needed to read it), `unreachable`, `rate-limited`, `other`. |
| `checked` | Date of that check (`yyyy-MM-dd`). |
| `capabilities` | Counts of free models: total, agentic, with images, with video, chat only. |

## `models.json`

| Field | Meaning |
|---|---|
| `provider`, `id`, `name` | The model. |
| `intelligenceRank`, `speedRank` | Order the router starts from (1 = first). A starting hint, not a benchmark; real quotas decide in use. |
| `limits` | `rpm`, `rpd`, `tpm`, `tpd`: requests and tokens per minute and per day, `null` when unknown. |
| `contextWindow` | Tokens. |
| `tools` | The model declares tool calling. |
| `toolsVerified` | `true` when a real request with a tool produced a correct tool call, `false` when the provider refused tools, `null` when never tested. |
| `vision`, `video`, `reasoning` | Reads images, reads video, reasons. |
| `source` | `live` when read from the provider's own model list, `baseline` when carried over from the starting data and not re-checked. |

A model is **agentic** when it supports tool calling (and has not failed the test), **video** or **vision** when it reads them and has no tools, otherwise **chat only**.

## Keeping it honest

- "Free" is decided from what the provider itself publishes (an explicit free flag, a free tier, or a price of zero), and only when nothing else exists, from a `:free` or `-free` suffix in the model name.
- Providers that need a key to list their models keep their previous data and are marked `key-required`; they are not re-verified until someone connects a key.
- Tool-calling checks are real requests; they were run only on providers reachable without a key.
