# Publish checklist (Jim runs these)

Everything below is staged and validated locally. Nothing has been pushed.

## 1. Push the 14 skill repos

Each has one new local commit in `~/Dev/_marketplace-staging/`:

```bash
cd ~/Dev/_marketplace-staging
for r in */; do (cd "$r" && echo "== $r ==" && git push); done
```

> These clones were made over HTTPS. If a push prompts for auth, either
> `gh auth login` first, or set each remote to SSH:
> `git -C ~/Dev/_marketplace-staging/<repo> remote set-url origin git@github.com:aplaceforallmystuff/<repo>.git`

## 2. Create the marketplace repo and push

```bash
cd ~/Dev/marketplace
gh repo create aplaceforallmystuff/marketplace --public --source=. --remote=origin --push
```

## 3. End-to-end test (fresh Claude Code session)

```
/plugin marketplace add aplaceforallmystuff/marketplace
/plugin install claude-agent-borg
```

Confirm the marketplace lists 14 plugins and the Borg agent loads.

## 4. Reply to the viewer

Reply to `@franks1549` with:
`/plugin marketplace add aplaceforallmystuff/marketplace`

## 5. Optional polish

- Pin `marketplace` on your GitHub profile.
- Add the install line to your skill-video descriptions.

---

## Optional cleanups flagged during the sanitize gate

No secrets were found. These are pre-existing, cosmetic, and already public in
their repos — clean up before pushing only if you care:

- `daily-patterns-pack/README.md` (~line 213): "Part of the Cerebro plugin
  ecosystem" — exposes the internal system name. Consider rewording.
- `claude-rfu-audit/.planning/`: internal planning docs contain
  `/Users/jameschristian/Dev/...` home paths. Consider `git rm -r .planning`
  in that clone before pushing (dev scaffolding, not needed by the plugin).
