# Design: `aplaceforallmystuff/marketplace` — Jim Christian's Claude Code plugin marketplace

- **Date:** 2026-08-18
- **Status:** Approved design, pending spec review
- **Owner:** Jim Christian (`aplaceforallmystuff`)

## Context

A YouTube viewer (`@franks1549`) asked, under the *"Stop Copying Claude Code
Skills Blindly"* video, why Jim has people copy or clone his skills instead of
making the repo "a Claude marketplace." The exchange revealed a conflation of
two different things:

1. **Claude's curated marketplace** — Anthropic's official, gated directory.
2. **A plugin marketplace repo** — any GitHub repo containing
   `.claude-plugin/marketplace.json`. Anyone installs from it with
   `/plugin marketplace add <owner>/<repo>`. No approval, no Anthropic
   involvement.

Jim does not need (1) to stop making viewers copy/clone. He needs (2). This
design delivers (2).

## Goal

Publish a marketplace so a viewer can run one command —
`/plugin marketplace add aplaceforallmystuff/marketplace` — then
`/plugin install <name>`, instead of manually copying skill files.

## Non-goals

- Getting listed in Anthropic's curated marketplace.
- Packaging MCP servers (`mcp-*` repos). Deferred to a later phase.
- Any change that duplicates skill code or creates a second codebase to
  maintain.
- Pushing to GitHub or creating repos on Jim's behalf. This work stops at a
  validated local state; Jim performs all pushes.

## Chosen model: thin aggregator (obra's actual pattern)

Investigation of `obra/superpowers-marketplace` (1,214★) showed the reference
implementation is **not** a monorepo. The marketplace repo contains only
`marketplace.json`, `README.md`, and `LICENSE` — zero skill code. Its manifest
lists 10 plugins, each with a `source` pointing to a **separate GitHub repo** by
URL, with a pinned `version` and `strict: true`.

Jim's ~30 existing standalone skill repos already match this shape. Therefore:

- The marketplace repo is a **thin aggregator**. It holds no skill code.
- Each skill stays in its **own existing repo** — the single source of truth.
- Nothing is duplicated, mirrored, or archived. There is no second codebase.

This directly resolves the "I don't want to maintain two codebases" constraint:
each skill lives in exactly one place, and the marketplace only references them.

## Architecture

### Marketplace repo layout

```
marketplace/
├── .claude-plugin/
│   └── marketplace.json     # lists every plugin by git URL
├── README.md                # one-line install + catalog table
├── LICENSE                  # MIT
└── docs/specs/              # this design
```

### `marketplace.json` shape

```json
{
  "name": "jim-christian",
  "owner": { "name": "Jim Christian", "email": "hello@jimchristian.net" },
  "metadata": {
    "description": "Jim Christian's Claude Code skills, agents, and commands",
    "version": "1.0.0"
  },
  "plugins": [
    {
      "name": "claude-agent-borg",
      "source": { "source": "url", "url": "https://github.com/aplaceforallmystuff/claude-agent-borg.git" },
      "description": "Analyze external Claude setups and assimilate the best features. Resistance is futile.",
      "version": "1.0.0",
      "strict": true
    }
  ]
}
```

- `name` is an identifier (the label Claude Code displays), independent of the
  repo/owner handle.
- Each plugin's `source.url` points at its standalone repo.
- `version` is pinned per plugin. `strict: true` enforces manifest validation.

### Per-plugin `plugin.json`

Each listed repo gains `.claude-plugin/plugin.json`:

```json
{
  "name": "claude-agent-borg",
  "description": "...",
  "version": "1.0.0",
  "author": { "name": "Jim Christian", "email": "hello@jimchristian.net" }
}
```

## Plugin roster (v1 — 14 plugins)

Ordered so returning viewers find video-featured skills first.

### Tier 1 — featured in Jim's YouTube videos

| Plugin | Type | Video | Restructure |
|---|---|---|---|
| `claude-agent-borg` | agent | "Stop Copying Skills Blindly" (the comment's video) | add plugin.json |
| `claude-lessons-learned` | skill | "Best Debugging Skill: Lessons Learned" | add plugin.json |
| `daily-patterns-pack` | skill + agent | "3 Weeks of Daily Notes Built My AI Agents" | add plugin.json |

### Tier 2 — other public skills

| Plugin | Type | Restructure |
|---|---|---|
| `the-antislop` | skill | bare `SKILL.md` → `skills/antislop/SKILL.md` + plugin.json |
| `claude-think-first` | skill | add plugin.json |
| `claude-voice-analyzer` | skill | add plugin.json |
| `claude-voice-editor` | skill | add plugin.json |
| `claude-draft-reviewer` | agent | add plugin.json |
| `claude-creation-guard` | skill | add plugin.json |
| `claude-ecosystem-health` | skill | add plugin.json |
| `claude-rfu-audit` | skill | add plugin.json |
| `osint-profile` | skill | bare `SKILL.md` → `skills/osint-profile/SKILL.md` + plugin.json |
| `claude-art-skill` | skill | add plugin.json |
| `wisdom-pack` | commands | add plugin.json (already has `commands/`) |

## Excluded from v1 (with reason)

| Repo | Reason |
|---|---|
| `cheaters-generator` | Web app, not a Claude Code skill |
| `past-framework`, `shape-framework` | Prose prompting frameworks, no skill file |
| `metric-mandate-claude` | Framework; dropped with the others for v1 |
| `minervia-starter-kit` | Low recognition; not worth a catalog slot |
| `signal-starter-kit` | Reserved as a Signal Over Noise reader freebie |
| `claude-slop-detector` | Duplicate of `the-antislop`; list one canonical antislop |
| `mcp-*` servers | MCP packaging deferred to a later phase |

## Per-repo normalization work

For each of the 14 repos:

1. Confirm the current layout (skill vs agent vs commands).
2. Where the repo is a bare root `SKILL.md`, move it to `skills/<name>/SKILL.md`.
3. Add `.claude-plugin/plugin.json` with name, description, `version` `1.0.0`,
   and author.
4. Confirm no private coupling (vault paths, Notion IDs, Cerebro references)
   leaks into the public content. Run `sanitize-for-publish` before any push.

The repos are already public and sanitized; step 4 is a re-check, not a rewrite.

## Validation

- Run `claude plugin validate . --strict` against the marketplace repo.
- Confirm each `source.url` resolves and each pinned `version` matches the
  target repo's `plugin.json`.

## Publishing handoff

This work ends at a validated local state. Jim then:

1. Creates the public repo `aplaceforallmystuff/marketplace` and pushes it.
2. Pushes the `plugin.json` (and any restructure) to each of the 14 skill repos.
3. Tests the install: `/plugin marketplace add aplaceforallmystuff/marketplace`.

The agent does not push, create repos, or publish, per Jim's publish rules.

## Future phases (not v1)

- Package `mcp-*` servers as MCP plugins (like obra's `private-journal-mcp`).
- Add a `dev` entry pointing at a branch for pre-release testing (obra's
  `superpowers-dev` pattern).
- Reconsider bundling (a curated starter plugin) once the flat catalog proves
  out.

## Risks and caveats

- **Version drift:** pinned `version` in `marketplace.json` must track each
  repo's `plugin.json`. Bump both together.
- **No mirroring needed:** because nothing is duplicated, there is no subtree
  split or archive step, and none of the double-maintenance risk that a monorepo
  would introduce.
- **YouTube discovery only:** the marketplace name shown in Claude Code comes
  from `marketplace.json`, not the handle — so the long `aplaceforallmystuff`
  handle in the install command is the only rough edge, and it is cosmetic.
