<div align="center">
  <img alt="NEXUS" src="assets/nexus-horizontal.svg" width="460">

  <p><i>Personal intelligence. On your machine.</i></p>
  <p><strong>NEXUS 3.0</strong> — a local-first AI assistant for chat, agents, research, memory, tools, and model integrations.</p>
  <a href="https://github.com/rhn-007/NEXUS-3.0">GitHub repository</a>
</div>

---

## What is NEXUS?

NEXUS is a modular personal AI assistant designed to run on your own hardware. It brings together local and cloud model integrations, agent execution, tool use, research workflows, persistent memory, and system observability in one application.

The NEXUS 3.0 desktop experience is built with Tauri, React, and a Python API backend. The underlying framework and its existing capabilities remain intact; this repository adds the NEXUS application identity and Windows launch workflow without replacing the agent, inference, memory, research, or tool systems.

## Windows desktop

1. Install [uv](https://docs.astral.sh/uv/), [Node.js 20 or newer](https://nodejs.org/), [Rust](https://www.rust-lang.org/tools/install), and [Ollama](https://ollama.com/download).
2. Open the NEXUS 3.0 repository folder.
3. Double-click **`NEXUS.bat`**.

The launcher uses the repository's `uv.lock` and `frontend/package-lock.json`, prepares the project-local Python environment, installs frontend packages when needed, and starts the Tauri desktop application. The desktop application owns its backend and inference-service startup; the launcher does not start a second backend or terminate unrelated services.

The first launch can take longer while dependencies and the configured model are prepared. Startup diagnostics remain visible in the terminal.

## Development setup

### Python backend

```powershell
uv sync --locked --extra server --extra inference-cloud --extra inference-google
uv run nexus --help
uv run nexus serve --port 8000
```

The legacy `jarvis` command remains available as a compatibility alias for existing scripts and integrations.

### Frontend

```powershell
cd frontend
npm ci
npm run build
```

### Tauri desktop

```powershell
cd frontend
npm run tauri -- dev
```

## Core capabilities

- **Agent execution:** built-in agents, orchestration, scheduling, and multi-step execution.
- **Model integrations:** local inference and supported cloud providers.
- **Tool execution:** extensible tools, connectors, and integrations.
- **Research:** multi-hop research workflows and cited results.
- **Memory:** persistent storage, retrieval, and context injection.
- **Observability:** traces, telemetry, energy measurements, and dashboards.
- **Desktop integration:** native Tauri window, system tray, notifications, and overlay features.

## Project layout

- `src/openjarvis/` — Python framework and backend implementation. The import path is intentionally retained for compatibility.
- `frontend/` — React frontend and Tauri desktop application.
- `rust/` — Rust extensions and supporting crates.
- `configs/` — application and example configuration.
- `tests/` — existing automated test suite.
- `NEXUS.bat` — Windows desktop launcher.

## Configuration and environment isolation

The Windows launcher sets `NEXUS_ROOT`, `NEXUS_HOME`, and `UV_PROJECT_ENVIRONMENT` for this checkout. Python dependencies are installed in the repository-local `.venv`; NEXUS application data is stored separately under the current Windows user's local application data directory. Legacy package, module, and API identifiers are retained where they are part of the existing compatibility surface.

## License

This project retains the Apache 2.0 license. See [LICENSE](LICENSE).
