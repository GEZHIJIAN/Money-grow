# Global Data Sources Catalog

Money Grow treats the world as the default market. Sources are grouped into four categories, each tagged with region coverage, access mode, and reliability tier. The machine-readable registry lives in `scripts/sources.json` and is seeded into the `data_sources` table by `scripts/init_db.py`.

## Access modes

| Mode | Meaning | Default policy |
|------|---------|----------------|
| `official_api` | Vendor-maintained, documented API or public JSON feed | Preferred; use official keys, respect rate limits and attribution |
| `official_dataset` | Government or institutional bulk dataset | Preferred; cite dataset code, country, and reference period |
| `public_web` | Publicly readable web pages | Read-only, low frequency, honor robots.txt and terms of service |
| `authorized_connector` | Requires explicit user authorization or partner API access | Only via user-approved connectors; never bypass login or anti-bot controls |

## Reliability tiers

- **high**: primary/official source with documented methodology or first-party job feed.
- **medium**: community, self-reported, or aggregator source; cross-check before reporting, mark `unverified` if not corroborated.

## 1. Jobs & Hiring (`category = jobs`)

| Source | Region | Access | Tier | Notes |
|--------|--------|--------|------|-------|
| Greenhouse Job Board API | Global | `official_api` | high | Public JSON feed per company board |
| Lever Postings API | Global | `official_api` | high | Public postings feed per company |
| Ashby Job Board API | Global | `official_api` | high | Public posting API per board |
| Adzuna Developer API | Global (12+ countries) | `official_api` | high | Free key required; attribution required |
| USAJOBS API | United States | `official_api` | high | Official US federal vacancies |
| EURES | EU / EEA | `public_web` | high | Official European job mobility portal |
| LinkedIn Jobs | Global | `authorized_connector` | high | Partner API or user-authorized connector only |
| Indeed | Global | `public_web` | medium | Public listing pages or official publisher API |
| Glassdoor Jobs | US, UK, Global | `public_web` | medium | ToS limits automated access |
| Wellfound | Global startups | `public_web` | medium | Startup and equity-heavy roles |
| RemoteOK API | Global remote | `official_api` | medium | Public JSON feed |
| We Work Remotely | Global remote | `public_web` | medium | Remote-first listings |
| Seek | Australia / New Zealand | `public_web` | medium | Regional leader in ANZ |
| Naukri | India | `public_web` | medium | Regional leader in India |
| JobStreet | Southeast Asia | `public_web` | medium | Regional coverage across SEA |

## 2. Salary & Labor Market (`category = salary`)

| Source | Region | Access | Tier | Notes |
|--------|--------|--------|------|-------|
| Levels.fyi | Global tech (US-heavy) | `public_web` | high | Self-reported; show level, location, and sample basis |
| BLS OEWS | United States | `official_dataset` | high | Official occupational wage estimates |
| O*NET | United States | `official_api` | high | Occupation skills, tasks, and wage data |
| Eurostat | European Union | `official_api` | high | Earnings and labor-market statistics |
| UK ONS | United Kingdom | `official_api` | high | Official UK wage and employment releases |
| OECD Data Explorer | OECD members | `official_dataset` | high | Cross-country comparisons |
| World Bank WDI | Global | `official_api` | high | Labor force and income indicators |
| Payscale | Global | `public_web` | medium | Report methodology and sample size |
| Robert Half Salary Guide | US, UK, CA, AU, DE | `public_web` | high | Annual published guide; cite edition |

## 3. Frontier Technology (`category = technology`)

| Source | Region | Access | Tier | Notes |
|--------|--------|--------|------|-------|
| GitHub REST API & Trending | Global | `official_api` | high | Repository velocity, stars, contributors |
| arXiv API | Global | `official_api` | high | Preprints; distinguish from peer-reviewed work |
| Hacker News Algolia API | Global | `official_api` | medium | Community discussion signal |
| Stack Overflow Developer Survey | Global | `official_dataset` | high | Annual developer tooling and pay dataset |
| Official Cloud & AI Docs | Global | `public_web` | high | AWS, Google Cloud, Microsoft Learn, OpenAI, Anthropic |

## 4. Monetization & Demand (`category = monetization`)

| Source | Region | Access | Tier | Notes |
|--------|--------|--------|------|-------|
| Product Hunt | Global | `public_web` | medium | Product launches; upvotes are not revenue |
| Upwork | Global | `public_web` | medium | Freelance demand and rate signals |
| Toptal | Global | `public_web` | medium | Vetted senior talent marketplace |
| Gumroad | Global | `public_web` | medium | Creator commerce; sales figures usually private |
| Lemon Squeezy | Global | `public_web` | medium | Merchant of record; check country support |
| Google Trends | Global | `public_web` | medium | Relative interest only, not income proof |

## Currency and pay-basis rules

1. Store the original currency and period (`hourly`, `monthly`, `annual`) in `jobs` and `salary_benchmarks`; do not silently convert.
2. State whether pay is gross or net, and whether bonus, equity, or commission is included.
3. When comparing across regions, use purchasing-power context and note that nominal figures are not directly comparable.
4. Never average self-reported and official survey data into a single "market rate" without stating the mixed methodology.

## Compliance notes

- Never bypass authentication, paywalls, rate limits, or anti-bot protections.
- Do not store personal data from third parties; store only job- or market-level facts with source URLs and collection timestamps.
- Where a platform's terms prohibit automated retrieval, use its official API, an explicitly authorized connector, or manual review of public pages.
