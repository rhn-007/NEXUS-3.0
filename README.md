<div align="center">
  <img alt="NEXUS" src="assets/nexus-horizontal.svg" width="400">

  <p><i>Personal AI, On Personal Devices.</i></p>

  <p>
    <a href="https://scalingintelligence.stanford.edu/blogs/openjarvis/"><img src="https://img.shields.io/badge/project-NEXUS-blue" alt="Project"></a>
    <a href="https://github.com/rhn-007/NEXUS-3.0/tree/andrew/hybrid-paradigms/docs"><img src="https://img.shields.io/badge/docs-mkdocs-blue" alt="Docs"></a>
    <img src="https://img.shields.io/badge/python-%3E%3D3.10-blue" alt="Python">
    <img src="https://img.shields.io/badge/license-Apache%202.0-green" alt="License">
    <a href="https://github.com/rhn-007/NEXUS-3.0/discussions"><img src="https://img.shields.io/badge/discord-join-7289da?logo=discord&logoColor=white" alt="Discord"></a>
    <a href="https://github.com/rhn-007/NEXUS-3.0"><img src="https://img.shields.io/badge/X-@NEXUSAI-black?logo=x&logoColor=white" alt="X / Twitter"></a>
  </p>
</div>

---

> **[Documentation](https://github.com/rhn-007/NEXUS-3.0/tree/andrew/hybrid-paradigms/docs)**
>
> **[Project Site](https://scalingintelligence.stanford.edu/blogs/openjarvis/)**
>
> **[Leaderboard](https://github.com/rhn-007/NEXUS-3.0/tree/andrew/hybrid-paradigms/docsleaderboard/)**
>
> **[Roadmap](https://github.com/rhn-007/NEXUS-3.0/tree/andrew/hybrid-paradigms/docsdevelopment/roadmap/)**

## Why NEXUS?

Personal AI agents are exploding in popularity, but nearly all of them still route intelligence through cloud APIs. Your "personal" AI continues to depend on someone else's server. At the same time, our [Intelligence Per Watt](https://www.intelligence-per-watt.ai/) research showed that local language models already handle 88.7% of single-turn chat and reasoning queries, with intelligence efficiency improving 5.3× from 2023 to 2025. The models and hardware are increasingly ready. What has been missing is the software stack to make local-first personal AI practical.

NEXUS brings that stack together. It is a framework for local-first personal AI, built around three core ideas: shared primitives for building on-device agents; evaluations that treat energy, FLOPs, latency, and dollar cost as first-class constraints alongside accuracy; and a learning loop that improves models using local trace data. The goal is simple: make it possible to build personal AI agents that run locally by default, calling the cloud only when truly necessary. NEXUS combines those capabilities in a practical personal assistant while preserving the framework’s modular architecture.

## Installation

**Windows desktop (NEXUS 3.0):**

1. Install [Git](https://git-scm.com/), [uv](https://docs.astral.sh/uv/), Python 3.13, and [Ollama](https://ollama.com/download).
2. Clone this repository and open its folder.
3. Double-click **`NEXUS.bat`**.

The launcher retrieves the native PySide6 desktop implementation from the NEXUS 2.0 `feature/nexus-desktop-ui-ultron` branch into `%LOCALAPPDATA%\\NEXUS-3.0`, creates a separate Python environment there, installs its dependencies, and starts `python -m desktop.main`. It does not invoke the Tauri/Vite frontend or require Node.js or Rust. NEXUS 3.0 runtime data is stored separately from the NEXUS 2.0 repository.

**Desktop developer setup:** the native interface source is the NEXUS 2.0 desktop branch. Its source checkout and isolated environment are managed by `NEXUS.bat`; run the launcher to start the same desktop entry point used by the application.

## Quick Start

**Windows:** double-click `NEXUS.bat` in the repository root.

**Python CLI:**

```powershell
uv sync --locked --extra server
uv run nexus --help
uv run nexus
```

`nexus init --preset <name>` switches to a starter config. Available presets: `morning-digest-mac`, `morning-digest-linux`, `morning-digest-minimal`, `deep-research`, `code-assistant`, `scheduled-monitor`, `chat-simple`.

## Starter Configs

Install any preset with one command:

```bash
uv run nexus init --preset morning-digest-mac   # or any preset below
```

> Prefix every `nexus ...` invocation with `uv run`, or activate the venv first (`source .venv/bin/activate`) so plain `nexus ...` works for the rest of your shell session.

| Preset | Use Case | What it does |
|--------|----------|-------------|
| `morning-digest-mac` | Daily Briefing (Mac) | Spoken briefing from email, calendar, health, news with Jarvis voice |
| `morning-digest-linux` | Daily Briefing (Linux) | Same, with vLLM support for GPU servers |
| `morning-digest-minimal` | Daily Briefing (minimal) | Just Gmail + Calendar, runs on any machine |
| `deep-research` | Research Assistant | Multi-hop research across indexed docs with citations |
| `code-assistant` | Code Companion | Agent with code execution, file I/O, and shell access |
| `scheduled-monitor` | Persistent Monitor | Stateful agent that runs on a schedule with memory |
| `chat-simple` | Simple Chat | Lightweight conversation, no tools needed |

```bash
# Example: Morning Digest on Mac
uv run nexus init --preset morning-digest-mac
uv run nexus connect gdrive          # one OAuth flow covers Gmail, Calendar, Tasks
uv run nexus digest --fresh          # generate and play your first briefing

# Example: Deep Research
uv run nexus init --preset deep-research
uv run nexus memory index ./docs/    # requires the Rust extension — see Setup above
uv run nexus ask "Summarize all emails about Project X"
```

### Skills

Skills teach agents how to better use tools and improve their reasoning. Every skill is a tool — agents discover them from a catalog and invoke them on demand.

```bash
# Install skills from public sources
nexus skill install hermes:arxiv
nexus skill sync hermes --category research

# Use skills with any agent
nexus ask "Use the code-explainer skill to explain this Python code: for i in range(5): print(i*2)"

# Optimize skills from your trace history
nexus optimize skills --policy dspy

# Benchmark the impact
nexus bench skills --max-samples 5 --seeds 42
```

Import from [Hermes Agent](https://github.com/NousResearch/hermes-agent) (~150 skills), [OpenClaw](https://github.com/openclaw/skills) (~13,700 community skills), or any GitHub repo. Skills follow the [agentskills.io](https://agentskills.io/specification) open standard.

See the [Skills User Guide](https://github.com/rhn-007/NEXUS-3.0/tree/andrew/hybrid-paradigms/docsuser-guide/skills/) and [Skills Tutorial](https://github.com/rhn-007/NEXUS-3.0/tree/andrew/hybrid-paradigms/docstutorials/skills-workflow/) for details.

### Built-in Agents

NEXUS ships with eight built-in agents across three execution modes (on-demand, scheduled, continuous):

| Agent | Type | What it does |
|-------|------|-------------|
| `morning_digest` | Scheduled | Daily briefing from email, calendar, health, news — with TTS audio |
| `deep_research` | On-demand | Multi-hop research with citations across web and local docs |
| `monitor_operative` | Continuous | Long-horizon monitoring with memory, compression, and retrieval |
| `orchestrator` | On-demand | Multi-turn reasoning with automatic tool selection |
| `native_react` | On-demand | ReAct (Thought-Action-Observation) loop agent |
| `operative` | Continuous | Persistent autonomous agent with state management |
| `native_openhands` | On-demand | CodeAct — generates and executes Python code |
| `simple` | On-demand | Single-turn chat, no tools |

See the [User Guide](https://github.com/rhn-007/NEXUS-3.0/tree/andrew/hybrid-paradigms/docsuser-guide/morning-digest/) and [Tutorials](https://github.com/rhn-007/NEXUS-3.0/tree/andrew/hybrid-paradigms/docstutorials/) for detailed setup instructions.

Full documentation — including Docker deployment, cloud engines, development setup, and tutorials — at **[NEXUS documentation](https://github.com/rhn-007/NEXUS-3.0/tree/andrew/hybrid-paradigms/docs)**.

## Community

- **GitHub:** [github.com/open-jarvis/NEXUS](https://github.com/rhn-007/NEXUS-3.0)
- **Discord:** [discord.gg/YZZRxCAhmm](https://discord.gg/YZZRxCAhmm)
- **X / Twitter:** [@NEXUSAI](https://x.com/NEXUSAI)
- **Docs:** [NEXUS documentation](https://github.com/rhn-007/NEXUS-3.0/tree/andrew/hybrid-paradigms/docs)

## Contributing

We welcome contributions! See the [Contributing Guide](CONTRIBUTING.md) for incentives, contribution types, and the PR process.

Quick start for contributors:

```bash
git clone https://github.com/rhn-007/NEXUS-3.0.git
cd NEXUS
uv sync --extra dev
uv run pre-commit install
uv run pytest tests/ -v
```

Browse the [Roadmap](https://github.com/rhn-007/NEXUS-3.0/tree/andrew/hybrid-paradigms/docsdevelopment/roadmap/) for areas where help is needed. Comment **"take"** on any issue to get auto-assigned.

## About

NEXUS is part of [Intelligence Per Watt](https://www.intelligence-per-watt.ai/), a research initiative studying the intelligence efficiency of AI systems. The project is developed at [Hazy Research](https://hazyresearch.stanford.edu/) and the [Scaling Intelligence Lab](https://scalingintelligence.stanford.edu/) at [Stanford SAIL](https://ai.stanford.edu/).

## Sponsors

<p>
  <a href="https://www.laude.org/">Laude Institute</a> &bull;
  <a href="https://datascience.stanford.edu/marlowe">Stanford Marlowe</a> &bull;
  <a href="https://cloud.google.com/">Google Cloud Platform</a> &bull;
  <a href="https://lambda.ai/">Lambda Labs</a> &bull;
  <a href="https://ollama.com/">Ollama</a> &bull;
  <a href="https://research.ibm.com/">IBM Research</a> &bull;
  <a href="https://hai.stanford.edu/">Stanford HAI</a>
</p>

## Citation
```bibtex
@misc{saadfalcon2026openjarvispersonalaipersonal,
      title={OpenJarvis: Personal AI, On Personal Devices}, 
      author={Jon Saad-Falcon and Avanika Narayan and Robby Manihani and Tanvir Bhathal and Herumb Shandilya and Hakki Orhun Akengin and Gabriel Bo and Andrew Park and Matthew Hart and Caia Costello and Chuan Li and Christopher Ré and Azalia Mirhoseini},
      year={2026},
      eprint={2605.17172},
      archivePrefix={arXiv},
      primaryClass={cs.LG},
      url={https://arxiv.org/abs/2605.17172}, 
}
```

## License

[Apache 2.0](LICENSE)
