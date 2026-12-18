# AGENTS.md — `agent-mcp-harness`

## Overview
This is an empirical evaluation and policy-guardrail harness for tool-calling MCP agents (`Python 3.11+`), comparing small/mid local models (`llama3.2:3b`, `qwen2.5:7b`) against direct retrieval with hostile abstention and citation verification.

## Quick Commands (Test, Calibrate, Benchmark)
```bash
# Run policy, guard, and loop unit tests (19 tests)
pytest -q

# Calibrate relevance threshold for hostile abstention
python3 -m agent.calibrate

# Run comparative MCP evaluation
python3 -m agent.evaluate
```

## Architecture & Module Map
- `agent/guard.py` — Tool allow-list (`ALLOWED_TOOLS`), path-traversal protection (`NOTE_PREFIX`), argument sanitization, and relevance threshold (`min_relevance = 1.01`).
- `agent/loop.py` — Bounded ReAct/MCP execution loop enforcing `max_steps`, `max_tool_calls`, wall-clock timeout, citation verification against retrieved chunks, and abstention on hostile/unanswerable prompts.
- `agent/calibrate.py` — Empirical threshold calibration over verified vs. hostile queries.
- `agent/evaluate.py` — Comparative benchmark runner logging accuracy, abstention rate, and fabricated citation blocking (`reports/`).
- `tests/` — Unit tests for path guard, tool allow-list, loop termination, and citation verification (`19 passed`).

## Key Empirical Findings (Verified)
- `llama3.2:3b` with MCP wrapper scored **8/20** vs **18/20** with direct retrieval (wrapping a 3B model in an agent loop degrades accuracy).
- `qwen2.5:7b` + calibrated threshold (`min_relevance = 1.01`) raised hostile abstention from **2/4 → 4/4** (**17/20** total) and blocked **7/7 fabricated citations**.
