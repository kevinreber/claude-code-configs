# Claude Code Configurations Library

A portable collection of reusable Claude Code configurations for consistent AI-assisted development across devices and projects.

## Structure

```
.
├── agents/             # Reusable custom agents
├── commands/           # Slash commands (.md files)
├── skills/             # Skills for specialized tasks
├── hooks/              # Hook configurations (pre/post tool execution)
├── templates/          # CLAUDE.md templates for different project types
├── guardrails/         # Safety and constraint configurations
├── mcp-servers/        # MCP server configurations
├── settings/           # Global settings and personal instructions
├── statusline/         # Custom statusline script and settings
└── install.sh          # Installation script
```

## Quick Start

### Install Everything
```bash
./install.sh --all
```

### Install Specific Components
```bash
./install.sh --commands         # Just slash commands
./install.sh --agents           # Just custom agents
./install.sh --skills           # Just repo-tracked skills
./install.sh --external-skills  # Third-party community skills (3D/visualization) & deps
./install.sh --hooks            # Just hooks
./install.sh --guardrails       # Just guardrails
```

### Manual Installation
Copy desired configurations to your `~/.claude/` directory:
```bash
cp -r commands/* ~/.claude/commands/
cp -r agents/* ~/.claude/agents/
cp -r skills/* ~/.claude/skills/
```

### Use in claude.ai and cloud sessions (plugin)

This repo is also a plugin marketplace. The `kevinreber-skills` plugin contains
everything in `skills/`, `commands/`, and `agents/`. Hooks, settings, guardrails,
and templates are not part of it.

1. Open [Customize > Plugins](https://claude.ai/customize/plugins) and choose
   **Add > Add marketplace**.
2. Enter `kevinreber/claude-code-configs`, leave **Sync automatically** on, and
   select **Sync**.
3. Add the `kevinreber-skills` plugin.

New cloud sessions then load the skills as `/kevinreber-skills:<name>`. Neither
manifest sets a `version`, so every push to `main` counts as an update.

**On a computer that uses `install.sh`**, the plugin also syncs from your
claude.ai account, so each skill would appear twice (`/validate` and
`/kevinreber-skills:validate`). Turn the synced copy off there:

```bash
claude plugin disable kevinreber-skills@synced
```

`./install.sh --settings` and `--all` set this too, through
`settings/global-settings.json`. On a computer without `install.sh`, leave the
synced copy on.

`daily-recap-v2`, `daily-review-v2`, and `sync-from-global` need files on your
own computer, so they do not work in cloud sessions.

Do not add a top-level `bin/` folder: claude.ai refuses plugins that have one.
Run `claude plugin validate .` after changing the manifests.

## Components

### Custom agents (`/agents`)
- `pr-shepherd` - Safely drive requested PR review, validation, and CI work
- `config-reviewer` - Review configuration-library changes
- `pr-reviewer` - Review pull requests with focused findings
- `setup-guide` - Recommend and install repository components
- `vault-health-checker`, `vault-researcher` - Maintain and query personal vaults

### Slash Commands (`/commands`)
Custom commands invoked with `/command-name` in Claude Code:
- `/review` - Code review with security focus
- `/test-plan` - Generate comprehensive test plans
- `/refactor` - Suggest refactoring improvements
- `/explain` - Deep code explanation
- `/commit` - Smart commit message generation
- `/pr` - Pull request description generator
- `/debug` - Systematic debugging assistant
- `/docs` - Documentation generator
- `/perf` - Performance analysis

### Skills
Specialized capabilities for domain-specific tasks:

**Language skills** (global reference guides for idiomatic code):
- `rust` - Error handling, async/Tokio, clippy, ownership patterns
- `typescript` - Strict mode, type utilities, async patterns, tooling
- `python` - Type hints, uv/ruff, async, pytest, dataclasses, FastAPI
- `react` - Hooks patterns, component design, state management, performance
- `go` - Error handling, interfaces, concurrency, context, table-driven tests
- `bash` - Safe scripting, quoting, traps, idempotency, portability

**Workflow skills**:
- `fable` - Fable-class working discipline (outcome-first output, finish-the-turn autonomy) for smaller models
- `validate` - Multi-lens validation of recent changes
- `pr-create`, `pr-review`, `pr-simplicity-review`, `pr-comments-fix`, `pr-update` - Pull-request lifecycle
- `pr-pipeline`, `pr-babysit` - End-to-end PR orchestration and monitoring
- `worktree-gc` - Safe Git worktree inventory and cleanup
- `handoff` - Write a self-contained handoff and, inside Herdr, open a fresh agent session beside the current one that picks up the work
- `diagram` - Editable architecture and process diagrams
- `perf-sweep` - Evidence-backed performance opportunity scan
- `docs-drift` - Documentation-versus-implementation audit

**Design skills**:
- `city-skyline` - Animated SVG city skylines in looping parallax layers, with a night mode

**External / community skills (3D, simulations & visual explainers)**:

These third-party skills are installed directly to `~/.claude/skills/` rather than vendored into this repo (~185 MB of `node_modules`, demo videos, and pre-built examples) and are excluded in [`sync/sync-config.json`](sync/sync-config.json) so `/sync-from-global` stays lean. Install all 7 + their npm/Playwright dependencies on any machine with:

```bash
./install.sh --external-skills
```

| Skill | Source | What it does | Example use case |
|---|---|---|---|
| `/teardown` | [elvarofficial/teardown](https://github.com/elvarofficial/teardown) | Turns any physical machine or mechanism into an interactive offline 3D Three.js simulator you can pull apart, with live telemetry panels, auto-tour mode, and 60 fps video/procedural-audio export. | *"Build me a simulator of a 4-stroke motorcycle engine I can take apart and record a 20-second video of it."* |
| `/anatomy` | [wheresryan22/anatomy](https://github.com/wheresryan22/anatomy) | Explains an abstract technical idea by inventing a crafted, interactive isometric physical object (SVG, optional WebGL shaders, or 3D mode) with live readouts and A4 PDF printing. | `"/anatomy explain how a token bucket rate limiter works, interactive"` |
| `/factory` | [AirsupHQ/factory-skill](https://github.com/AirsupHQ/factory-skill) | Turns a one-line factory description into a live 3D tilt-shift miniature driven by a discrete-event simulation (cycle times, finite buffers, breakdowns, throughput HUD, and pulsing bottleneck detection). | `"/factory a line that makes 2,000 e-bike motors a day"` |
| `/tinycharts` | [april-zhu.com/tinycharts](https://april-zhu.com/tinycharts) | Draws interactive, hand-drawn sketchbook sheets (9 diagram types) backed by a verified statechart whose buttons step through every state transition. | *"Draw a Tinycharts sheet showing how a letter gets delivered from mailbox to doorstep."* |
| `/seecode` | [Aryanutkarsh/SeeCode](https://github.com/Aryanutkarsh/SeeCode) | Generates animated, explorable editorial diagrams in 45 types (architecture, sequence, ER, sankey, isometric, exploded views) from compact JSON specs, with PNG/SVG/GIF/MP4 export and codebase scanning. | *"Use SeeCode to diagram our auth flow from login endpoint to Postgres and JWT session, and export as SVG for docs."* |
| `/anima` | [Garinmckayl/anima](https://github.com/Garinmckayl/anima) | Builds interactive, scientifically sourced isometric biology, neurobiology, and pharmacology figures with mechanism toggles, live readouts, and pinned citations for every number. | `"/anima visualize semaglutide acting on a pancreatic beta cell with glucose-dependent insulin release and cited numbers"` |
| `/machine` | [AirsupHQ/machine-skill](https://github.com/AirsupHQ/machine-skill) | Generates photoreal, physics-driven 3D machine simulations in a single HTML file with PBR materials, real-dimension solvers, cutaway/explode/x-ray/break modes, and a 20–30 s film recorder. | `"/machine a turbofan jet engine, the kind that pushes a widebody off the runway"` |

<details>
<summary><b>Manual install & prerequisites</b></summary>

Requires **Node.js 20+**, **Python 3**, **FFmpeg** (for video export), and **Chrome/Chromium** (Playwright Chromium is installed automatically by `./install.sh --external-skills`).

```bash
# 6 GitHub-hosted skills (update later with: npx skills update -g)
npx -y skills add elvarofficial/teardown -g -a claude-code -y
npx -y skills add wheresryan22/anatomy -g -a claude-code -y
npx -y skills add AirsupHQ/factory-skill -g -a claude-code -y
npx -y skills add Aryanutkarsh/SeeCode -g -a claude-code -y
npx -y skills add Garinmckayl/anima -g -a claude-code -y
npx -y skills add AirsupHQ/machine-skill -g -a claude-code -y

# TinyCharts (tarball)
mkdir -p ~/.claude/skills && curl -fsSL https://april-zhu.com/tinycharts/tinycharts.tar.gz | tar -xz -C ~/.claude/skills

# Per-skill npm & Playwright Chromium dependencies
npm install --prefix ~/.claude/skills/teardown && ~/.claude/skills/teardown/node_modules/.bin/playwright install chromium
npm install --prefix ~/.claude/skills/machine && ~/.claude/skills/machine/node_modules/.bin/playwright install chromium
npm install --prefix ~/.claude/skills/factory playwright
npm ci --prefix ~/.claude/skills/anima/ani
```

</details>

### Hooks
Event-driven automations:
- `pre-commit-lint` - Run linters before commits
- `post-edit-format` - Auto-format after edits
- `notification` - Desktop notifications on completion

### Templates
Project-specific CLAUDE.md files:
- `typescript-node` - Node.js/TypeScript projects
- `python-fastapi` - Python FastAPI projects
- `react-frontend` - React/Next.js frontends
- `rust-cli` - Rust CLI applications
- `go-service` - Go microservices
- `monorepo` - Monorepo configurations

### Guardrails
Safety constraints and boundaries:
- `no-secrets` - Prevent committing sensitive data
- `style-enforcement` - Enforce coding standards
- `scope-limits` - Restrict file/directory access
- `confirmation-required` - Require confirmation for destructive ops

### MCP Servers
Model Context Protocol server templates. They intentionally reference local
placeholder executables: review and install an approved server, then replace
the command path.
- `github` - GitHub integration
- `filesystem` - Extended file operations
- `database` - Database connections
- `custom` - Template for custom servers

### Statusline
Custom statusline script that displays session info in the Claude Code terminal:
```
👤 kreber[a1b2c3d4] | 🤖 Claude Sonnet 4.6 | 📊 [====                ] 21% | 42k/200k | 🪙 $0.13 | 🌿 main | ✏️  +12 -3 | 📁 my-project
```
See [`statusline/README.md`](statusline/README.md) for installation and customization details.

## Usage Examples

### Using a Slash Command
```
/review src/auth/login.ts
```

### Combining Components
Create a project-specific setup by combining templates:
```bash
# For a TypeScript API project
cat templates/typescript-node/CLAUDE.md > ./CLAUDE.md
cat guardrails/no-secrets.md >> ./CLAUDE.md
```

## Customization

Each component is designed to be:
1. **Standalone** - Works independently
2. **Composable** - Combine multiple configs
3. **Customizable** - Edit to fit your needs

## Contributing

Add your own configurations:
1. Create the config file in the appropriate directory
2. Follow the naming convention: `kebab-case.md`
3. Include a header comment explaining the purpose

## Multi-device workflow

This repo is designed to be the **shared, sanitized superset** of Claude Code configs across multiple devices (e.g., a work laptop and a personal laptop). Two scripts handle the bidirectional flow:

```
       ┌────────────────────────┐
       │  ~/.claude/  (device)  │
       └──────┬──────────▲──────┘
              │          │
   /sync-from-global   ./install.sh
   (sanitize → repo)   (repo → ~/.claude/)
              │          │
              ▼          │
       ┌────────────────────────┐
       │   claude-code-configs  │
       │   (shared via git)     │
       └────────────────────────┘
```

### Sync direction 1: device → repo (`/sync-from-global`)

Pulls your global `~/.claude/` configs into the repo, stripping private
plugins, internal URLs, user identifiers, and device-only paths. Two-pass with
diff review — see [`skills/sync-from-global/SKILL.md`](skills/sync-from-global/SKILL.md).

**Important: this is additive, never destructive.**
- Pass 2 only **copies** staged files into the repo. It does not delete.
- Files that exist in the repo but not in this device's `~/.claude/` are listed under "Repo-only" in the pass 1 summary and are **left untouched** on apply.
- This means each device contributes its slice of generic skills to the union; nothing gets removed when another device syncs.

### Sync direction 2: repo → device (`install.sh`)

Pushes the repo's configs into a device's `~/.claude/`:

```bash
# On a new device
git clone <this-repo> ~/claude-code-configs
cd ~/claude-code-configs && ./install.sh --all

# Or use symlinks so `git pull` instantly updates ~/.claude/ — recommended
./install.sh --symlink --all
```

### Recommended workflow for keeping devices in sync

1. **Pick a primary "writer" device** — the one where new configs evolve fastest. For most people this is the work laptop.
2. **On the writer device**: when you've added/refined skills globally, run `/sync-from-global` → review the diff → commit → push.
3. **On reader devices**: install with `./install.sh --symlink --all`. After that, `git pull` is enough — your `~/.claude/` updates instantly via symlinks.
4. **For per-device customizations**: use `*.local.md` and `*.local.json` filenames — these are gitignored, so they stay on the device that needs them.
5. **Conflict prevention**: avoid editing `~/.claude/<file>` directly on a "reader" device. Edit the repo file instead, push, then pull on the writer.

### Cadence

`/sync-from-global` should run when there's drift to capture, not on a fixed schedule:

- **Event-based (primary)**: after you install a new plugin globally, get a plugin update that adds new skills, or notice you've been editing skills directly in `~/.claude/` instead of in the repo.
- **Periodic safety net (every few weeks)**: even if you don't think anything's drifted, it's worth a pass to catch things you forgot about — plugin auto-updates, skills you tweaked in passing. Pass 1 is cheap (it stages and shows a diff; if nothing meaningful changed, you skip pass 2). Treat it like `git fetch` for your global state.
- **Don't over-run it**: weekly is fine, daily is overkill. The two-pass review takes ~5 minutes once you know the workflow; running it constantly produces more noise than signal.

If `/sync-from-global` consistently produces no meaningful changes, that's a signal you're doing the right thing — editing the repo first and letting `install.sh` push out, instead of editing `~/.claude/` directly.

### What about putting `~/.claude/` itself under git (Obsidian-vault style)?

**Not recommended.** Unlike an Obsidian vault (mostly stable text content), `~/.claude/` is a runtime data directory: `activity.db`, `history.jsonl`, `sessions/`, `paste-cache/`, `statsig/`, `projects/` all change constantly and would create endless merge conflicts. Plus, work-device `~/.claude/` contains internal plugins and settings that shouldn't go to a personal/public remote. The two-script flow above keeps the sanitized, sharable parts in git and the runtime/work-specific parts on each device where they belong.

## License

MIT - Use freely across personal and professional projects.
