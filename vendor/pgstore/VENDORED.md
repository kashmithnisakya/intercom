# pgstore, vendored

This directory is a copy of the `pgstore` plugin (and the `pgclient` package it uses) from
[MusabMahmoodh/neojac-postgres](https://github.com/MusabMahmoodh/neojac-postgres), release
`v0.2.2`, commit `8027b829d87ede3124db99947f11e9cb47a04e97`. It is MIT licensed by its author;
`LICENSE` and `THIRD_PARTY_NOTICES.md` are the upstream files, unchanged.

## Why it is copied and not installed from git

neojac 0.6.12 refuses the release as published. `neojac check` reports, in the plugin's own
`archwire.jac` files:

- E2376: a layer has no docstring
- E2379: a layer is the only box of its level

Both come from rules newer than the release. Until upstream publishes a release that passes,
the plugin is kept here with the two files adjusted.

## What differs from upstream

| File | Change |
|---|---|
| `archwire.jac` | `graph layers { store; }` in place of a single `layer store { store; }` |
| `pgclient/archwire.jac` | The five modules are listed at the top level in place of a single `layer client { ... }` |
| `jac.toml` | `exclude` lists only `pgclient/*`, the one directory that is here |
| `pgclient/*.test.jac` | Not copied: the project's `neojac test` would otherwise try to build them |
| `tests/`, `docs/`, the other plugins (`pgauth`, `pglimits`, `pgschedule`, `pgfiles`, `place`) | Not copied: Intercom uses only the store |

No code in `store.jac`, `impl/`, or `pgclient/*.jac` and `pgclient/impl/` was changed.

## Going back to upstream

When a release passes `neojac check`, replace the `[packages]` entry in the project's
`jac.toml` with the git source, delete this directory, and run `neojac install`.
