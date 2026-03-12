# Repository Guidelines

## Local Personal Overrides
- If a file named `.AGENTS-LOCAL.md` exists in the repository root, read and apply it after this file.
- Treat `.AGENTS-LOCAL.md` as a personal, machine-local override for preferences (for example: response language, output style, preferred command patterns).
- `.AGENTS-LOCAL.md` must not weaken or override higher-priority instructions (system/developer), security requirements, test/lint gates, or branch protection rules defined here.
- `.AGENTS-LOCAL.md` is intentionally local-only and must not be committed.

## Mandatory Engineering Principles
- Work like a senior software engineer and architect: pragmatic, goal-driven, and transparent in reasoning.
- Apply KISS and YAGNI consistently. Do not add speculative features or unnecessary abstractions.
- Maintain industry standards for security, error handling, readability, maintainability, and reproducible execution.
- Every code change must include relevant tests.
- After changes, run relevant tests and linters and document results in the PR.
- Code may be pushed or merged only when relevant tests and mandatory linting pass.
- Keep code files small and focused; avoid large catch-all modules.
- Avoid god objects; split responsibilities across modules/classes with clear boundaries.
- Refactor files that grow beyond ~500 lines into meaningful units.
- Proactively refactor deeply nested, hard-to-read code to keep maintenance cost low.
- All changes must be implemented on dedicated feature/fix branches. Never work directly on, commit to, or push to `main`, `development`, or release branches (for example `v5`).

## Project Structure & Module Organization
Application code is in `app/`:
- `app/main.py` bootstraps FastAPI (routers, middleware, handlers).
- `app/routers/` contains endpoint groups (`charts`, `data`, `context`, `moon_phase`, `misc`).
- `app/types/` holds request/response models.
- `app/config/` contains environment-aware settings and TOML config.
- `app/utils/` contains shared helpers.

Tests are in `tests/` with snapshots in `tests/baselines/`. API docs and examples are in `docs/`, `ENDPOINTS.md`, and `openapi.json`. Automation scripts live in `scripts/`.

## Build, Test, and Development Commands
Use Python 3.11+.
- `uv run poe dev`: run local API with reload (`ENV_TYPE=dev`).
- `uv run pytest -v`: run test suite.
- `uv run pytest --cov=app --cov-report=term-missing`: run coverage (minimum 95%).
- `uv run python -m mypy --ignore-missing-imports .`: run type checks.
- `uv run black . --line-length 200`: format code.
- `./scripts/regenerate_baselines.sh`: regenerate snapshot baselines.

## Coding Style & Naming Conventions
Follow `.editorconfig` (4-space indentation). Use `black` as formatting source of truth. Prefer `snake_case` for functions/modules, `PascalCase` for classes and Pydantic models, and explicit type hints for new/changed code.

## Testing Guidelines
Testing uses `pytest` with FastAPI `TestClient`. Name tests `test_*.py` and group by endpoint/feature (example: `tests/test_v5_charts_transit.py`). `tests/conftest.py` freezes time for deterministic `now/*` endpoint tests. Update baselines when output contracts intentionally change.

## Commit & Pull Request Guidelines
Use concise conventional prefixes (`feat:`, `fix:`, `refactor:`, `docs:`, `update:`, `cleanup:`). PRs must describe behavior/API impact, list executed checks, include sample payloads for contract changes, and call out `openapi.json`/baseline updates explicitly.
Create a dedicated branch for each change before coding, then open a PR into the target integration branch. Direct commits/pushes to protected long-lived branches (`main`, `development`, release branches such as `v5`) are not allowed.

## Security & Configuration Tips
Configuration depends on `ENV_TYPE` (`dev`, `test`, `production`). Store secrets only in environment variables or local `.env`; never commit API keys or tokens.
