---
name: mcp-switch
description: Set up or switch an MCP provider's account profile for a project. Stores named profiles — a work Linear workspace and a personal one, two Notion accounts, two Sentry orgs — per project, so every worktree shares the same account. Use when the user asks to set up, configure, or connect an MCP provider for a project, switch which account a provider points at, create or add a new profile, update or edit an existing profile, save or capture the current server config as a profile, list or show available profiles, remove or delete a profile, or check which profile is active.
---

# mcp-switch

Named profiles per MCP provider, stored and activated per project. Run
everything from the project directory:

```
python3 <skill-dir>/switch.py <command>
```

## Commands

```
switch.py setup <provider> <profile> [--url <url>] [-H "Name: value"] [--transport http|sse] [--server <name>]
switch.py setup <provider> <profile> --json '<server json>'
switch.py list [provider]                       profiles, active marker, live status
switch.py use <provider> <profile>              activate a profile for this project
switch.py add <provider> <profile> --url <url> [-H "Name: value"] [--transport http|sse] [--server <name>]
switch.py add <provider> <profile> --json '<server json>'
switch.py save <provider> <profile> --from <server> [--server <name>]   capture a configured server
switch.py rm <provider> <profile>               delete a profile from the store
```

`setup` combines `add` + `use` in one step — the go-to command when setting up
a provider for the first time. For known providers (`excalidraw`, `figma`,
`granola`, `linear`, `notion`, `sentry`, `slack`), the URL is filled in
automatically; for anything else, pass `--url` or `--json`.

`--server` names the server the profile registers as, on both `add` and `save`;
it defaults to `<provider>-<profile>` on `add` and to the captured server's own
name on `save`. `rm` refuses to delete the profile that is currently active —
switch to another one first, or unregister it by hand.

**`save` does not capture headers or env.** `claude mcp get` does not print
them, so a profile captured from a server that used an API-key header or an
environment variable is an incomplete copy. Put them back before activating it:
`switch.py add <provider> <profile> --url <url> -H "Name: value"`, or edit the
profile JSON.

`save` only writes the profile — it never activates it, and never touches the
captured server. Since that server is already registered under the name the
profile will use, activating the profile means replacing it, and `use` refuses
to do that on its own. Complete the profile first, then:

```
claude mcp remove <server> -s local
switch.py use <provider> <profile>
```

## Where things live

```
~/.claude/mcp/<project>/
  state.json                   active profile per provider, keyed by project
  <provider>/<profile>.json    the server JSON, plus an optional "server" name
```

`<project>` is the main repository's directory name. Both halves are **per
project**: a repo's worktrees and subdirectories share one set of profiles and
one active profile per provider. That is not a choice — `claude mcp add-json -s
local` files every registration under the main repository root, whichever
directory it is run from, so one repo cannot hold two live accounts for the same
provider at once.

## Two things to tell the user every time

1. **A switch needs a reconnect.** MCP servers load at session start. After
   `use`, the user runs `/mcp` (or restarts the session) for it to take effect.
2. **Auth may need one browser round-trip.** Each profile owns its own server
   name, so credentials normally survive a switch. When they do not, `use`
   prints the exact command: `claude mcp login <server>`.

## Setting up a provider for the first time

```
switch.py setup linear work
claude mcp login linear-work        # once, in an interactive terminal
```

For known providers the URL is automatic. For others, pass it:

```
switch.py setup notion acme --url https://mcp.notion.so/mcp
```

## Adding a second account

```
switch.py setup linear personal
claude mcp login linear-personal    # once, in an interactive terminal
```

Then switching later is one command plus `/mcp`.

## Limits worth stating up front

- **claude.ai connectors cannot be switched.** A connector's account is set in
  claude.ai settings, not on disk. If one is live on the same host as the active
  profile, `use` warns that both sets of tools are visible.
- **One active profile per provider per project**, because local scope is
  keyed on the main repository root.
- The skill never touches stored credentials — no `logout`, no keychain access.
- Everything is written to **local scope** (`-s local`), never user or project scope.

## Tests

```
./run_tests.sh
```
