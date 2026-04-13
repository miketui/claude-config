#!/bin/bash
# Smart lint runner — detects project type and runs the right linter
# Triggered by Claude Code PostToolUse hook on Write/Edit

# Get the file that was just written/edited from the environment
FILE="${CLAUDE_TOOL_INPUT_FILE_PATH:-}"

# Walk up to find project root
find_root() {
  local dir="${FILE:+$(dirname "$FILE")}"
  dir="${dir:-$(pwd)}"
  while [[ "$dir" != "/" ]]; do
    [[ -f "$dir/package.json" || -f "$dir/pyproject.toml" || -f "$dir/Cargo.toml" || -f "$dir/.eslintrc"* || -f "$dir/go.mod" ]] && echo "$dir" && return
    dir="$(dirname "$dir")"
  done
  echo "$(pwd)"
}

ROOT="$(find_root)"

run_lint() {
  local root="$1"

  # Node / JS / TS projects
  if [[ -f "$root/package.json" ]]; then
    if command -v npx &>/dev/null; then
      # Try eslint first
      if [[ -f "$root/.eslintrc.js" || -f "$root/.eslintrc.cjs" || -f "$root/.eslintrc.json" || -f "$root/.eslintrc.yaml" || -f "$root/.eslintrc.yml" || -f "$root/eslint.config.js" || -f "$root/eslint.config.mjs" ]]; then
        echo "[lint] Running ESLint in $root"
        cd "$root" && npx eslint --fix "${FILE:-.}" 2>&1 | tail -20
        return
      fi
      # Try prettier
      if [[ -f "$root/.prettierrc" || -f "$root/prettier.config.js" || -f "$root/.prettierrc.json" ]]; then
        echo "[lint] Running Prettier in $root"
        cd "$root" && npx prettier --write "${FILE:-.}" 2>&1 | tail -10
        return
      fi
      # Fallback: check package.json for lint script
      if grep -q '"lint"' "$root/package.json" 2>/dev/null; then
        echo "[lint] Running npm run lint in $root"
        cd "$root" && npm run lint 2>&1 | tail -20
        return
      fi
    fi
  fi

  # Python projects
  if [[ -f "$root/pyproject.toml" || -f "$root/setup.py" || -f "$root/.flake8" ]]; then
    if command -v ruff &>/dev/null; then
      echo "[lint] Running ruff in $root"
      ruff check --fix "${FILE:-$root}" 2>&1 | tail -20
      return
    elif command -v flake8 &>/dev/null; then
      echo "[lint] Running flake8 in $root"
      flake8 "${FILE:-$root}" 2>&1 | tail -20
      return
    fi
  fi

  # Go projects
  if [[ -f "$root/go.mod" ]] && command -v gofmt &>/dev/null; then
    echo "[lint] Running gofmt in $root"
    gofmt -w "${FILE:-$root}" 2>&1 | tail -10
    return
  fi

  # Rust projects
  if [[ -f "$root/Cargo.toml" ]] && command -v cargo &>/dev/null; then
    echo "[lint] Running cargo clippy in $root"
    cd "$root" && cargo clippy 2>&1 | tail -20
    return
  fi

  echo "[lint] No linter detected for $root — skipping"
}

run_lint "$ROOT"
exit 0
