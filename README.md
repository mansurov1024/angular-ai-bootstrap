# Angular 22 + Multi-Agent AI-First Bootstrap

Two lightweight, idempotent shell scripts to configure any Angular 22 workspace on macOS / Linux for **VS Code** and **multi-agent AI-assisted engineering** (Claude Code, Cursor, GitHub Copilot, Codex, Antigravity).

## Quick Start (One-Liners)

### 1. Setup VS Code for Angular 22 (`.vscode/` + extensions)
```bash
curl -fsSL https://raw.githubusercontent.com/mansurov1024/angular-ai-bootstrap/main/scripts/setup-vscode-angular.sh | bash
```

Creates:
- `.vscode/settings.json` (Prettier, ESLint, local TypeScript SDK, Angular strict templates, Tailwind v4, MCP discovery)
- `.vscode/extensions.json` (recommended Angular 22 + Vitest + Tailwind stack)
- `.vscode/launch.json` (Chrome attach debugger for `localhost:4200`)
- Installs recommended VS Code extensions via `code` CLI (pass `--no-extensions` to skip).

### 2. Setup Multi-Agent AI-First Stack (`AGENTS.md` + 4 MCPs + Skills)
```bash
curl -fsSL https://raw.githubusercontent.com/mansurov1024/angular-ai-bootstrap/main/scripts/setup-ai-first.sh | bash
```

Creates:
- `AGENTS.md` — single source of truth for Angular 22, TypeScript `strict`, Signals/RxJS, security, and DoD standards
- Cross-agent adapters: `CLAUDE.md`, `.github/copilot-instructions.md`, `.cursor/rules/angular.mdc`
- 4 verified MCP servers (`angular-cli`, `context7`, `chrome-devtools`, `playwright`) in `.mcp.json`, `.cursor/mcp.json`, and `.vscode/mcp.json`
- Reusable Agent Skills in `.agents/skills/angular-review/SKILL.md` and `.agents/skills/verify-feature/SKILL.md`

## Options
- `--force`: overwrite existing config files (by default existing files are preserved).
- `--no-extensions`: (`setup-vscode-angular.sh` only) skip VS Code extension installation.

Example with flags:
```bash
curl -fsSL https://raw.githubusercontent.com/mansurov1024/angular-ai-bootstrap/main/scripts/setup-ai-first.sh | bash -s -- --force
```
