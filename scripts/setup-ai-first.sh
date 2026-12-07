#!/usr/bin/env bash
# ==============================================================================
# Multi-Agent AI-First Repo Setup Script (Claude / Cursor / Copilot / Codex / AGY)
#
# Usage (from any Angular project or empty folder):
#   ./scripts/setup-ai-first.sh [--force]
#
# One-liner from GitHub:
#   curl -fsSL https://raw.githubusercontent.com/mansurov1024/angular-ai-bootstrap/main/scripts/setup-ai-first.sh | bash
# ==============================================================================
set -euo pipefail

FORCE=false

for arg in "$@"; do
  case "$arg" in
    --force) FORCE=true ;;
    -h|--help)
      echo "Usage: $0 [--force]"
      echo "  --force  Overwrite existing AI / MCP / skill config files"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

write_file() {
  local target="$1"
  mkdir -p "$(dirname "$target")"
  if [[ -f "$target" && "$FORCE" != true ]]; then
    echo "  [skip]   $target (already exists; pass --force to overwrite)"
    cat >/dev/null
    return 0
  fi
  cat >"$target"
  echo "  [create] $target"
}

echo "🤖 Bootstrapping Multi-Agent AI-First setup in: $PWD"
echo ""

# 1. Single Source of Truth: AGENTS.md
write_file "AGENTS.md" <<'EOF'
# AGENTS.md — Angular 22 Engineering Standards

Single source of truth for all AI coding agents (Claude Code, Cursor, GitHub Copilot, Codex, Antigravity).

## TypeScript & Angular 22 Rules
- TypeScript `strict: true`: NEVER use `any` (use `unknown` + runtime type guards for untrusted/AI JSON).
- Standalone & OnPush are defaults in Angular 22: NEVER write `standalone: true` or `changeDetection: ChangeDetectionStrategy.OnPush`.
- Modern APIs only: `inject()`, `input()`, `output()`, `model()`, `computed()`, `linkedSignal()`, `resource()`/`rxResource()`/`httpResource()`, `@Service()`.
- Templates: native `@if`, `@for` (always with stable `track item.id`), `@switch`, `@let`, `@defer`. NEVER use `CommonModule`, `*ngIf`, `*ngFor`, `ngClass`, `ngStyle`.
- Host bindings: ALWAYS use `host: { ... }` inside `@Component`/`@Directive` (NEVER `@HostBinding`/`@HostListener`).
- Forms: prefer Signal Forms (`@angular/forms/signals`, `FormValueControl<T>`) or typed Reactive Forms.

## State, Reactivity & Lifecycle
- Signals / `@ngrx/signals` (`signalStore`) for synchronous UI state; expose readonly signals only.
- RxJS (`debounceTime`, `distinctUntilChanged`, `switchMap`, `bufferTime`, `tapResponse`) for async event streams.
- NEVER use `effect()` to derive state (use `computed()` / `linkedSignal()`).
- Always clean up timers, `ResizeObserver`, `rAF`, and subscriptions via `DestroyRef` / `takeUntilDestroyed()`.
- Browser-only DOM/Canvas setup belongs in `afterNextRender()` / `afterRenderEffect()` (SSR-safe).

## Security & Performance
- NEVER pass untrusted/LLM output to `bypassSecurityTrustHtml()` — use typed JSON specs + runtime validation + Widget Registry (or `DOMPurify` for Markdown).
- Batch DOM reads before DOM writes (avoid Layout Thrashing).
- Animate GPU-only properties (`transform`, `opacity`) and respect `prefers-reduced-motion`.

## Definition of Done (DoD)
- Follow Plan-First before non-trivial edits.
- Verify with `npm run build`, `npx ng test --watch=false`, and live browser check (Playwright / Chrome DevTools MCP).
EOF

# 2. Multi-Agent Adapters (Zero Duplication)
write_file "CLAUDE.md" <<'EOF'
@AGENTS.md
EOF

write_file ".github/copilot-instructions.md" <<'EOF'
Follow all engineering, Angular 22, TypeScript, security, and verification rules defined in `AGENTS.md` at the repository root.
EOF

write_file ".cursor/rules/angular.mdc" <<'EOF'
---
description: Angular 22, TypeScript, and AI-First engineering standards
alwaysApply: true
---

Read and strictly follow `AGENTS.md` at the repository root for all code generation, refactoring, testing, and review tasks.
EOF

# 3. All 4 Essential MCP Servers (angular-cli, context7, chrome-devtools, playwright)
MCP_SERVERS_JSON='{
  "mcpServers": {
    "angular-cli": {
      "command": "npx",
      "args": ["-y", "@angular/cli", "mcp"]
    },
    "context7": {
      "command": "npx",
      "args": ["-y", "@upstash/context7-mcp"]
    },
    "chrome-devtools": {
      "command": "npx",
      "args": ["-y", "chrome-devtools-mcp@latest"]
    },
    "playwright": {
      "command": "npx",
      "args": ["-y", "@playwright/mcp@latest"]
    }
  }
}'

printf '%s\n' "$MCP_SERVERS_JSON" | write_file ".mcp.json"
printf '%s\n' "$MCP_SERVERS_JSON" | write_file ".cursor/mcp.json"

write_file ".vscode/mcp.json" <<'EOF'
{
  "servers": {
    "angular-cli": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@angular/cli", "mcp"]
    },
    "context7": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@upstash/context7-mcp"]
    },
    "chrome-devtools": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "chrome-devtools-mcp@latest"]
    },
    "playwright": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@playwright/mcp@latest"]
    }
  }
}
EOF

# 4. Universal Agent Skills (.agents/skills/)
write_file ".agents/skills/angular-review/SKILL.md" <<'EOF'
---
name: angular-review
description: Principal Angular 22 code review checklist to catch common LLM hallucinations, performance bugs, memory leaks, and security issues.
---

# Angular 22 Code Review Checklist

Before finalizing any Angular code, check every changed file against these traps:
1. **Legacy Hallucinations**: No `standalone: true`, no explicit `ChangeDetectionStrategy.OnPush`, no `*ngIf`/`*ngFor`/`CommonModule`, no `@HostBinding`/`@HostListener`, no `ngClass`/`ngStyle`.
2. **Reactivity**: No `effect()` used for derived state (`computed`/`linkedSignal` instead). No in-place mutation of Signal arrays/objects (use `.set`/`.update`).
3. **RxJS Safety**: `catchError` / `tapResponse` MUST live *inside* `switchMap`, never outside (outer `catchError` kills the stream on first error). Use `switchMap` for search/fetch, `takeUntilDestroyed()` for subscriptions.
4. **Memory Leaks**: Every `setInterval`, `requestAnimationFrame`, `ResizeObserver`, and `addEventListener` cleaned up via `DestroyRef.onDestroy`. No unbounded module-level arrays/Maps.
5. **Security**: No `bypassSecurityTrustHtml` on untrusted/LLM data. No blind `as Type` casts on untrusted JSON (use `unknown` + runtime type guards).
EOF

write_file ".agents/skills/verify-feature/SKILL.md" <<'EOF'
---
name: verify-feature
description: Mandatory Definition of Done verification loop for Angular 22 changes (build, Vitest, and live browser inspection).
---

# Feature Verification Loop (DoD)

1. Run `npm run build` — must succeed with 0 TypeScript / template errors.
2. Run `npx ng test --watch=false` — all Vitest unit tests must pass.
3. Verify live UI via Playwright MCP or Chrome DevTools MCP:
   - 0 console errors or uncaught promise rejections.
   - Verify keyboard navigation (`Tab`, `Enter`, `Escape`) and responsive layout.
   - For data-heavy views, verify no Layout Thrashing or retained component memory leaks.
EOF

echo ""
echo "✅ Multi-Agent AI-First setup complete! (Claude Code, Cursor, VS Code Copilot, Codex, Antigravity)"
echo "   Tip: in VS Code, open .vscode/mcp.json and click 'Start' on each MCP server."
