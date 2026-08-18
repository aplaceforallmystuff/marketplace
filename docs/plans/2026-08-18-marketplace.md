# Jim Christian Marketplace Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Publish a thin-aggregator Claude Code plugin marketplace so viewers install Jim's skills with one command instead of copying files.

**Architecture:** A new repo `aplaceforallmystuff/marketplace` holds only `.claude-plugin/marketplace.json`, `README.md`, and `LICENSE`. The manifest lists 14 plugins, each `source` pointing by URL at an existing standalone repo. Each of the 14 repos gains a `.claude-plugin/plugin.json`; two need a bare-root `SKILL.md` moved into `skills/<name>/`. No skill code is copied or duplicated. Follows the `obra/superpowers-marketplace` pattern.

**Tech Stack:** JSON manifests, `git`, `gh` CLI, `claude plugin validate`.

**Spec:** `docs/specs/2026-08-18-marketplace-design.md`

## Global Constraints

- **Marketplace repo (local working copy):** `~/Dev/marketplace` (already git-init'd, spec committed).
- **Staging area for the 14 skill repos:** `~/Dev/_marketplace-staging/` — fresh clones, so existing working copies are never disturbed.
- **Author (all manifests):** `{ "name": "Jim Christian", "email": "hello@jimchristian.net" }`.
- **Marketplace `name` field:** `jim-christian`.
- **Version:** every plugin ships `1.0.0` in both its `plugin.json` and its `marketplace.json` entry — the two must always match.
- **Manifest source form:** `"source": { "source": "url", "url": "https://github.com/aplaceforallmystuff/<repo>.git" }`, plus `"strict": true`.
- **No agent pushes.** Every task commits locally only. Jim performs all `git push` and repo-creation steps (final task documents them).
- **Sanitize before handoff:** each repo is already public, but re-check for leaked vault/Notion/Cerebro paths before it is marked push-ready.
- **Validation command:** `claude plugin validate <dir> --strict`.

---

## Plugin reference table

Exact `plugin.json` content for all 14 repos. `name` = repo name. `dir` = current skill/agent/commands location. "Restructure" = move bare-root `SKILL.md`.

| # | name (repo) | kind | current content path | restructure? | description |
|---|---|---|---|---|---|
| T1 | claude-agent-borg | agent | `agents/borg.md` | no | Analyze external Claude Code setups and assimilate the best, most relevant features into your own. Human-in-the-loop, no blind copying. |
| T1 | claude-lessons-learned | skill | `skills/lessons-learned/SKILL.md` | no | Structured retrospective analysis that turns incidents into fixes — a 7-phase review with 5-Whys that implements the fix, not just notes it. |
| T1 | daily-patterns-pack | skill+agent | `skills/log-to-daily/SKILL.md`, `agents/vault-analyst.md` | no | Log Claude Code sessions to Obsidian daily notes, analyze patterns, and build automations. A feedback loop that learns how you work. |
| T2 | the-antislop | skill | `SKILL.md` (root) | **yes → `skills/antislop/SKILL.md`** | Detect and fix AI-generated writing patterns. 35+ patterns, tiered scoring, editor mode. |
| T2 | osint-profile | skill | `SKILL.md` (root) | **yes → `skills/osint-profile/SKILL.md`** | Structured OSINT identity verification for inbound people, companies, and agents — WHOIS, web footprint, rendered-site capture, claims-vs-reality verdict. |
| T2 | claude-think-first | skill | `skills/think-first/SKILL.md` | no | Enforce mental-model application before implementing a significant decision. |
| T2 | claude-voice-analyzer | skill | `skills/<name>/SKILL.md` | no | Create portable voice profiles from writing samples. |
| T2 | claude-voice-editor | skill | `skills/<name>/SKILL.md` | no | Edit AI-generated content to match your voice profile. |
| T2 | claude-draft-reviewer | agent | `agents/draft-reviewer.md` | no | Review and fix drafts for AI slop, writing craft, and voice consistency. |
| T2 | claude-creation-guard | skill | `skills/<name>/SKILL.md` | no | Prevent duplicate artifacts by analyzing existing skills, agents, and commands before creating a new one. |
| T2 | claude-ecosystem-health | skill | `skills/<name>/SKILL.md` | no | Detect drift between Claude Code skills, agents, MCP servers, and CLI tools. 7 severity-scored diagnostic checks. |
| T2 | claude-rfu-audit | skill | `skills/<name>/SKILL.md` | no | An 11-gate utility gauntlet that validates a project's value before you invest effort. |
| T2 | claude-art-skill | skill | `skills/<name>/SKILL.md` | no | A visual-content system for Claude Code — 16 workflows, aesthetic routing, brand customization. |
| T2 | wisdom-pack | commands | `commands/wisdom-*.md` | no | Philosophy-grounded thinking as slash commands: Stoic, Cognitive, Mindfulness, and Strategic wisdom. |

> The three `skills/<name>/SKILL.md` rows marked `<name>` (voice-analyzer, voice-editor, creation-guard, ecosystem-health, rfu-audit, art) use whatever directory name already exists in the repo — Task 3 reads it from the clone; the plugin `name` stays the repo name regardless.

---

## Task 1: Marketplace repo skeleton

**Files:**
- Create: `~/Dev/marketplace/LICENSE`
- Create: `~/Dev/marketplace/.claude-plugin/marketplace.json`
- Create: `~/Dev/marketplace/README.md`

**Interfaces:**
- Produces: a valid marketplace repo with an empty `plugins: []`, ready for Task 7 to fill.

- [ ] **Step 1: Add MIT LICENSE**

Create `~/Dev/marketplace/LICENSE` with the standard MIT text, copyright `2026 Jim Christian`.

- [ ] **Step 2: Write the initial marketplace manifest**

Create `~/Dev/marketplace/.claude-plugin/marketplace.json`:

```json
{
  "name": "jim-christian",
  "owner": { "name": "Jim Christian", "email": "hello@jimchristian.net" },
  "metadata": {
    "description": "Jim Christian's Claude Code skills, agents, and commands",
    "version": "1.0.0"
  },
  "plugins": []
}
```

- [ ] **Step 3: Validate the JSON parses**

Run: `python3 -m json.tool ~/Dev/marketplace/.claude-plugin/marketplace.json > /dev/null && echo OK`
Expected: `OK`

- [ ] **Step 4: Write a README skeleton**

Create `~/Dev/marketplace/README.md` with a title, a one-line install block, and a placeholder `<!-- CATALOG -->` marker where Task 8 inserts the table:

````markdown
# Jim Christian — Claude Code Marketplace

Skills, agents, and commands from my videos and daily work.

## Install

```
/plugin marketplace add aplaceforallmystuff/marketplace
/plugin install claude-agent-borg
```

## Catalog

<!-- CATALOG -->
````

- [ ] **Step 5: Commit**

```bash
cd ~/Dev/marketplace
git add LICENSE .claude-plugin/marketplace.json README.md
git commit -m "feat: marketplace skeleton (empty catalog)"
```

---

## Task 2: plugin.json generator + staging setup

**Files:**
- Create: `~/Dev/marketplace/scripts/make-plugin-json.sh`

**Interfaces:**
- Produces: `make-plugin-json.sh <name> <description>` writes a valid `.claude-plugin/plugin.json` (version `1.0.0`, standard author) into the current directory. Tasks 3–6 call it inside each clone.

- [ ] **Step 1: Write the generator script**

Create `~/Dev/marketplace/scripts/make-plugin-json.sh`:

```bash
#!/usr/bin/env bash
# Usage: run inside a plugin repo clone:  make-plugin-json.sh <name> <description>
set -euo pipefail
NAME="$1"; DESC="$2"
mkdir -p .claude-plugin
cat > .claude-plugin/plugin.json <<JSON
{
  "name": "$NAME",
  "description": "$DESC",
  "version": "1.0.0",
  "author": { "name": "Jim Christian", "email": "hello@jimchristian.net" }
}
JSON
python3 -m json.tool .claude-plugin/plugin.json > /dev/null && echo "wrote + validated .claude-plugin/plugin.json for $NAME"
```

- [ ] **Step 2: Make it executable and create the staging dir**

```bash
chmod +x ~/Dev/marketplace/scripts/make-plugin-json.sh
mkdir -p ~/Dev/_marketplace-staging
```

- [ ] **Step 3: Test the generator on a throwaway dir**

```bash
cd "$(mktemp -d)" && ~/Dev/marketplace/scripts/make-plugin-json.sh test-plugin "A test."
```
Expected: `wrote + validated .claude-plugin/plugin.json for test-plugin`

- [ ] **Step 4: Commit the script**

```bash
cd ~/Dev/marketplace
git add scripts/make-plugin-json.sh
git commit -m "chore: add plugin.json generator"
```

---

## Task 3: Normalize the already-structured skill/command repos (8 repos)

Repos whose skills already live under `skills/<name>/` (or `commands/`), needing only a `plugin.json`: `claude-lessons-learned`, `claude-think-first`, `claude-voice-analyzer`, `claude-voice-editor`, `claude-creation-guard`, `claude-ecosystem-health`, `claude-rfu-audit`, `claude-art-skill`, `wisdom-pack`, `daily-patterns-pack`.

**Files (per repo, in staging clone):**
- Create: `.claude-plugin/plugin.json`

**Interfaces:**
- Consumes: `make-plugin-json.sh` from Task 2.
- Produces: 10 staged clones each with a committed `plugin.json`, ready to push.

- [ ] **Step 1: Clone each repo into staging**

```bash
cd ~/Dev/_marketplace-staging
for r in claude-lessons-learned claude-think-first claude-voice-analyzer \
         claude-voice-editor claude-creation-guard claude-ecosystem-health \
         claude-rfu-audit claude-art-skill wisdom-pack daily-patterns-pack; do
  gh repo clone "aplaceforallmystuff/$r" -- -q
done
ls -d ~/Dev/_marketplace-staging/*/
```
Expected: 10 directories.

- [ ] **Step 2: Confirm each already has a skill/agent/command (no restructure)**

```bash
cd ~/Dev/_marketplace-staging
for r in claude-lessons-learned claude-think-first claude-voice-analyzer \
         claude-voice-editor claude-creation-guard claude-ecosystem-health \
         claude-rfu-audit claude-art-skill wisdom-pack daily-patterns-pack; do
  echo "== $r =="; find "$r" -maxdepth 2 \( -name SKILL.md -o -path '*/commands/*.md' -o -path '*/agents/*.md' \) | head -3
done
```
Expected: each prints at least one path. If any prints nothing, stop and inspect that repo before proceeding.

- [ ] **Step 3: Generate + validate + commit `plugin.json` in each**

Descriptions come from the reference table. Run per repo (example shows two; repeat for all ten with the table's text):

```bash
cd ~/Dev/_marketplace-staging/claude-lessons-learned
~/Dev/marketplace/scripts/make-plugin-json.sh claude-lessons-learned \
  "Structured retrospective analysis that turns incidents into fixes — a 7-phase review with 5-Whys that implements the fix, not just notes it."
claude plugin validate . --strict
git add .claude-plugin/plugin.json && git commit -m "feat: add plugin.json for marketplace"

cd ~/Dev/_marketplace-staging/claude-think-first
~/Dev/marketplace/scripts/make-plugin-json.sh claude-think-first \
  "Enforce mental-model application before implementing a significant decision."
claude plugin validate . --strict
git add .claude-plugin/plugin.json && git commit -m "feat: add plugin.json for marketplace"
```

Remaining eight, each with its table description: `claude-voice-analyzer`, `claude-voice-editor`, `claude-creation-guard`, `claude-ecosystem-health`, `claude-rfu-audit`, `claude-art-skill`, `wisdom-pack`, `daily-patterns-pack`.

- [ ] **Step 4: Verify all ten validate**

```bash
cd ~/Dev/_marketplace-staging
for r in claude-lessons-learned claude-think-first claude-voice-analyzer \
         claude-voice-editor claude-creation-guard claude-ecosystem-health \
         claude-rfu-audit claude-art-skill wisdom-pack daily-patterns-pack; do
  echo "== $r =="; claude plugin validate "$r" --strict 2>&1 | tail -1
done
```
Expected: each reports a passing/valid result. Fix any failure before moving on.

---

## Task 4: Restructure the bare-root SKILL.md repos (2 repos)

`the-antislop` and `osint-profile` keep `SKILL.md` at the repo root — Claude Code needs it under `skills/<name>/`.

**Files (per repo, in staging clone):**
- Move: `SKILL.md` → `skills/<name>/SKILL.md`
- Create: `.claude-plugin/plugin.json`

**Interfaces:**
- Produces: 2 staged clones, restructured + `plugin.json`, ready to push.

- [ ] **Step 1: Clone both into staging**

```bash
cd ~/Dev/_marketplace-staging
gh repo clone aplaceforallmystuff/the-antislop -- -q
gh repo clone aplaceforallmystuff/osint-profile -- -q
```

- [ ] **Step 2: Move the skill file into `skills/<name>/`**

```bash
cd ~/Dev/_marketplace-staging/the-antislop
mkdir -p skills/antislop && git mv SKILL.md skills/antislop/SKILL.md

cd ~/Dev/_marketplace-staging/osint-profile
mkdir -p skills/osint-profile && git mv SKILL.md skills/osint-profile/SKILL.md
```

- [ ] **Step 3: Check the moved SKILL.md for relative paths that assumed root**

```bash
cd ~/Dev/_marketplace-staging/the-antislop && grep -nE '\]\(\./|reference|assets/' skills/antislop/SKILL.md | head
cd ~/Dev/_marketplace-staging/osint-profile && grep -nE '\]\(\./|reference|assets/' skills/osint-profile/SKILL.md | head
```
Expected: if any link points at a sibling file (e.g. `./references/...`) that stayed at root, move that file under the skill dir too with `git mv`, or fix the link. If nothing prints, no adjustment needed.

- [ ] **Step 4: Generate plugin.json, validate, commit**

```bash
cd ~/Dev/_marketplace-staging/the-antislop
~/Dev/marketplace/scripts/make-plugin-json.sh the-antislop \
  "Detect and fix AI-generated writing patterns. 35+ patterns, tiered scoring, editor mode."
claude plugin validate . --strict
git add -A && git commit -m "feat: nest skill under skills/ and add plugin.json"

cd ~/Dev/_marketplace-staging/osint-profile
~/Dev/marketplace/scripts/make-plugin-json.sh osint-profile \
  "Structured OSINT identity verification for inbound people, companies, and agents — WHOIS, web footprint, rendered-site capture, claims-vs-reality verdict."
claude plugin validate . --strict
git add -A && git commit -m "feat: nest skill under skills/ and add plugin.json"
```
Expected: both validate cleanly.

---

## Task 5: Normalize the agent-only repos (2 repos)

`claude-agent-borg` (`agents/borg.md`) and `claude-draft-reviewer` (`agents/draft-reviewer.md`) are agent plugins — no `skills/` dir required.

**Files (per repo, in staging clone):**
- Create: `.claude-plugin/plugin.json`

- [ ] **Step 1: Clone both**

```bash
cd ~/Dev/_marketplace-staging
gh repo clone aplaceforallmystuff/claude-agent-borg -- -q
gh repo clone aplaceforallmystuff/claude-draft-reviewer -- -q
```

- [ ] **Step 2: Confirm the agent file exists**

```bash
ls ~/Dev/_marketplace-staging/claude-agent-borg/agents/*.md
ls ~/Dev/_marketplace-staging/claude-draft-reviewer/agents/*.md
```
Expected: one `.md` each.

- [ ] **Step 3: Generate plugin.json, validate, commit**

```bash
cd ~/Dev/_marketplace-staging/claude-agent-borg
~/Dev/marketplace/scripts/make-plugin-json.sh claude-agent-borg \
  "Analyze external Claude Code setups and assimilate the best, most relevant features into your own. Human-in-the-loop, no blind copying."
claude plugin validate . --strict
git add .claude-plugin/plugin.json && git commit -m "feat: add plugin.json for marketplace"

cd ~/Dev/_marketplace-staging/claude-draft-reviewer
~/Dev/marketplace/scripts/make-plugin-json.sh claude-draft-reviewer \
  "Review and fix drafts for AI slop, writing craft, and voice consistency."
claude plugin validate . --strict
git add .claude-plugin/plugin.json && git commit -m "feat: add plugin.json for marketplace"
```
Expected: both validate cleanly.

---

## Task 6: Sanitize re-check across all 14 staged repos

A guard before anything is push-ready: confirm no private coupling leaked into public content.

- [ ] **Step 1: Scan for vault/Notion/Cerebro/personal-path leakage**

```bash
cd ~/Dev/_marketplace-staging
grep -rInE "Cerebro|/Users/jameschristian|Notion|da78ec1d|Sync/Cerebro|op://|NOTION_API" */ --include=*.md --include=*.json | grep -v node_modules | head -40
```
Expected: ideally no output. Any hit is reviewed by hand — if it is genuine private coupling, fix it in that clone and amend the repo's commit; if it is legitimate public content (e.g. a skill that is *about* Notion), leave it.

- [ ] **Step 2: Record the result**

Note in the handoff (Task 8) which repos, if any, needed a sanitize fix.

---

## Task 7: Populate the marketplace catalog

Fill `plugins: []` with all 14 entries, Tier 1 first.

**Files:**
- Modify: `~/Dev/marketplace/.claude-plugin/marketplace.json`

**Interfaces:**
- Consumes: the 14 repo names + descriptions from the reference table.
- Produces: a `--strict`-valid marketplace manifest.

- [ ] **Step 1: Write the full plugins array**

Replace `"plugins": []` with the 14 entries in this order — Tier 1: `claude-agent-borg`, `claude-lessons-learned`, `daily-patterns-pack`; then Tier 2: `the-antislop`, `claude-think-first`, `claude-voice-analyzer`, `claude-voice-editor`, `claude-draft-reviewer`, `claude-creation-guard`, `claude-ecosystem-health`, `claude-rfu-audit`, `osint-profile`, `claude-art-skill`, `wisdom-pack`. Each entry:

```json
{
  "name": "claude-agent-borg",
  "source": { "source": "url", "url": "https://github.com/aplaceforallmystuff/claude-agent-borg.git" },
  "description": "Analyze external Claude Code setups and assimilate the best, most relevant features into your own. Human-in-the-loop, no blind copying.",
  "version": "1.0.0",
  "strict": true
}
```

Repeat for the other 13, taking `name`/`description` verbatim from the reference table and building `source.url` as `https://github.com/aplaceforallmystuff/<name>.git`.

- [ ] **Step 2: Validate JSON parses**

Run: `python3 -m json.tool ~/Dev/marketplace/.claude-plugin/marketplace.json > /dev/null && echo OK`
Expected: `OK`

- [ ] **Step 3: Validate the marketplace `--strict`**

Run: `cd ~/Dev/marketplace && claude plugin validate . --strict`
Expected: a passing/valid result. Note: URL sources may be reported as unreachable until the repos are pushed — a *schema* pass is the bar here; end-to-end install is verified in Task 8 after Jim pushes.

- [ ] **Step 4: Confirm every entry's version matches its repo plugin.json**

```bash
for r in claude-agent-borg claude-lessons-learned daily-patterns-pack the-antislop \
         claude-think-first claude-voice-analyzer claude-voice-editor claude-draft-reviewer \
         claude-creation-guard claude-ecosystem-health claude-rfu-audit osint-profile \
         claude-art-skill wisdom-pack; do
  v=$(python3 -c "import json;print(json.load(open('$HOME/Dev/_marketplace-staging/$r/.claude-plugin/plugin.json'))['version'])")
  echo "$r -> plugin.json $v (expect 1.0.0)"
done
```
Expected: all `1.0.0`.

- [ ] **Step 5: Commit**

```bash
cd ~/Dev/marketplace
git add .claude-plugin/marketplace.json
git commit -m "feat: populate catalog with 14 plugins"
```

---

## Task 8: README catalog + publish handoff

**Files:**
- Modify: `~/Dev/marketplace/README.md`
- Create: `~/Dev/marketplace/HANDOFF.md`

- [ ] **Step 1: Replace the `<!-- CATALOG -->` marker with a table**

Two sections — "Featured (from the videos)" listing the three Tier 1 plugins, and "More" listing the eleven Tier 2 — each row: plugin name, one-line description, and `/plugin install <name>`.

- [ ] **Step 2: Commit the README**

```bash
cd ~/Dev/marketplace
git add README.md
git commit -m "docs: add catalog table to README"
```

- [ ] **Step 3: Write the handoff checklist for Jim**

Create `~/Dev/marketplace/HANDOFF.md` listing the manual steps only Jim performs:

````markdown
# Publish checklist (Jim runs these)

1. Push the 14 skill repos (one commit each, in `~/Dev/_marketplace-staging/`):
   ```bash
   cd ~/Dev/_marketplace-staging
   for r in */; do (cd "$r" && git push); done
   ```
2. Create the marketplace repo and push:
   ```bash
   cd ~/Dev/marketplace
   gh repo create aplaceforallmystuff/marketplace --public --source=. --remote=origin --push
   ```
3. End-to-end test in a fresh Claude Code session:
   ```
   /plugin marketplace add aplaceforallmystuff/marketplace
   /plugin install claude-agent-borg
   ```
   Confirm the plugin loads and the agent is available.
4. Reply to @franks1549 with the install command.
5. Optional: pin `marketplace` on the GitHub profile; add the install line to video descriptions.
````

- [ ] **Step 4: Commit the handoff**

```bash
cd ~/Dev/marketplace
git add HANDOFF.md
git commit -m "docs: add publish handoff checklist"
```

---

## Task 9: Notion task + close-out

- [ ] **Step 1: Log a follow-up task in Notion** (the single task system)

```bash
ntn api POST /v1/pages --input - <<'JSON'
{ "parent": { "data_source_id": "e52e363d-81af-4866-beca-89ec058bfd3d" },
  "properties": {
    "Task": { "title": [ { "text": { "content": "Publish aplaceforallmystuff/marketplace + push 14 plugin repos (viewer-requested)" } } ] },
    "Status": { "status": { "name": "Next Action" } },
    "Area": { "select": { "name": "Solopreneur" } },
    "Assigned": { "select": { "name": "Jim" } },
    "Path": { "rich_text": [ { "text": { "content": "~/Dev/marketplace" } } ] }
  } }
JSON
```
Expected: a `200` with the new page id. (If `Solopreneur` is rejected as an Area value, re-query the data source and pick the closest existing value.)

- [ ] **Step 2: Report** the staged state to Jim: marketplace repo built + validated locally, 14 repos staged with one commit each in `~/Dev/_marketplace-staging/`, `HANDOFF.md` written. Nothing pushed.

---

## Self-Review

**Spec coverage:**
- Thin-aggregator model → Tasks 1, 7. ✅
- 14-plugin roster, Tier 1 first → reference table + Task 7 order. ✅
- Per-repo `plugin.json` → Tasks 3, 4, 5. ✅
- Bare-root restructure (antislop, osint-profile) → Task 4. ✅
- Sanitize re-check → Task 6. ✅
- Validation `--strict` → Tasks 3, 4, 5, 7. ✅
- No agent pushes; Jim publishes → Task 8 HANDOFF, Task 9 report. ✅
- Version pinning matches → Task 7 Step 4. ✅
- Excluded repos → not listed anywhere in the catalog. ✅

**Placeholder scan:** No "TBD/TODO/handle appropriately." The three `skills/<name>` rows are resolved at clone time (Task 3 Step 2 reads the real dir); plugin `name` is fixed regardless, so no manifest depends on the unknown dir name. Descriptions are all concrete.

**Type/name consistency:** plugin `name` = repo name everywhere; `source.url` built identically in Task 7; version `1.0.0` in generator (Task 2), repos (Tasks 3–5), and manifest (Task 7), cross-checked in Task 7 Step 4.
