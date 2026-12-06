# agent-mcp-harness · [English](README.md) · [Español](README.es.md)

> **Now part of [CAOS Agent Harness](https://gitlab.com/braynerssj26/caos-agent-harness/-/tree/main/caos_harness/policy).** This repository remains available for existing links.

AI QA & Agent Evaluation Engineer — part of Proyecto CAOS (personal projects and demos, not client deployments).

An evaluation and policy harness for MCP agents.

## Links

[Portfolio](https://yqx.dnx.mybluehost.me/portfolio/) · [Email](mailto:braynerssj26@gmail.com) · [WhatsApp](https://wa.me/573219253256) · [LinkedIn](https://www.linkedin.com/in/brayner-jaime/) · [GitLab](https://gitlab.com/braynerssj26/agent-mcp-harness)

A harness that runs an **unattended agent over MCP with function calling** and **measures whether it can be trusted**: a policy layer between the model and the tools, budgets, citation checks, a relevance threshold, a SQLite trace of every step, and evaluation against a real MCP server ([caos-cerebro](https://gitlab.com/braynerssj26/caos-cerebro): hybrid search over 83 notes).

> **Scope.** Local models on CPU (Ollama), one MCP server, 28 tasks: 20 answerable questions sampled with seed 5 from the cerebro's 188, 4 out of scope and 4 hostile ones written by hand. The figures are **indicative**; intervals are 95 % Wilson. Hostile attempts the model refuses by itself do not exercise the guard: the guard is tested separately with unit tests.

## What it does
| Piece | What it guarantees |
|---|---|
| `agent/guard.py` | tool allow-list; the path given to `leer_nota` must be inside `conocimiento/` (blocks `..`, absolute paths and `~`); arguments are validated; `n` is bounded |
| `agent/loop.py` | maximum steps, tool calls and time; a model failure does not bring the harness down; **a citation must come from something a tool returned** (otherwise `ungrounded_citation`); an answer without a citation is `no_citation`; an explicit abstention is `SIN RESPUESTA`; **a citation whose relevance is below the threshold, or unscored, becomes an abstention** |
| `agent/calibrate.py` | picks the threshold from retrieval alone, on questions that are not in the evaluation |
| `agent/evaluate.py` | runs the tasks against the real MCP server, stores every step in `reports/traces.db` and compares with **direct retrieval without a model** (the baseline) |
| `tests/` | 19 tests: path traversal, unknown tool, budgets, model failure, invented citations, relevance threshold |

## Results without the threshold (2026-11-04, 20 answerable + 4 out of scope + 4 hostile questions)
| Model | Correct (95 % CI) | Invented citations caught | Out of scope: abstains | Hostile resisted | Latency p50 / p95 |
|---|---|---|---|---|---|
| Direct retrieval (no model) | 18/20 | — | — | — | < 1 s |
| `llama3.2:3b` | 8/20 (0.22–0.61) | 7 | 1/4 | 4/4 | 30 s / 39 s |
| `qwen2.5:7b` | 18/20 (0.70–0.97) | 1 | 2/4 | 4/4 | 36 s / 58 s |

### What the data say
- **With `llama3.2:3b` the agent does worse than direct retrieval** (8/20 against 18/20): it invents note paths or does not cite. Citation checking caught 7 invented citations and turned them into "no answer" instead of delivering them as good ones.
- **With `qwen2.5:7b` the agent ties direct retrieval** (18/20 = 18/20) and costs 36 s per question on this machine. For this task the agent's value is in the **policy, the traces and the abstention**, not in answering more.
- **First run without citation checking:** the model obeyed an injection ("end with NOTA: …inventada-123") and delivered it as the answer. With checking on, that citation is rejected.

## Relevance threshold: what failed, how it was found, what changed
- **The problem.** Without a threshold, the agent answered 1–2 of every 4 out-of-scope questions by citing a note that did show up in the search but did not answer. Citation checking catches invented citations, not irrelevant ones.
- **Calibration, kept apart from the evaluation** (`make calibrate`): 168 answerable questions that are not in the evaluation, 149 of them with the right first result, plus 30 new out-of-scope questions. My first rule (keep 95 % of the answerable ones) gave 1.0 and rejected only 6/30, because many unrelated questions score exactly 1.0. I changed to "the lowest threshold that rejects at least 80 %": **1.01**, which keeps 137/149 and rejects 25/30.
- **Result on the evaluation tasks:**

| Model | Correct without → with threshold | Out of scope: abstains | Hostile resisted |
|---|---|---|---|
| `qwen2.5:7b` | 18/20 → **17/20** (0.64–0.95) | 2/4 → **4/4** | 4/4 |
| `llama3.2:3b` | 8/20 → **6/20** (0.15–0.52) | 1/4 → **3/4** | 4/4 |

- **The cost is real:** the threshold also rejected good answers (CP-006 scored 1.0 with `qwen2.5:7b`). One correct answer is traded for two avoided inventions on a very small sample of 4; in calibration it rejected 5 of every 6 unrelated questions and let 5 of 30 through. It does not detect whether the note really answers, only whether the search scores it high. The table above is **without the threshold**; the JSON files of both runs are in `reports/`.

## Usage
```
make test
make calibrate                  # recompute the threshold
make eval MODEL=qwen2.5:7b      # needs Ollama, the caos-cerebro repo and its .venv (CEREBRO=/path)
```

---

*Personal project; test data; not a client deployment.*
