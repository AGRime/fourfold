# targets/

What's under review: the code, its specs, and its security-critical dependencies, one directory per ecosystem.

```
targets/<ecosystem>/
  <repo>/                  # code and spec repos
  specs/                   # single spec documents (papers, RFCs, standards), with .txt beside each PDF
  deps/<name>-<version>/   # security-critical dependencies, at the versions the code pins
```

`/audit-ecosystem-activate <name>` fills `targets/<name>/` by running `ecosystems/<name>/clone.sh`; you can also run that script yourself. Specs live here rather than in `context/` because the design audit reviews them.

To audit something without an ecosystem, clone it into a directory of its own, then run `/audit-context <name>` or go straight to `/audit-init`:

```
git clone https://github.com/<org>/<repo> targets/<name>/<repo>
```

Agents auditing one ecosystem stay inside its directory. Symlinks to checkouts elsewhere work, except inside the devcontainer, where a path on your host won't resolve. Everything here except this file is ignored by git.
