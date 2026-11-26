# targets/

Put the code you want to audit here, one repo per directory:

```
git clone https://github.com/<org>/<repo> targets/<repo>
```

Or let `/audit-context` do it: give it a URL and it clones the target, then fetches the spec repos and security-critical dependencies an audit needs (dependencies go under `targets/deps/<name>-<version>/`). For the whole Zcash ecosystem, run `examples/zcash/clone-repos.sh` from the repo root.

One clone of fourfold usually holds one ecosystem and runs many audits against it, but it can hold several unrelated systems; `context/TARGET.md` describes whatever is here. Symlinks to checkouts elsewhere work, except inside the devcontainer, where a path on your host won't resolve.

Everything here except this file is ignored by git.
