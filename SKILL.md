---
name: tradingagents-skill
description: Use when analyzing stocks or exchange-qualified tickers with the TradingAgents multi-agent research framework, especially when the user wants automated setup, provider-aware execution, saved reports, or a non-interactive wrapper around the upstream TradingAgents project.
---

# TradingAgents Skill

Bootstrap and run the open-source TradingAgents framework through a stable, non-interactive wrapper.

## When To Use

- The user wants a TradingAgents-based stock analysis without stepping through the upstream TUI.
- The user wants one command that handles bootstrap, version pinning, execution, and artifact saving.
- The user wants reports for a ticker on a specific date with configurable provider, models, and output language.

## When Not To Use

- The user wants real-money trading automation.
- The user wants intraday execution infrastructure or broker integration.
- The user only needs a lightweight one-off market summary that does not justify the upstream dependency cost.

## Default Workflow

1. Make sure the relevant provider API key is present in the environment.
2. Run the shell wrapper instead of the upstream CLI:

```bash
scripts/run_tradingagents.sh NVDA 2026-01-15
```

3. For custom execution, pass explicit flags:

```bash
scripts/run_tradingagents.sh 0700.HK 2026-01-15 \
  --provider openai \
  --deep-model gpt-5.4 \
  --quick-model gpt-5.4-mini \
  --output-language Chinese \
  --research-depth 2
```

4. Read the saved artifacts under the run directory printed by the wrapper.

## Runtime Defaults

- Upstream repo: `https://github.com/TauricResearch/TradingAgents.git`
- Pinned ref: `v0.2.3`
- Cache root: `~/.cache/tradingagents-skill`
- Results root: `~/.cache/tradingagents-skill/results`
- Data vendors: `yfinance` for stock, technical, fundamentals, and news
- Output language default: `Chinese`

## Required Environment

At least one LLM provider key must exist before running:

- `OPENAI_API_KEY`
- `GOOGLE_API_KEY`
- `ANTHROPIC_API_KEY`
- `XAI_API_KEY`
- `OPENROUTER_API_KEY`
- `DEEPSEEK_API_KEY`
- `DASHSCOPE_API_KEY`
- `ZHIPU_API_KEY`

Optional:

- `ALPHA_VANTAGE_API_KEY` if you later switch the upstream data vendor away from `yfinance`
- `TRADINGAGENTS_SKILL_HOME` to override the default cache and runtime path

## Commands

Bootstrap only:

```bash
scripts/bootstrap_tradingagents.sh
```

Run analysis:

```bash
scripts/run_tradingagents.sh AAPL 2026-01-15 --json
```

Create a distributable archive:

```bash
scripts/package_skill.sh
```

## Notes

- Always prefer `scripts/run_tradingagents.sh` over the upstream `tradingagents` CLI because the upstream CLI is interactive and questionary-based.
- The wrapper saves a concise summary, the full decision text, run metadata, and a JSON-safe final state snapshot.
- TradingAgents is a research tool, not financial advice. Keep that framing in user-facing summaries.

## Reference

If you need to adjust the upstream pin, inspect supported providers, or change wrapper behavior, read [references/upstream.md](./references/upstream.md).
