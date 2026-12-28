# NEXUS 3.0 installation

## Windows desktop

Install [uv](https://docs.astral.sh/uv/), [Node.js 20 or newer](https://nodejs.org/),
[Rust](https://www.rust-lang.org/tools/install), and [Ollama](https://ollama.com/download).
Then double-click **`NEXUS.bat`** in the repository root. The launcher resolves its
own directory, uses the repository's `uv.lock` and `package-lock.json`, prepares
a project-local Python environment, and starts the Tauri desktop application.

The launcher sets a separate NEXUS data directory under the current Windows user's
local application data folder. It does not use the NEXUS 2.0 virtual environment
or terminate unrelated services.

## Cross-platform CLI bootstrap (legacy)

The remaining sections describe the retained shell-based CLI bootstrap for
macOS, Linux, and WSL2. It uses the legacy `jarvis` command alias and
`openjarvis` Python import namespace for compatibility. It is separate from
the Windows NEXUS desktop launcher.

