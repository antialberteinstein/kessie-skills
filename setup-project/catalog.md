# Catalog for /setup-project

The main proposal table (step 4) draws only from this file. Each item has a **signal**: propose it only
when that signal is found in the project, and state the signal in the proposal table. Web
suggestions (step 4b) are presented separately and installed only when the user picks them by name.

## Plugins (marketplace `claude-plugins-official`, enabled at project scope)

| Plugin | Signal | Needed on the machine |
|---|---|---|
| `typescript-lsp` | `tsconfig.json`, `package.json` with `typescript` | `typescript-language-server` (`npm i -g typescript typescript-language-server`) |
| `pyright-lsp` | `pyproject.toml`, `requirements*.txt`, `*.py` | `pyright` (`npm i -g pyright` or `pipx install pyright`) |
| `clangd-lsp` | `CMakeLists.txt`, `*.c`, `*.cpp`, `*.h`, `compile_commands.json` | `clangd` (macOS: `xcode-select --install` or `brew install llvm` · Fedora: `sudo dnf install clang-tools-extra`) |
| `rust-analyzer-lsp` | `Cargo.toml` | `rust-analyzer` |
| `gopls-lsp` | `go.mod` | `gopls` |
| `frontend-design` | the project has a web UI (React/Vue/Svelte, `index.html`, Tailwind) | — |

`impeccable` (its own marketplace `pbakaus/impeccable`): propose only when the project has a UI
**and** the user wants to polish the design. Don't enable it alongside `frontend-design`
unless the user asks.

Check binaries with `command -v`. If one is missing: the plugin can still be enabled, but report
the install command for the user to run. Never run `sudo` yourself.

## MCP (project scope, written to `./.mcp.json`)

| MCP | Signal | Add command | Needed on the machine |
|---|---|---|---|
| `hf` (Hugging Face Hub) | `transformers`, `datasets`, `huggingface_hub`, `unsloth`, `peft`, `trl` in dependencies | `claude mcp add --scope project --transport http hf https://huggingface.co/mcp` | — |
| `colab` (Google Colab) | `*.ipynb` with training code, or the user says they use Colab | `claude mcp add --scope project colab -- uvx git+https://github.com/googlecolab/colab-mcp` | `uvx` (install `uv`) |
| `playwright` | the project has a web UI (like `frontend-design`), or `playwright` in dependencies | `claude mcp add --scope project playwright -- npx @playwright/mcp@latest` | `npx` (Node) |

- `hf` needs no token for the basic tool set. To use tools that need sign-in, replace the URL with
  `https://huggingface.co/mcp?login`. Never write a hardcoded token into `.mcp.json`.
- `colab` controls the notebook open in the browser and runs code with the user's Google
  account. State this clearly in the proposal table. `uvx git+…` fetches the latest version on every
  run; if the user wants to pin it, append `@<commit>` to the URL.
- `context7` belongs to user scope (installed by the harness's `setup.sh`). Don't add it at project scope.
- `.mcp.json` is usually committed with the repo. Claude Code asks the user before enabling a
  project MCP server for the first time; don't set `enableAllProjectMcpServers`.

## ECC components (installed with `scripts/ecc-project.sh`)

The script automatically skips what already exists at user scope (`~/.claude/skills`, `~/.claude/agents`).

### ml — PyTorch, training, fine-tuning
Signal: `torch`, `transformers`, `unsloth`, `peft`, `lightning` in dependencies or imports; training `*.ipynb`.
- skills: `pytorch-patterns`, `mle-workflow`
- agents: `pytorch-build-resolver`, `mle-reviewer`

### rag — retrieval, embeddings, vector stores
Signal: `langchain`, `llama_index`, `chromadb`, `faiss`, `qdrant`, `pgvector`, embedding/index directories.
- agents: `rag-pipeline-reviewer`
- skills: `iterative-retrieval`

### llm-app — LLM API calls, agents
Signal: `anthropic`, `openai`, `@anthropic-ai/sdk`, `mcp`, `@modelcontextprotocol/sdk`.
- skills: `cost-aware-llm-pipeline`, `prompt-caching-strategy`, `agent-harness-construction`, `mcp-server-patterns`, `agent-security-hardening`

### fastapi
Signal: `fastapi` in dependencies.
- skills: `fastapi-patterns`
- agents: `fastapi-reviewer`

### python-test
Signal: `pytest` in dependencies or a Python `tests/` directory.
- skills: `python-testing`

### cpp
Signal: same as `clangd-lsp`.
- skills: `cpp-coding-standards`, `cpp-testing`
- agents: `cpp-build-resolver`, `cpp-reviewer`

### react
Signal: `react` in `package.json`.
- skills: `react-patterns`, `react-testing`, `frontend-patterns`, `accessibility`
- agents: `react-reviewer`

### database
Signal: `prisma/`, `alembic/`, `migrations/`, `psycopg`, `pg`, `sqlalchemy`, `*.sql` files.
- skills: `postgres-patterns`, `database-migrations`
- agents: `database-reviewer`

### container
Signal: `Dockerfile`, `docker-compose*.yml`, `compose*.yml`.
- skills: `docker-patterns`, `deployment-patterns`

## Never propose
- The `ecc@ecc` plugin, the ECC installer's profiles, the `common` rules.
- MCP filesystem, fetch, memory, sequential-thinking (Claude Code already has these), GitHub MCP
  (use `gh`), the community Kaggle MCP (use the `kaggle` CLI).
- `tdd-workflow`, `verification-loop`, `planner`, `tdd-guide`, `code-reviewer`, `orch-*`
  (overlap with Superpowers).
- Anything outside this catalog in the main proposal table. Other things appear only in
  the web suggestions part (step 4b), and are installed only when the user picks them by name.
