# Money Grow

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Python 3.8+](https://img.shields.io/badge/Python-3.8%2B-green.svg)](#quick-start)
[![35 Global Sources](https://img.shields.io/badge/Global%20Sources-35-teal.svg)](scripts/sources.json)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](#contributing)
[![Sponsor](https://img.shields.io/badge/Sponsor-PayPal-ff69b4.svg)](#support)

**An English-first AI agent skill for resume analysis, global job search, salary benchmarks, remote work, and monetization — compatible with Claude Code, WorkBuddy, and other Agent Skills–enabled assistants.**

Money Grow starts by reading your resume or a voice note, confirms only the missing preferences one multiple-choice question at a time, checks which global data sources are available, and then delivers a concise, source-cited opportunity brief. Think of it as an open-source AI career advisor, resume analyzer, and job-search assistant in one: it covers jobs, compensation benchmarks, frontier technology, and monetization channels across North America, Europe, Asia-Pacific, Latin America, and remote-first markets worldwide.

**Built for**: job seekers and career switchers targeting global or remote roles · freelancers and builders looking for validated monetization paths · AI agent users who want evidence-based career advice with hard safety guardrails (no payments, no account changes, no unsolicited outbound actions).

> **Why it stands out**: most career tools dump endless job lists. Money Grow reads your evidence first, asks one question per turn, scores opportunities on six dimensions, hard-blocks high-risk scams, and ends every reply with a 3-line recap.

## Contents

- [Install as an AI Skill](#install-as-an-ai-skill)
- [What it does](#what-it-does)
- [Repository layout](#repository-layout)
- [Quick start](#quick-start)
- [Global coverage at a glance](#global-coverage-at-a-glance)
- [Authorization tiers](#authorization-tiers)
- [Data and privacy](#data-and-privacy)
- [Frequently asked questions](#frequently-asked-questions)
- [Disclaimer](#disclaimer)
- [License](#license)
- [Contributing](#contributing)
- [Support](#support)

## Install as an AI Skill

Copy this repository (or just `SKILL.md` plus `references/`, `scripts/`, and `templates/`) into your agent's skills directory, for example `skills/money-grow/`. No third-party packages are required; the included scripts use only the Python standard library.

```bash
git clone https://github.com/GEZHIJIAN/Money-grow.git
# Then open with: "Here is my resume; tell me which global opportunities fit me best."
```

## What it does

- **Resume / voice first**: builds a skill-and-income profile from evidence, never from assumptions.
- **One question per turn**: at most 4 multiple-choice questions, only for information not already in the resume.
- **Global source catalog**: 35 curated sources across 4 categories, tagged by region, access mode, and reliability tier.
- **Unified data model**: SQLite-compatible schema for sources, jobs, salary benchmarks, technology signals, monetization signals, profiles, scored opportunities, briefs, and an immutable action log.
- **Six-dimension scoring**: weighted 0-100 ranking with a hard block on high-risk opportunities.
- **Concise by default**: Top 5 highlights, at most 3 actions, and a mandatory 3-line recap at the end of every reply.
- **Safety-first autonomy**: L0-L3 tiers; funds and account changes are permanently prohibited.

## Repository layout

```
.
├── SKILL.md                            # Full skill definition (English, global scope)
├── README.md                           # This file
├── LICENSE                             # MIT
├── references/
│   ├── global-data-sources.md          # Global source catalog and compliance notes
│   ├── database-schema.sql             # Unified global data model (SQLite-compatible)
│   └── scoring-rubric.md               # Six-dimension scoring and risk tiers
├── templates/
│   ├── data-access-request.md          # Minimal data-access request + 3 options
│   ├── fit-analysis.md                 # Skill inventory and ranked fit directions
│   └── daily-brief.md                  # Daily global opportunity brief + recap
├── scripts/
│   ├── sources.json                    # Machine-readable registry of 35 global sources
│   ├── init_db.py                      # Create DB and seed the source registry
│   └── opportunity_score.py            # Six-dimension scoring, ranking, optional DB persistence
└── data/                               # Local SQLite database (gitignored)
```

## Quick start

Requirements: Python 3.8+ (standard library only; no third-party packages).

```bash
# 1. Initialize the local global opportunity database
python3 scripts/init_db.py --db data/money_grow.db

# 2. Score and rank a sample set of opportunities
cat > /tmp/opportunities.json <<'EOF'
[
  {"id": "opp-a", "title": "Senior Data Engineer (Remote, EU)",
   "scores": {"fit": 4, "income": 4, "cost": 5, "window": 4, "competition": 2, "risk": 5}},
  {"id": "opp-b", "title": "Upfront-fee 'guaranteed job' agency",
   "scores": {"fit": 3, "income": 5, "risk": 0}}
]
EOF

python3 scripts/opportunity_score.py --input /tmp/opportunities.json --out /tmp/ranked.json
# Optional: persist results into the SQLite database
python3 scripts/opportunity_score.py --input /tmp/opportunities.json --db data/money_grow.db
```

`opp-b` is hard-blocked because `risk = 0`; `opp-a` ranks first with `confidence: full`.

## Global coverage at a glance

| Category | Example sources | Regions |
|----------|-----------------|---------|
| Jobs & hiring | Greenhouse, Lever, Ashby, Adzuna, USAJOBS, EURES, LinkedIn Jobs, Wellfound, RemoteOK, Seek, Naukri, JobStreet | Global, US, EU, ANZ, India, SEA, remote-first |
| Salary & labor market | Levels.fyi, BLS OEWS, O*NET, Eurostat, UK ONS, OECD, World Bank WDI, Robert Half | Global, US, EU, UK, OECD |
| Frontier technology | GitHub API, arXiv, Hacker News, Stack Overflow Survey, official cloud/AI docs | Global |
| Monetization | Product Hunt, Upwork, Toptal, Gumroad, Lemon Squeezy, Google Trends | Global |

See `references/global-data-sources.md` for the full catalog, access modes, reliability tiers, and terms-of-service notes.

## Authorization tiers

| Level | Scope | Approval |
|-------|-------|----------|
| L0 | Read-only retrieval, analysis, and advice | Default; no account access |
| L1 | Drafts only (messages, resume notes, application lists) | Client executes manually |
| L2 | Single low-risk external action | Full Execution Plan, then explicit per-item confirmation |
| L3 | Auto search/greetings inside an explicit allowlist | Per-item log; outside allowlist falls back to L2 |

**Permanent prohibitions**: no transfers, payments, withdrawals, investment or crypto orders, loans, guarantees, or payment-method changes; no password/identity/binding changes; no impersonation or contract signing; no scraping bypass, fake resumes, or mass outreach; no third-party personal data collection.

## Data and privacy

- The client profile table stores no bank, payment, government ID, home address, or contact fields.
- Resumes and voice transcripts are never written into outbound content or briefs.
- Source currency and pay basis are preserved; do not silently convert or average across markets.
- Source access must use official APIs, public datasets, or explicitly authorized connectors; honor each platform's terms of service and attribution requirements.

## Frequently asked questions

**Which AI agents can run Money Grow?**
Any agent runtime that loads a `SKILL.md` from a skills directory — including Claude Code, WorkBuddy, and other Agent Skills–compatible tools. The bundled Python scripts use only the standard library, so there are no third-party dependencies or paid API keys to get started.

**Does it scrape LinkedIn or bypass job-board protections?**
No. Every entry in `scripts/sources.json` is tagged with an access mode (official API, public dataset, or explicitly authorized connector), and the skill is designed to honor each platform's terms of service and attribution rules.

**Is it only useful for US job seekers?**
No. The source catalog covers the US, EU, UK, ANZ, India, Southeast Asia, Latin America, and remote-first global hiring, with salary benchmarks from BLS, Eurostat, ONS, OECD, World Bank, and Levels.fyi. Currency and pay basis are preserved instead of silently converted.

**How does it flag job scams and risky offers?**
Each opportunity is scored on six dimensions; a `risk = 0` score (upfront fees, guaranteed-income claims, unverifiable employers, unsafe data requests) triggers a hard block before ranking, not a soft warning.

**Can the agent apply for jobs, message recruiters, or move money on my behalf?**
Funds, payments, investments, credential changes, and impersonation are permanently prohibited. Read-only analysis is the default (L0); drafts need manual execution (L1), and any external action requires an explicit per-item approval (L2/L3 allowlist).

**Is Money Grow free and open source?**
Yes, MIT licensed. You can clone it, fork it, add verified data sources, and adapt the templates for your own agent workflow.

## Disclaimer

Money Grow provides research-based career and income guidance, not guaranteed earnings, investment advice, legal advice, tax advice, or medical advice. All income ranges are estimates with uncertainty. Verify every listing, compensation figure, and contract directly with the original source before acting.

## License

MIT. See [LICENSE](LICENSE).

## Contributing

Issues and pull requests are welcome. Good first contributions include adding a verified global data source to `scripts/sources.json`, improving the scoring rubric, translating templates, or reporting a broken source with its official documentation link.

## Support

If Money Grow saved you time, a **Star** helps other job seekers and builders discover it. You can also support its development via [PayPal](https://www.paypal.me/shenbai1917) or use the **Sponsor** button in the repository sidebar.
