#!/usr/bin/env bash
# Layer 2: Deterministic local verifier gate.
# Run before opening a PR (or wire into your agent's Fix-Until-Clean loop).
set -euo pipefail

MAX_DIFF_LINES="${MAX_DIFF_LINES:-8000}"

echo "==> Checking diff size (limit: ${MAX_DIFF_LINES} lines)..."
DIFF_LINES=$(git diff HEAD --numstat 2>/dev/null | awk '{sum += $1 + $2} END {print sum + 0}')
echo "    Changed lines: ${DIFF_LINES}"
if [ "${DIFF_LINES}" -gt "${MAX_DIFF_LINES}" ]; then
  echo "FAIL: Diff exceeds ${MAX_DIFF_LINES} lines. Split into smaller PRs."
  exit 1
fi

run_if_present() {
  local label="$1"
  shift
  echo "==> Running ${label}..."
  "$@"
}

if [ -f "package.json" ]; then
  if node -e 'const p=require("./package.json"); process.exit(p.scripts && p.scripts.typecheck ? 0 : 1)'; then
    run_if_present "typecheck" npm run typecheck
  fi
  if node -e 'const p=require("./package.json"); process.exit(p.scripts && p.scripts.lint ? 0 : 1)'; then
    run_if_present "lint" npm run lint
  fi
  if node -e 'const p=require("./package.json"); process.exit(p.scripts && p.scripts.test ? 0 : 1)'; then
    run_if_present "tests" npm test
  fi
elif [ -f "pyproject.toml" ] || [ -f "pytest.ini" ]; then
  command -v ruff >/dev/null 2>&1 && run_if_present "ruff" ruff check .
  command -v pytest >/dev/null 2>&1 && run_if_present "pytest" pytest
elif [ -f "go.mod" ]; then
  run_if_present "go vet" go vet ./...
  run_if_present "go test" go test ./...
elif ls *.sln *.csproj >/dev/null 2>&1; then
  run_if_present "dotnet build" dotnet build --no-restore
  run_if_present "dotnet test" dotnet test --no-build
else
  echo "INFO: No recognized project manifest found — customize scripts/verify_diff.sh for your stack."
fi

echo "PASS: All local verifier checks succeeded."
