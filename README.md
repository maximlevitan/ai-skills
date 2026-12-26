# Portmanteau Skills (Lewis Carroll Methodology)

Professional developer skills for structured feature work—ranging from deep ticket investigation and project layer profiling to multi-agent hybrid reviews, verification, and operational runbooks.

Tuned for Django, PostgreSQL, Next.js, Azure/AWS, ETL pipelines, and multi-service architectures.

## Lewis Carroll-Style Portmanteau Naming

To eliminate redundant prefixes while preserving uniqueness, expressiveness, and clarity, our skills are named using **Lewis Carroll-style portmanteau words** (blending roots from two or three descriptive terms into a single, cohesive term):

| Portmanteau Skill | Etymology (Blended Words) | Description & Purpose |
|---|---|---|
| **`/invequest`** | *Investigate* + *Quest* | Deep ticket & codebase analysis, architecture/monolith profiling, active review mapping, and structured interview in rounds. |
| **`/scenispec`** | *Scenario* + *Specification* | Synthesizing investigation decisions and glossary terms into structured specs with numbered scenarios (`S1`, `S2`, ...). |
| **`/slicetract`** | *Slice* + *Contract* / *Task* | Breaking down specs into per-repo tasks (`00-contract.md`, matrix, plan) with strict subtask limits (max 3 by default) and single vs. multi-PR strategy selection. |
| **`/revjudge`** | *Review* + *Judge* | Multi-agent hybrid code review (Level 0 tools, Level 1 finders, Level 2 anti-truncation judge, Level 3 architect) with 100k token compaction, tmp caching, and web skimming detection. |
| **`/docdiag`** | *Documentation* + *Diagram* | Resolving doc drift, updating README/env docs, and rendering PlantUML architectural, deployment, and processing diagrams with PNG checks. |
| **`/vericheck`** | *Verify* + *Check* | Cross-checking scenario coverage against `matrix.md`, validating backend/frontend contract drift, and verifying passing tests. |
| **`/execbook`** | *Execute* + *Runbook* | Producing operational deploy, rollback, and post-deploy verification runbooks from merged changes and execution plans. |

## Development Flow & Enhanced Strategies

`/invequest` reads the ticket, code, and configs, performs project profiling (identifying frontend, backend, ETL, infra/Terraform, checkout/billing layers), and picks a track:

| Track | When | Steps |
|---|---|---|
| S, trivial | 1 repo, small diff, no migrations or contract changes, non-critical area | invequest → implement → `/revjudge` → PR |
| M, standard | 1-2 repos, additive changes, non-money logic | invequest → `/scenispec` → `/slicetract` (max 3 subtasks, single vs multi-PR choice) → implement → `/revjudge` per ticket → `/docdiag` → `/vericheck` → `/execbook` if migrations, infra, flags or jobs |
| L, critical | billing, prices and stock, access, large or irreversible migrations, breaking contracts, new external integrations | full flow, `/vericheck` after each wave, `/revjudge feature`, `/execbook` always |

Feature documents live in `docs/features/<slug>/`, or in the folder your CLAUDE.md names.

## Installation

The installer script interactively prompts you to choose your target AI assistant CLI:
- **1) Claude Code** (default, installs to `~/.claude/skills`)
- **2) Gemini CLI** (installs to `~/.gemini/skills`)

### Linux & macOS
```bash
git clone https://github.com/maximlevitan/ai-skills.git ~/maximlevitan-ai-skills
cd ~/maximlevitan-ai-skills
chmod +x install.sh
./install.sh
```

### Windows (PowerShell)
Open PowerShell and run:
```powershell
git clone https://github.com/maximlevitan/ai-skills.git ~\maximlevitan-ai-skills
cd ~\maximlevitan-ai-skills
.\install.ps1
```

Once installed, start a new assistant session and type `/` to see the skills (`/invequest`, `/scenispec`, `/slicetract`, `/revjudge`, `/docdiag`, `/vericheck`, `/execbook`).

## Update

### Linux & macOS
```bash
git -C ~/maximlevitan-ai-skills pull && ~/maximlevitan-ai-skills/install.sh
```

### Windows (PowerShell)
```powershell
cd ~\maximlevitan-ai-skills
git pull
.\install.ps1
```

The installer replaces every portmanteau skill in the target folder and cleans up any legacy `shmuel-*` skills.

## Contributing

Issues and pull requests are welcome. Edit `skills/<skill-name>/SKILL.md`; keep each `description` short, because descriptions are loaded into every session while the body loads only when the skill runs.

## License

[MIT](LICENSE). The interview-in-rounds format and the ADR criteria are adapted from [mattpocock/skills](https://github.com/mattpocock/skills), also MIT; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
