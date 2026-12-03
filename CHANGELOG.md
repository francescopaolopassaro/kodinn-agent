# Changelog

## 0.9.9 — 2026-12-03

First release without the beta label.

### New
- **A team of agents with a shared task board**: `team_task` (create / list / claim / update, with an owner and tasks that wait on others), `team_create`,
  `team_delete`, and `agent_send to="*"` to write to the whole team. A free worker takes the next open task by itself.
- **Messages between sessions** on the same machine, between KodinnCli windows and the Kodinn app: `/peers` lists them, `/peers send` writes to one, and the
  model has a `peers` tool. A received message is labelled as coming from another session, never from you. Limits: 8,000 characters, 20 a minute per
  sender, 50 unread. `KODINNCLI_PEERS=0` turns it off.
- **`monitor`**: follows a command running in the background (`run_shell` with `background`) and returns only the new lines, optionally only those matching
  a pattern, instead of rereading the whole output.
- **`--json-schema`** with `-p`: the answer comes back as data. The model gets a `structured_output` tool shaped by your schema; the value is checked
  against it (every mismatch is reported so the model can fix them at once) and returned as `structured_output` in `--output-format json`.
- **`notify`** (a desktop notification when a long job is done or the work waits on you), **`send_file`** (puts a produced file in front of you), and the
  computer stays awake for the whole turn (`KODINNCLI_NOTIFY=0` / `KODINNCLI_AWAKE=0` turn them off).
- **Commands**: `/tag`, `/color`, `/pr`, `/fast`, `/reload-plugins`, `/ide`, `/peers`, `/next`, `/magicdocs`.
- **Comfort**: a suggested next prompt (`/next`), a one-line "while you were away" summary after a pause, short labels for groups of tool calls, and living
  docs. `KODINNCLI_COMFORT=0` turns them off.
- **Eight bundled skills**: simplify, debug, stuck, verify, remember, batch, loop, skillify.

### Changed
- **Waiting is visible in the chat.** A Free Router wait or a provider retry is one line, "⏳ … retrying in 0:42", rewritten every second, not a silent pause.
- **A route that goes silent in the middle of an answer** no longer ends the turn: the request goes out again on the next route (up to three times in a row),
  with a line saying the answer starts over.
- **The model is told about the shell it writes for**, by system: bash on Windows (forward slashes, no `dir`/`copy`), PowerShell, sh on macOS (BSD tools)
  and on Linux (GNU tools). Before, bash on Windows could eat backslashes and create files with broken names.
- A reply that ends announcing a step without taking it ("Now I add the tests:") is nudged once to take it, instead of leaving the screen looking stuck.
- The team and message tools are always available to the model (before, they had to be searched for first).
- The verbose log (`--verbose_log`) now records the Free Router and retry decisions (`freerouter`, `guard`) and the messages between sessions (`peers`).

## 0.9.8 — 2026-11-30

### New
- **Free Router**: a built-in provider (`free-router`) that spreads your requests over the free tiers of several services, with the keys
  you register. It lives in **F8 › Providers** (the `/freerouter` command only opens that page).
  - Per key: Pause / Resume, **Models…** (tick the models you want), Remove, and the reason of the last problem.
  - **Check keys**, **Test with a chat**, a routing strategy and **Update provider list**.
  - A two-step wizard with **Recommend for me**, a registration guide for each service and a check of the key you paste.
  - The router falls back to another route on its own, respects the limits each service declares (`x-ratelimit-*` headers, per-minute and
    per-day quotas, with a 10 % margin on daily limits), waits and retries when the network is down, and keeps pauses and usage in one
    shared database so two windows never fight over the same key.
  - Only free models are used. The catalog is public in the `catalog/` folder of this repository and the app refreshes it by itself,
    verifying its SHA-256.
  - It can be assigned to sub-agents from **/config › Agents** (up to 3 in parallel).
- **`ops` tool — 200+ operations for DevOps work** (git, containers, clusters, cloud CLIs, databases, SSH with `host=`), described in a
  text catalog. Nothing goes through a shell: arguments are passed one by one, values that look like options are refused, and every
  operation is marked read / change / destructive so the permission gate treats it like `run_shell`.
- **`cognition` tool — a memory in four layers** (working, episodic, semantic, procedural), stored as plain `.jsonl` files in
  `<project>/.kodinn/cognition`. Relevant memories are recalled automatically for each message (capped at 3 % of the context window) and
  an episode is saved at the end of a run. `KODINNCLI_COGNITION=0` turns it off.
- **`/sandbox`**: isolated copies of the project (no `.git`, `node_modules`, `bin`, `obj`; at most 600 MB and 60,000 files) where agents
  can work without touching your tree, with a message board between them. Sub-commands: `list`, `open`, `send`, `board`, `diff`, `apply`,
  `close`. Nothing reaches your files until you run `apply`.
- `ops`, `cognition` and `sandbox` are **deferred tools**: only a stub is in the prompt, the full schema loads on demand, so they cost
  nothing until used (also with local models).

### Changed
- **Consecutive reads run in parallel**: up to 8 `read_file` / `glob` / `grep` calls at once; any other tool waits for them first.
- **Sub-agents have no built-in cap** any more; only the provider's own `maxConcurrentAgents` applies (Free Router: 3). Background
  processes: up to 16.
- The **`context_window` line in the log** now says where the window size came from, and a warning appears when the fixed part of the
  prompt takes more than 55 % of the window.

### Fixed
- **`.gitignore` was not applied on Windows** by the job file executor (CRLF and backslashes reached `git check-ignore`).
- **Colleague files could fail to save on Windows** when another process held them: the move is now retried.
- **The context-compaction safety stop never triggered**: the failure counter was reset after every compaction that shortened the text
  even slightly. It now resets only when the context falls under the threshold.

### Tests
- 6,157 tests pass, none fail; 78 are skipped, each with a stated reason (Unix-only, native plugin build, a stale test config).
  New suites cover the operation catalog, the cognitive memory, the sandbox and the Free Router provider.

## 0.9.7 — 2026-11-27

### New
- **Uninstallers**: `uninstall.ps1` (Windows) and `uninstall.sh` (Linux, macOS). They remove the app folder, the `kodinn` and `KodinnCli`
  links and the desktop entry — only what the installer put there. Your configuration and sessions are kept.

### Fixed
- **`npm i -g kodinncli` behind a company proxy**: Node uses its own certificate list, so a proxy that re-signs TLS made the first
  download fail with *self-signed certificate in certificate chain*. The launcher now retries with the system downloader
  (`curl.exe`/PowerShell on Windows, `curl`/`wget` elsewhere), which uses the operating system's trust store.
- **A second download source**: if the site does not answer, the launcher tries the GitHub release of this repository. The SHA-256 is
  still checked on every source, and a file that does not match is discarded.

## 0.9.6 — 2026-11-24

### New
- **Retry on provider errors**: a transient error (network, timeout, 408, 429, 5xx) no longer ends the turn. The agent waits 1, 3 and
  then 5 minutes between up to 10 attempts, with a live countdown, and only then falls back to the next provider in your `failover`
  list. Authentication and policy errors (401, 403) are never retried.
- **Delegation**: the system prompt now asks the agent to launch one sub-agent per piece when there are three or more independent jobs,
  and always to finish a task that changed something with a written summary, never with a bare "done".

### Fixed
- **Compaction with endpoints that report no usage**: the context pressure is now estimated from the text length (characters / 3)
  when the provider returns no token count, so such sessions are compacted instead of overflowing.

## 0.9.5 beta — 2026-11-18

### New
- **Local models keep the whole conversation of a session on disk, one file per session.** Two sessions (or two windows) never share a
  cache file, and a file that is in use is never touched by another run.
- **DesireeIA 0.4.7**, the built-in engine: models with local-attention layers (Spark, Gemma 3) now keep only the window of those layers in
  the cache, so the same 6 GB graphics card holds a context of 32,000 tokens instead of 16,000. The engine also runs Gemma 4 files
  (checked by hand on one model).

### Fixed
- **A local model can no longer end a turn on a broken tool call.** The engine only lets the model write a call that names a declared tool;
  a call that still comes out damaged (missing quote, single backslashes in a Windows path, unbalanced braces, a stray closing tag) is read
  anyway, and when it cannot be read the agent asks the model to send it again, up to three times, instead of showing the raw text as the
  answer.
- Resuming a long session with a local model no longer reads back a cache that does not match the conversation.

## 0.9.4 beta — 2026-11-15

### New
- **Automatic updates**: a daily check of `latest.json`; `/upgrade now` closes the app and updates it through the
  channel it was installed with (install script, Scoop, winget, Chocolatey, Homebrew, npm).
- **Install anywhere**: `install.ps1` (Windows), `install.sh` (Linux, macOS), npm (`npm i -g kodinncli`), Scoop,
  Homebrew, winget and Chocolatey manifests. Packages are checked against their SHA-256.
- **New start-up splash**: the Kodinn logo assembles from its glyphs, then each part lights up.
- **Code intelligence** — the `lsp` tool: definitions, references, hover, symbols and diagnostics from Roslyn (C#),
  TypeScript, Python, Go, Rust, C/C++ and Java language servers.
- **Scheduled prompts** — `cron_create`, `cron_list`, `cron_delete`.
- **Git worktrees** — the `worktree` tool for isolated parallel work.
- `notebook_edit` (Jupyter cells) and `sleep` tools.
- **Browser testing** — the `browser` tool drives Chrome/Edge or attaches to an Electron app.
- Commands: `/vim`, `/statusline`, `/output-style` (explanatory, learning, concise, your own), `/branch`,
  `/rename`, `/add-dir`, `/permissions`, `/files`, `/env`, `/summary`, `/insights`, `/bughunter`,
  `/init-verifiers`, `/feedback`, `/terminal-setup`, `/heapdump`, `/context`, `/doctor`, `/status`, `/copy`,
  `/compact [focus]`, `/review`, `/security-review`, `/pr-comments`, `/commit-push-pr`.
- Deferred tool schemas: rarely used and MCP tools load on demand through `tool_search`, keeping the prompt small.
- Skills: reads Claude Code and OpenCode skill folders too; `/skills market` installs skills from GitHub.
- Driven mode: `--input-format stream-json` lets another program control a session, permission questions included.
- Provider cards: **Ollama server**, **Ollama Cloud**, and **DesireeIA** (the built-in engine).

### Improved
- The bar beside the prompt is **orange whenever the agent may write** (build), red-orange in auto, teal in plan.
- The mode line says **sub-agents on** / **single agent** instead of "fan-out".
- Saving a new default model in the settings applies at once to the sessions that were on the old default.
- File edits show their real diff in the conversation.
- Copying text no longer freezes the screen on Windows.
- `/compact` keeps the conversation when the cloud model fails, moving to the failover model.

## 0.9.3

First public build of Kodinn Agent.
