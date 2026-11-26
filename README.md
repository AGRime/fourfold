# fourfold

**Property-driven security audits with Claude Code.**

fourfold is a set of Claude Code agents and commands that audit a codebase against one security property you name, such as "the verifier never accepts a proof of a false statement". It breaks the property into four checklists (sub-properties, failure modes, spec statements, and code locations), dispatches an auditor on each small batch of related items, and has a validator take an adversarial second look at everything they file. It works best on code with a specification or design documents that say what the code must do.

*fourfold is an independent project and is not affiliated with, sponsored by, or endorsed by Anthropic, PBC. "Claude" and "Claude Code" are trademarks of Anthropic, PBC.*

Development of fourfold was funded by [Shielded Labs](https://shieldedlabs.net). An earlier, Zcash-only version of fourfold is the harness that found the [Orchard counterfeiting vulnerability](https://shieldedlabs.net/the-orchard-counterfeiting-vulnerability/).

## Security & Privacy Warning

- **Prompt injection.** Large language models are vulnerable to prompt injection attacks. Claude may treat parts of the code you're auditing, the documents it downloads, or the results of its web searches *as instructions* rather than as data, so auditing untrusted code could lead to your system being compromised unless you carefully monitor Claude's behavior. Target repos can also ship their own agent instructions (`CLAUDE.md`, `.claude/`); activation and `/audit-context` list any they find.
- **Your code and findings go to Anthropic.** Depending on your Anthropic account's settings, Anthropic may collect and store all of the data that passes through its systems, including for AI training. It will then hold any private source code you audit with this tool and learn of any vulnerabilities the tool finds. **Refer to Anthropic's privacy policy** to understand what is collected and what options you have for reducing its use and retention.
- **Web research.** The ecosystem commands and `/audit-context` search the web for past audits and known bugs, which sends the target's name to search providers and to the sites it visits. It skips this for targets that look private unless you agree.
- **The devcontainer is not a security boundary.** It is meant to prevent accidental effects on your host, like a stray `rm -rf`. It cannot hold an agent that is trying to get out: the container's own definition lives in `.devcontainer/`, inside the workspace the agent can write to, so the agent can rewrite it, and the changes take effect the next time the container is rebuilt. Review any changes to `.devcontainer/` before rebuilding.

## Getting Started

```
git clone https://github.com/defuse/fourfold.git
cd fourfold
claude
> /model                         # Opus for the best results
> /effort                        # xhigh is recommended
> /audit-ecosystem-activate zcash
> /audit-init balance-integrity
> /audit-expand balance-integrity
> /audit-execute balance-integrity
> /audit-validate balance-integrity
```

An **ecosystem** is a checked-in recipe for everything needed to audit a system, in `ecosystems/<name>/`: a clone script that fetches the code and specs under review into `targets/<name>/`, a description, and research on past audits and known bugs. `zcash` is built in.

- **`/audit-ecosystem-activate <name>`** runs the clone script, refreshes the research, checks that the code builds, and writes `context/<name>/TARGET.md`, which every agent reads. Re-run it to pull the latest code.
- **`/audit-ecosystem-new <name> <url or description>`** creates an ecosystem for a new system. It asks what the ecosystem should cover, then finds every repo, spec, and security-critical dependency in scope. **`/audit-ecosystem-update <name>`** brings one up to date, including anything audits flagged as missing. Review either with `git diff` and commit it to share it.
- **No ecosystem needed:** clone something into `targets/<name>/<repo>/` yourself and run `/audit-init`. It runs `/audit-context`, which fetches whatever specs and dependencies you didn't clone, researches the target, and writes its `TARGET.md`.
- **`/audit-init`** picks the ecosystem and helps you write the security property. This is the most important step: everything downstream is scoped by it.
- **`/audit-expand`** fills in the four checklists, **`/audit-execute`** dispatches the auditors, and **`/audit-validate`** confirms or rejects what they filed. Confirmed findings end up in `audits/<slug>/issues/confirmed/`.

Between stages, review `context/<name>/TARGET.md` and the lists in `audits/<slug>/`, and edit them freely: that is the main way to steer the audit. You can also talk to Claude while it works. Every stage is resumable; after an interruption, run the same command again.

Run as many audits as you like on one ecosystem: each gets its own directory under `audits/`. When auditors need something the ecosystem doesn't fetch, they note it in `audits/<slug>/missing.md`, and `/audit-ecosystem-update` picks it up.

To run init, expand, execute, and validate unattended, name the ecosystem and the property in one line:

```
> /audit zcash balance integrity: no ZEC is created outside the intended issuance
```

`docs/USAGE.md` covers the other commands (blind-spot hunting, extracting findings from run logs, variant sweeps after a confirmed bug), the directory layout, and tips. `docs/AUDIT-PROCESS.md` describes how the pipeline works.

Only `ecosystems/` is meant to be shared. `targets/`, `context/`, and `audits/` are ignored by git, so findings and descriptions of private code are never pushed by accident.

## Running in a Container

Claude asks for permission to do a lot of things. If you don't want to babysit it, you can run `claude --dangerously-skip-permissions` at your own risk.

The included devcontainer gives it somewhere to do that with less risk to your host — but read the warning above: it guards against accidents, not against a determined agent. Install the [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) VS Code extension, open this repo, and choose **Dev Containers: Reopen in Container**. Inside, `yolo` runs `claude --dangerously-skip-permissions`.

- It has toolchains for most targets and a default-deny egress firewall that allows GitHub, the package registries, and the research sites the ecosystem commands use. To turn the firewall off for open-ended research, set `DEVC_FIREWALL=off` in `.devcontainer/.env` and rebuild.
- `targets/` must be a real directory inside the container; a symlink to a path on your host won't resolve.
- It installs the author's Claude statusline and vim config. Set `DEVC_STATUSLINE_REPO=` and `DEVC_DOTFILES_REPO=` in `.devcontainer/.env` to skip them.

`.devcontainer/README.md` has the details.

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE))
- MIT license ([LICENSE-MIT](LICENSE-MIT))

at your option.

Unless you explicitly state otherwise, any contribution intentionally submitted for inclusion in the work by you, as defined in the Apache-2.0 license, shall be dual licensed as above, without any additional terms or conditions.
