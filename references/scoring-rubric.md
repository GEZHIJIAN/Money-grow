# Six-Dimension Opportunity Scoring Rubric

Every opportunity is scored from 0 to 5 across six dimensions. Weights convert the weighted average to a 0-100 ranking score. Scores are for **screening and ordering only** and never replace human verification.

| Dimension | Weight | 0 | 5 | Verification checklist |
|-----------|--------|---|---|------------------------|
| `fit` | 30% | Unrelated to core skills | Skills, seniority, and location/remote preference closely match | Cite resume evidence; never guess from keywords |
| `income` | 20% | No stated pay or below floor | Clearly above target with transparent pay basis | State currency, gross/net, period, bonus/equity |
| `cost` | 15% | Large cash outlay or full-time withdrawal | Near-zero cost to validate | Separate time, money, and opportunity cost |
| `window` | 10% | Expired or stale | Actively hiring or within a stated window | Include source and publication date; exclude expired items |
| `competition` | 10% | Crowded with no differentiation | Scarce talent with a distinct client advantage | Cross-check supply/demand and competitor hiring signals |
| `risk` | 15% | High risk (compliance, funds, irreversibility) | Low risk, reversible, easy to stop | Upfront fees, verification-code requests, or fraud -> score 0 and block |

## Risk tiers

- **Low**: read-only, reversible, no fund or account exposure.
- **Medium**: time investment or light reversible outreach; no money movement.
- **High**: fees, contracts, account-permission changes, irreversible outreach, or compliance doubts -> flag as high risk and default to "do not execute".

## Usage rules

- Mark a missing dimension as `null` rather than inventing a score. The script renormalizes over known dimensions and emits `"confidence": "partial"`.
- `risk = 0` hard-blocks the opportunity (`"blocked": true`) so high-risk items never surface in the Top 5.
- Script output is a first-pass screen. Always re-check each entry against the original source before including it in a brief.
- Scores are never a guarantee of earning the stated income; all ranges are estimates with uncertainty.
