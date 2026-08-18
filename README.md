# Jim Christian — Claude Code Marketplace

*Twelve Claude Code plugins — skills, agents, and commands — for writing well, thinking before you build, and keeping your setup honest.*

![Plugins](https://img.shields.io/badge/plugins-12-1B9AAA)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)
![Claude Code](https://img.shields.io/badge/Claude%20Code-Marketplace-6C5CE7)

<p align="center">
  <a href="https://www.youtube.com/watch?v=wtv23ZZHZiA">
    <img src="assets/promo-poster.jpg" alt="Watch the marketplace tour" width="720">
  </a>
</p>

These are the tools I actually use, pulled from my videos and my daily work. Each one started as a fix for something that kept going wrong — AI-flavoured prose, half-thought-through builds, a skills folder quietly drifting out of sync. They install in one line and, because Claude Code skills trigger on their own, most of them start working without you asking.

Nothing here is a demo. Every plugin earns its place by saving me time or catching a mistake I'd otherwise ship.

## Contents

- [How it works](#how-it-works)
- [Install](#install)
- [What's inside](#whats-inside)
  - [Writing](#writing)
  - [Thinking & decisions](#thinking--decisions)
  - [System & meta](#system--meta)
  - [Making & doing](#making--doing)
- [How they compose](#how-they-compose)
- [Philosophy](#philosophy)
- [About](#about)
- [Contributing](#contributing)
- [License](#license)

## How it works

A Claude Code marketplace is a single manifest that points at a set of plugins. You add the marketplace once, then install any plugin from it by name. Updates come from the same place.

Each plugin is a small, self-contained repo — a skill, an agent, or a set of slash commands — with its own README, examples, and diagram. A **skill** carries a description that tells Claude when to reach for it, so it fires automatically at the right moment. An **agent** is a specialist you or Claude can dispatch by name. **Commands** are slash commands you run yourself.

Two things hold across everything here:

- **You stay in the lead.** You run the process, decide what each tool is for, and answer for what it ships. They inform, propose, and carry out work under your direction — none of them publishes, deletes, or overwrites on its own. ([Human in the lead](https://jimchristian.kit.com/posts/field-note-human-in-the-lead), not human in the loop.)
- **They fix, then show you.** Where a plugin reviews something, it applies the change and shows you the diff, rather than handing you a to-do list.

## Install

In Claude Code, register the marketplace once:

```bash
/plugin marketplace add aplaceforallmystuff/marketplace
```

Then install any plugin by name:

```bash
/plugin install the-antislop@aplaceforallmystuff
/plugin install claude-think-first@aplaceforallmystuff
```

Browse the full list below, or run `/plugin` to explore the marketplace inside Claude Code.

## What's inside

Each plugin links to its own repo, where you'll find a worked example, a diagram, and full usage notes.

### Writing

Catch AI tells, capture your own voice, and keep drafts sounding like you.

| Plugin | What it does |
|---|---|
| [The Antislop](https://github.com/aplaceforallmystuff/the-antislop) | Detect and fix AI-generated writing patterns. 35+ patterns, tiered scoring, and an editor mode that fixes them in place. |
| [Voice Analyzer](https://github.com/aplaceforallmystuff/claude-voice-analyzer) | Build a portable voice profile from your writing samples — the style guide the other writing tools read from. |
| [Voice Editor](https://github.com/aplaceforallmystuff/claude-voice-editor) | Edit AI-generated content to match a voice profile, so drafts sound like the person, not the model. |
| [Draft Reviewer](https://github.com/aplaceforallmystuff/claude-draft-reviewer) | Review *and fix* a draft for AI slop, writing craft, and voice consistency in one pass. |

### Thinking & decisions

Slow down before the expensive part.

| Plugin | What it does |
|---|---|
| [Think First](https://github.com/aplaceforallmystuff/claude-think-first) | Apply mental models before you commit to a significant decision, instead of coding straight past the trade-offs. |
| [RFU Audit](https://github.com/aplaceforallmystuff/claude-rfu-audit) | An 11-gate "Really Effing Useful" gauntlet that validates a project's value before you sink effort into it. |
| [Wisdom Pack](https://github.com/aplaceforallmystuff/wisdom-pack) | Philosophy-grounded thinking as slash commands: Stoic, cognitive, mindfulness, and strategic lenses on a hard problem. |

### System & meta

Keep your Claude Code setup coherent as it grows.

| Plugin | What it does |
|---|---|
| [Creation Guard](https://github.com/aplaceforallmystuff/claude-creation-guard) | Before you build a new skill, agent, or command, check whether one already exists — and get a build/extend/compose call. |
| [Ecosystem Health](https://github.com/aplaceforallmystuff/claude-ecosystem-health) | Detect drift between your skills, agents, MCP servers, and CLI tools with 7 severity-scored diagnostic checks. |
| [Lessons Learned](https://github.com/aplaceforallmystuff/claude-lessons-learned) | Turn an incident into a fix: a 7-phase retrospective with 5-Whys that carries each lesson through to an implemented change. |
| [Agent Borg](https://github.com/aplaceforallmystuff/claude-agent-borg) | Analyze someone else's Claude Code setup and assimilate the best, most relevant parts into yours. No blind copying. |

### Making & doing

| Plugin | What it does |
|---|---|
| [Daily Patterns Pack](https://github.com/aplaceforallmystuff/daily-patterns-pack) | Log Claude Code sessions to your Obsidian daily notes, then analyze the logs to find what's worth automating. |

## How they compose

The plugins are useful on their own, and better together. Three flows I lean on:

**The writing pipeline.** [Voice Analyzer](https://github.com/aplaceforallmystuff/claude-voice-analyzer) builds a profile of how you write. [Voice Editor](https://github.com/aplaceforallmystuff/claude-voice-editor) pulls a draft toward that profile. [Draft Reviewer](https://github.com/aplaceforallmystuff/claude-draft-reviewer) does a full craft-and-voice pass, and [The Antislop](https://github.com/aplaceforallmystuff/the-antislop) sweeps for the AI tells that survive. Generic model output goes in; something that reads like you comes out.

**The build-safety gate.** Before adding a new capability: [Think First](https://github.com/aplaceforallmystuff/claude-think-first) makes you name the trade-offs, [RFU Audit](https://github.com/aplaceforallmystuff/claude-rfu-audit) tests whether it's worth building at all, and [Creation Guard](https://github.com/aplaceforallmystuff/claude-creation-guard) checks it doesn't already exist. Three gates before a line of code.

**The system-hygiene loop.** [Ecosystem Health](https://github.com/aplaceforallmystuff/claude-ecosystem-health) finds where your setup has drifted, [Lessons Learned](https://github.com/aplaceforallmystuff/claude-lessons-learned) turns each incident into an encoded fix, and [Agent Borg](https://github.com/aplaceforallmystuff/claude-agent-borg) brings in good ideas from other people's setups. A system that gets more coherent over time instead of less.

## Philosophy

- **Human in the lead.** You run the process and answer for what it ships; the tools work under your direction, never around it. Being kept "in the loop" — sitting at the end to approve whatever the system hands you — is the passive posture these are built to avoid.
- **Editors, not critics.** A review that only lists problems is half a job. These tools apply the fix and show the diff.
- **No slop.** AI writing has tells. The writing tools exist to remove them, so what ships sounds like a person.
- **Think before you build.** Most bad code is a bad decision made too fast. Several of these plugins are gates that slow that moment down.
- **Verify before you claim.** "Done" means checked, not assumed. The retrospective and diagnostic tools are built on that.

## About

Built by **Jim Christian** — [jimchristian.net](https://jimchristian.net).

I make things at the intersection of security, education, and AI, and I write about the systems I build. Most of these plugins show up in that work. If one saves you an afternoon, that's the point.

- **Issues and requests:** open an issue on the relevant plugin repo (linked above).
- **Website:** [jimchristian.net](https://jimchristian.net)

## Contributing

These are personal tools shared as-is, so I'm not looking to expand the catalog with outside plugins. That said, if you find a bug or a rough edge in one of them, open an issue on that plugin's repo — clear reproductions are always welcome.

## License

MIT — each plugin repo carries its own `LICENSE`.
