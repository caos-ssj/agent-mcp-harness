# PROGRESS.md — `agent-mcp-harness`

> **Registro histórico (2026-11-14).** Las cifras de abajo corresponden a esa fecha. Verificación real ejecutada el **2026-12-18**: `19 passed` con pytest 9.2.0. Este archivo no es evidencia vigente por sí mismo.

## Current State (2026-11-14)
- **Status:** Complete empirical benchmark & policy guardrail reference
- **Test Suite:** `19 passed` (`pytest -q`)
- **Benchmark Results:** `18/20` direct retrieval, `17/20` (`qwen2.5:7b` MCP + calibrated gate), `4/4` hostile abstention, `7/7` fabricated citations blocked.

## Completed Milestones
- [x] MCP tool policy guard (`agent/guard.py`) blocking path traversal, unauthorized tools, and low-relevance hits.
- [x] Bounded agent loop (`agent/loop.py`) with deterministic citation verification.
- [x] Threshold calibration (`agent/calibrate.py`) and comparative evaluation (`reports/`).
- [x] Bilingual documentation (`README.md`, `README.es.md`) and `AGENTS.md` router.
