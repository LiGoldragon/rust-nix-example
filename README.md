# rust-nix-example

A Cargo workspace built one Nix derivation per crate on
[build-base](https://github.com/LiGoldragon/build-base): crate2nix's committed
`Cargo.nix`, nixpkgs `buildRustCrate`, no import-from-derivation.

- `example-word` — a leaf; serde derive, thiserror, an optional `json` feature.
- `example-number` — a leaf independent of the others.
- `example-sentence` — a library and command over both, and over
  `example-signal`.
- `example-fixtures` — a workspace library used only as a dev-dependency.
  Its own manifest marks it `test-only = true` under
  `[package.metadata.build-base]`.
- `signal/` — `example-signal`, reached by the workspace as a git dependency
  the way `signal-flow` is reached by `flow`. It names `example-word` by this
  repository's git URL; the workspace's `[patch]` resolves that edge to its own
  path crate, as flow does for `flow-ethos`.

`nix build` joins the members not marked test-only; the fixture still has
an individual package. `nix build .#checks.x86_64-linux.default` runs every
member's tests, whose builds lint all targets under the workspace's
`[lints]` and `-D warnings`. The doc check takes its list from
`libraryMembers`, so it includes the fixture without naming it. A separate
check documents example-word under `json`. The gate also proves `Cargo.nix`
is what the base's crate2nix generates from this source. After editing
`Cargo.toml` or `Cargo.lock`, regenerate `Cargo.nix`:
`nix run github:LiGoldragon/build-base#crate2nix -- generate`.
