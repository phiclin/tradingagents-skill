# Upstream Notes

This skill wraps the upstream TradingAgents project instead of copying its source into the skill repo.

## Upstream Pin

- Repository: `https://github.com/TauricResearch/TradingAgents.git`
- Ref: `v0.2.3`
- Verified on: `2026-04-19`

## Why This Wrapper Exists

- The upstream project already ships a usable Python package and graph API.
- The upstream CLI is interactive and built around `questionary`, which is not ideal for automated skill execution.
- The most stable execution surface is `TradingAgentsGraph(...).propagate(ticker, trade_date)`.

## Wrapper Strategy

- `scripts/bootstrap_tradingagents.sh` clones the upstream repo into a local cache, pins it to `v0.2.3`, and installs it into a dedicated virtual environment.
- `scripts/run_tradingagents.sh` ensures bootstrap is done, then runs `scripts/run_tradingagents.py` with the virtualenv interpreter.
- `scripts/run_tradingagents.py` builds a runtime config, invokes `TradingAgentsGraph`, and saves normalized artifacts for later review.

## Important Upstream Behaviors

- Default upstream config already supports multiple providers.
- Default upstream data vendors can run entirely on `yfinance`, which avoids requiring `ALPHA_VANTAGE_API_KEY` for the baseline path.
- Upstream also writes its own state logs under `results_dir/<ticker>/TradingAgentsStrategy_logs/`.

## Output Artifacts From This Skill

Each run writes to:

```text
<results-root>/<ticker>/<trade-date>/
```

Wrapper artifacts:

- `summary.md`
- `decision.txt`
- `run_config.json`
- `final_state.json`

Upstream artifacts remain in the configured results root and are preserved as-is.

## Source URLs

- zdoc mirror: `https://www.zdoc.app/zh/TauricResearch/TradingAgents`
- GitHub repo: `https://github.com/TauricResearch/TradingAgents`
- Release/tag list: `https://github.com/TauricResearch/TradingAgents/tags`
