# audits/

Each audit lives in `audits/<slug>/`, created by `/audit-init <slug>` (or `/audit`). See `docs/AUDIT-PROCESS.md` for what goes inside.

Everything here except this file is ignored by git, so audit results are never pushed by accident. If you keep your audits in a private fork and want them versioned, remove the `/audits/*` lines from `.gitignore`.
