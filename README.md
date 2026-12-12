# Shmuel skills

Claude Code skills for feature work, from the first look at a ticket to the deploy runbook.

Tuned for a Django / PostgreSQL / Next.js / Azure stack with billing and catalog domains. For another stack, adapt the review checklists at the end of `skills/shmuel-review/SKILL.md`.

## Flow

`/shmuel-investigate` reads the ticket, code and configs, then picks a track:

| Track | When | Steps |
|---|---|---|
| S, trivial | 1 repo, small diff, no migrations or contract changes, non-critical area | investigate → implement → `/shmuel-review` → PR |
| M, standard | 1-2 repos, additive changes, non-money logic | investigate → `/shmuel-spec` → `/shmuel-slice` → implement → `/shmuel-review` per ticket → `/shmuel-docs` → `/shmuel-verify` → `/shmuel-runbook` if migrations, infra, flags or jobs |
| L, critical | billing, prices and stock, access, large or irreversible migrations, breaking contracts, new external integrations | full flow, `/shmuel-verify` after each wave, `/shmuel-review feature`, `/shmuel-runbook` always |

| Skill | Produces |
|---|---|
| `/shmuel-investigate` | track, `decisions.md`, ADRs, doc drift list |
| `/shmuel-spec` | `spec.md` with numbered scenarios S1, S2... |
| `/shmuel-slice` | `tickets/00-contract.md`, tickets, `matrix.md`, `plan.md` (waves, estimates, summary) |
| `/shmuel-review ticket NN` or `feature` | review report: tools, finders per risk group, judge, architect |
| `/shmuel-docs` | updated docs, PlantUML diagrams with PNG |
| `/shmuel-verify` | `verify.md`: scenario coverage, contract drift, tests per scenario |
| `/shmuel-runbook` | `runbooks/deploy.md`, `rollback.md`, `post-deploy.md` |

Feature documents live in `docs/features/<slug>/`, or in the folder your CLAUDE.md names.

## Install

```bash
git clone https://github.com/OWNER/shmuel-skills.git ~/shmuel-skills
~/shmuel-skills/install.sh
```

Then start a new Claude Code session and type `/shmuel-` to see the skills.

To install into one project instead (and commit them for everyone working on it):

```bash
~/shmuel-skills/install.sh path/to/project/.claude/skills
```

## Update

```bash
git -C ~/shmuel-skills pull && ~/shmuel-skills/install.sh
```

`install.sh` replaces every `shmuel-*` skill in the target folder and removes `shmuel-*` skills that were renamed or deleted here. Other skills are left alone.

## Contributing

Issues and pull requests are welcome. Edit `skills/shmuel-*/SKILL.md`; keep each `description` short, because descriptions are loaded into every session while the body loads only when the skill runs.

## License

[MIT](LICENSE). The interview-in-rounds format and the ADR criteria are adapted from [mattpocock/skills](https://github.com/mattpocock/skills), also MIT; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
