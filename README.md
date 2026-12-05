# 3-Layer AI Coding Template (`CLAUDE.md` + `REVIEW.md` + Skills)

Companion template repository for the YouTube breakdown:
**[From 4% to 97%: The 3-Layer AI Coding Architecture (DeepMind, Claude Code, AWS Kiro)](https://youtu.be/Ft2qBqK1mBA)**

Stop cramming architecture, style guides, and bug-hunting rules into one giant prompt. Split them into three lightweight layers:

| Layer | File / Folder | Responsibility |
|---|---|---|
| **1. Project Context & Skills** | `CLAUDE.md`, `.agents/skills/` | How the repo builds, runs, and handles repeatable workflows |
| **2. Deterministic Verifier** | `scripts/verify_diff.sh` | Hard pass/fail gates (tests, linter, typecheck, diff guard) |
| **3. Local Review Rules** | `REVIEW.md` | Concrete defect checklist for a critic agent (`/code-review`, Kiro Reviewer, or PR bot) |

## 15-Minute Setup

1. **Copy `CLAUDE.md` and `REVIEW.md`** into your repository root.
2. **Edit `CLAUDE.md`** with your real stack, build/test commands, and folder layout (keep it short; do not put bug checklists here).
3. **Tailor `REVIEW.md`** to the real failure modes in your web or backend codebase (remove checks that do not apply, add ones from your last 5 production incidents).
4. **Add one Agent Skill** under `.agents/skills/` for a workflow you repeat every week (e.g. database migrations, log triage, release notes). Start from `.agents/skills/db-migration-check/SKILL.md`.
5. **Wire `scripts/verify_diff.sh`** into your pre-commit / pre-PR loop so the coding agent fixes failures before you ever open the diff:
   ```bash
   chmod +x scripts/verify_diff.sh
   ./scripts/verify_diff.sh
   ```

## Works With

- **Claude Code** (`CLAUDE.md` + `REVIEW.md` + `/code-review`)
- **AWS Kiro** (Reviewer / `Fix Until Clean`)
- **Google Antigravity / Codex / Cursor / OpenCode** (symlink `AGENTS.md -> CLAUDE.md` if your tool reads `AGENTS.md`)

```bash
ln -s CLAUDE.md AGENTS.md
```

## License

MIT — copy, modify, and use in any private or commercial repository.
