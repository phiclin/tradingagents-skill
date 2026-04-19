import importlib.util
import os
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch


SCRIPT_PATH = (
    Path(__file__).resolve().parents[1] / "scripts" / "run_tradingagents.py"
)


def load_module():
    spec = importlib.util.spec_from_file_location("run_tradingagents", SCRIPT_PATH)
    module = importlib.util.module_from_spec(spec)
    assert spec.loader is not None
    spec.loader.exec_module(module)
    return module


class RunTradingAgentsTests(unittest.TestCase):
    def test_default_skill_home_uses_env_override(self):
        module = load_module()
        with patch.dict(os.environ, {"TRADINGAGENTS_SKILL_HOME": "/tmp/ta-skill-home"}):
            self.assertEqual(module.default_skill_home(), Path("/tmp/ta-skill-home"))

    def test_build_config_uses_selected_models_and_yfinance_defaults(self):
        module = load_module()
        args = SimpleNamespace(
            provider="openai",
            deep_model="gpt-5.4",
            quick_model="gpt-5.4-mini",
            backend_url=None,
            output_language="Chinese",
            research_depth=2,
            risk_depth=None,
            openai_reasoning_effort="medium",
            google_thinking_level=None,
            anthropic_effort=None,
        )

        config = module.build_config(args, Path("/tmp/results"))

        self.assertEqual(config["llm_provider"], "openai")
        self.assertEqual(config["deep_think_llm"], "gpt-5.4")
        self.assertEqual(config["quick_think_llm"], "gpt-5.4-mini")
        self.assertEqual(config["max_debate_rounds"], 2)
        self.assertEqual(config["max_risk_discuss_rounds"], 2)
        self.assertEqual(config["output_language"], "Chinese")
        self.assertEqual(config["data_vendors"]["core_stock_apis"], "yfinance")
        self.assertEqual(config["data_vendors"]["news_data"], "yfinance")
        self.assertEqual(config["results_dir"], "/tmp/results")

    def test_resolve_run_directory_uses_ticker_and_date(self):
        module = load_module()

        run_dir = module.resolve_run_directory(
            Path("/tmp/results"),
            "0700.HK",
            "2026-01-15",
        )

        self.assertEqual(run_dir, Path("/tmp/results/0700.HK/2026-01-15"))

    def test_make_json_safe_converts_paths_and_sets(self):
        module = load_module()

        safe = module.make_json_safe(
            {
                "path": Path("/tmp/file.txt"),
                "items": {"a", "b"},
                "nested": [Path("/tmp/child.md")],
            }
        )

        self.assertEqual(safe["path"], "/tmp/file.txt")
        self.assertEqual(sorted(safe["items"]), ["a", "b"])
        self.assertEqual(safe["nested"], ["/tmp/child.md"])


if __name__ == "__main__":
    unittest.main()
