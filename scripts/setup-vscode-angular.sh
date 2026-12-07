#!/usr/bin/env bash
# ==============================================================================
# VS Code Setup Script for Angular 22 + Tailwind v4 + Vitest (macOS / Linux)
#
# Usage (from any Angular workspace):
#   ./scripts/setup-vscode-angular.sh [--force] [--no-extensions]
#
# One-liner from GitHub:
#   curl -fsSL https://raw.githubusercontent.com/mansurov1024/angular-ai-bootstrap/main/scripts/setup-vscode-angular.sh | bash
# ==============================================================================
set -euo pipefail

FORCE=false
INSTALL_EXTENSIONS=true

for arg in "$@"; do
  case "$arg" in
    --force) FORCE=true ;;
    --no-extensions) INSTALL_EXTENSIONS=false ;;
    -h|--help)
      echo "Usage: $0 [--force] [--no-extensions]"
      echo "  --force          Overwrite existing .vscode files"
      echo "  --no-extensions  Skip installing VS Code extensions via 'code' CLI"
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

echo "💻 Configuring VS Code for Angular 22 in: $PWD"
echo ""

write_file ".vscode/settings.json" <<'EOF'
{
  "editor.formatOnSave": true,
  "editor.defaultFormatter": "esbenp.prettier-vscode",
  "editor.codeActionsOnSave": {
    "source.fixAll.eslint": "explicit",
    "source.organizeImports": "never"
  },
  "typescript.tsdk": "node_modules/typescript/lib",
  "typescript.preferences.importModuleSpecifier": "shortest",
  "typescript.updateImportsOnFileMove.enabled": "always",
  "angular.experimental-ivy": true,
  "angular.strictTemplates": true,
  "tailwindCSS.experimental.classRegex": [
    ["class:\\s*['\"`]([^'\"`]*)['\"`]", "([^'\"`]*)"]
  ],
  "files.associations": {
    "*.css": "tailwindcss"
  },
  "chat.mcp.discovery.enabled": true
}
EOF

write_file ".vscode/extensions.json" <<'EOF'
{
  "recommendations": [
    "Angular.ng-template",
    "bradlc.vscode-tailwindcss",
    "dbaeumer.vscode-eslint",
    "esbenp.prettier-vscode",
    "vitest.explorer",
    "usernamehw.errorlens"
  ]
}
EOF

write_file ".vscode/launch.json" <<'EOF'
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Launch Chrome (Angular 4200)",
      "type": "chrome",
      "request": "launch",
      "url": "http://localhost:4200",
      "webRoot": "${workspaceFolder}",
      "sourceMaps": true
    }
  ]
}
EOF

if [[ "$INSTALL_EXTENSIONS" == true ]]; then
  echo ""
  if command -v code >/dev/null 2>&1; then
    echo "📦 Installing recommended VS Code extensions..."
    EXTENSIONS=(
      "Angular.ng-template"
      "bradlc.vscode-tailwindcss"
      "dbaeumer.vscode-eslint"
      "esbenp.prettier-vscode"
      "vitest.explorer"
      "usernamehw.errorlens"
    )
    for ext in "${EXTENSIONS[@]}"; do
      code --install-extension "$ext" --force >/dev/null 2>&1 && echo "  [ok]     $ext" || echo "  [warn]   failed to install $ext"
    done
  else
    echo "ℹ️  'code' CLI not found in PATH — skipped extension install."
    echo "   (In VS Code: Cmd+Shift+P -> 'Shell Command: Install code command in PATH')"
  fi
fi

echo ""
echo "✅ VS Code Angular 22 setup complete!"
