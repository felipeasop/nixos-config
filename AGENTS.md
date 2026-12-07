# AGENTS.md

## Session

1. Read `README.md`, then `HANDOFF.md`.
2. Check `git status` and the relevant diffs; preserve unrelated user changes.
3. After significant decisions or unfinished work, rewrite `HANDOFF.md` whole (under ~60 lines): UTC timestamp, current state, up to three next actions, blockers, and confirmation that no secrets were added. Durable rules go here instead.

## Boundaries

### Always

- Base decisions on authoritative sources (upstream docs, module source, `--help`) and mark unverified claims as such. A rule here that depends on upstream behavior cites its source (URL or path plus a short quote) and the date it was verified.
- Keep the system declarative and reproducible from tracked files; track or stage every new file, since flakes ignore untracked ones.

### Ask first

- For each item below, present the plan and wait for explicit approval; it covers only what was presented.
- Editing files (`HANDOFF.md` included), state-changing commands, heavy builds, and commits (show every message with its paths).
- Anything that can discard work (`reset`, `checkout --`, `stash`, `rebase`, merge, deleting files or branches): first list what exists only locally and create a local backup branch (never pushed); delete it once the operation is confirmed.
- Anything you are unsure about.

### Never

- Put plaintext secrets in tracked files or command output.
- Hand-edit generated files: `flake.nix`, `flake.lock`, `_hardware.nix`.
- Remove or disable a package, aspect or feature the user chose in order to work around a problem (build cost, cache miss, breakage); propose fixes that keep it.
- Run checks, dry-runs, builds or activation (`switch`, `boot`) the user did not ask for; report what was not validated instead.

## Commands

- Format: `nix fmt -- <changed .nix files>`.
- After changing inputs: `nix run .#write-flake`, then review the diff.
- Update the lock: `nix flake update [<input>]`, review the diff, keep it separate from activation.
- Evaluation check: `nix flake check --no-build` (evaluates every host). Keep it free of IFD: the Stylix scheme is a file in `assets/themes/`, not a package path.
- Dry-run: `nix build <target> --dry-run --no-link --no-write-lock-file`.
- After tooling changes, before committing: `nix-direnv-reload` (`.envrc` uses `nix_direnv_manual_reload`, so the old hooks run otherwise).

## Validation and builds

- Validate the smallest meaningful target, then integration in proportion to the change. A dry-run is a preflight, not proof of runtime correctness.
  - Packages: dry-run the package output.
  - Home Manager-only: dry-run `homeConfigurations.<user@host>.activationPackage`.
  - NixOS, routing, shared inputs, overlays, package sets and other module changes: dry-run `config.system.build.toplevel` of every host whose graph can change.
- Do not add package outputs just to make aspects buildable.
- A requested build, switch or Home Manager activation starts with a dry-run; inspect what would build. Light builds (config, metadata, wrappers, packages that compile in a few minutes) are fine; list them in the plan.
- For a heavy build (large toolchains, browsers, kernels, long dependency chains), report the package, its consumer and the caches consulted, and offer in order: a trusted substitute; an official binary; a cached revision (for a flake input, an always-cached upstream branch such as `noctalia`'s `cachix`, else release tags newest-first with `--option max-jobs 0`); a remote builder; accepting the build.
- Claim a revision is cached only after checking its exact derivation.
- Activation is atomic; never omit a missing dependency to force a switch.

## Design and code smells

- Make the smallest coherent change. Recommend the best target architecture impartially; weigh migration effort only when planning the implementation.
- Reuse existing aspects, options, packages, helpers and Den batteries before adding new ones.
- Dead code: when removing or replacing something, also remove what it leaves unused; no half-migrated scaffolding, commented-out leftovers or empty files. Commented options kept as reference (alternative values, settings to turn on later) are allowed.
- Redundant defaults: never set an option to its upstream default, except as a commented reference.
- Speculative generality: add an option, schema or registry only for at least two consumers or a current need.
- Duplicate code: config repeated across hosts or users becomes an aspect.
- Switch statements: a schema that picks among aspects looks it up in an attrset (`aspects.${host.x}`), never through an `if` chain.
- Shotgun surgery: an aspect carries everything it needs, so deleting it leaves no remnants.
- Feature envy: application policy lives in the consuming aspect, not in `essential` or `defaults.nix`.
- Hardcoded data: shared aspects read names from `{ host }` or `{ user }`; literal user and host names stay in `modules/hosts/` and `modules/users/`.
- Large module: an aspect mixing concerns becomes a directory with `default.nix` as entry.
- Comments: default to none; one or two short lines only for a non-obvious why. Rationale goes in commit messages.

## Nix style

- `nix fmt` (nixfmt default mode) owns layout but keeps given line breaks, so write the shapes below; the `nix-style` hook (ast-grep) reports violations.
- Group bindings that share a prefix: `x = { y = ...; z = ...; };`, never `x.y = ...; x.z = ...;` in the same attrset.
- In an aspect, each class is its own binding opening a block (`nixos = {`, also `homeManager` and under `provides.*`), never `nixos.programs.x = ...` or `den.aspects.x.nixos = ...`.
- A function class keeps its head on one line (`nixos = { pkgs, ... }: {`) unless nixfmt splits it (body starting with `let`, multi-line formals).
- A block identical in both classes is bound once in a `let` and assigned to each (`nixos = fish; homeManager = fish;`).
- Install through `programs.<name>`/`services.<name>` of the matching class when one exists; otherwise `environment.systemPackages` or `home.packages`.

## Architecture

- Dendritic pattern via Den on flake-parts: `import-tree` auto-imports every `.nix` file under `modules/`; directories organize but do not wire imports. Preserve `flake-parts.lib.mkFlake` + `import-tree`; no raw `evalModules`.
- Keep user aspects valid for both NixOS hosts (`users.<name> = { }`, home built by `nh os switch`) and standalone `den.homes` (`nh home switch`).
- Use documented Den APIs: no invented `_module.args`, no overwriting `config.den.aspects`, no `specialArgs`/`extraSpecialArgs`; read `inputs` and `self` from the top-level module. Name batteries `den.batteries.<name>`, not `den.provides` or `den._`.
- Baselines live only in `modules/defaults.nix`: `den.default.includes` for what applies alike to hosts, users and homes; `den.schema.{host,user,home}` for the rest. Host-only aspects and `{ host }` functions never go in `den.default`, which also walks every user and home.
- `modules/system/essential/` is one aspect split across files: extend `den.aspects.essential`.
- Core inputs go in `modules/flake/inputs.nix`, others in the consuming module via `flake-file.inputs`; keep the dendritic `flake-file.outputs` preset.

## Routing between hosts and users

- The entity that includes an aspect owns it. The plain `nixos` of a user-owned aspect reaches every host the user lives on through `den.batteries.user-aspects` (in `den.schema.host.includes`); use `provides.to-hosts` or `provides.<host>` only to target a named host or read `{ host }`.
- `modules/defaults.nix` sets `den.migrations.user-host-content.acknowledged`, so Den's transition defaults (`user-aspects`, `mutual-provider`) are off and `provides.to-hosts` needs `den.batteries.mutual-provider` in `den.schema.host.includes`. Remove the flag when a Den update errors on it. Source: Den's `docs/src/content/docs/explanation/crossing-scopes.mdx` ("It turns both transition defaults off"; "setting the flag after that release is an error that asks you to remove it"); verified 2026-11-26.
- The plain `homeManager` of a host-owned aspect reaches users only through `provides.to-users` (or a named user provider) or `host-aspects`; other classes, such as `user`, always need `provides.to-users`.
- `den.batteries.host-aspects` (in `den.schema.user.includes`) covers the host's own `includes`, not `den.schema.host.includes`. Source: Den's `modules/aspects/batteries/host-aspects.nix` ("Projects all `user.classes` like `homeManager` from the host's aspect tree onto users who opt in"); verified 2026-11-15.
- Host-integrated users inherit the host's `provides.to-users`; do not add a `provides.<host>` for them. A standalone home `<user>@<host>` does not, and resolves the user aspect plus its `provides.<host>`.

## Directories and names

- `modules/`: `flake/` core inputs and outputs; `defaults.nix` baselines (entity options live with the aspect that reads them); `tooling/` formatter, checks, dev shell, hooks; `applications/` software a person selects (`peripherals/` for software tied to a device); `features/` capabilities independent of an app (`graphical`, `stylix`); `system/` base of every NixOS machine, even headless; `desktop/` environments, compositors, shells and session stacks; `hosts/` boot, hardware and desktop choices; `users/` per-user apps and preferences.
- `template/` (never imported): starting points for a host, a user, a standalone home or a default-app battery; placeholders only.
- Name each file after its aspect; a split aspect's directory may be dropped from the name (`system/kernel/cachy.nix` defines `cachy-kernel`). A host option that picks among a directory's aspects lives there as `<option>-schema.nix`. A default app is chosen by a battery in its category's directory, `default-<category>.nix` (`den.batteries.default-<category>`), that includes the app and makes it the default; the entity that includes the battery owns the choice (browser in hosts, the rest in the user).
- Directories are plural for interchangeable items (`browsers/`) and singular for a domain (`development/`).
- A main directory may have a short `README.md`; keep it in sync. In docs, write `name/` and `name.nix` in backticks, relative to the README's directory inside one, to the repository root elsewhere.

## Packages and caches

- Stylix runs with `autoEnable = false`: `stylix.nix` enables only the base targets (gtk, qt, x11, fonts, icons), and the aspect that owns an app enables its target or reads `config.stylix.*`. The theme lives in `modules/users/flp/theme.nix`.
- Scope insecure-package exceptions to the smallest package set and consumer, with the reason beside it. Do not pin old releases to hide insecurity markers or override major versions without validating.
- A project locked more than once follows the root input when compatible: a transitive input this config does not use must leave every host's `drvPath` unchanged, and `nixpkgs` never follows when the input's cache was built against its own pin. Otherwise register it in `flake-duplicates.allowed` with the reason.
- An aspect's binary cache goes in its file, as `den.aspects.essential.nixos.nix.settings.{substituters,trusted-public-keys}`; `nix-settings.nix` lists only general caches. Never use flake `nixConfig` or `accept-flake-config`; `bootstrap.sh` passes the host's caches to the first build.
- Exception: the chaotic cache stays in `cachy-kernel` (its module's `chaotic.nyx.cache.enable`), since only that kernel uses it; the first switch of a host to it goes through `bootstrap.sh`, because `nh` builds as a user that is not trusted and would compile the kernel.
- Never declare `https://cache.nixos.org/` or its key; NixOS adds them. Source: nixpkgs `nixos/modules/config/nix.nix` (`substituters = mkAfter [ "https://cache.nixos.org/" ];`); verified 2026-11-19.

## Commits

- Review status and diffs; stage explicit paths.
- One goal per commit, in as few commits as that allows; a commit carries the check, `AGENTS.md`, README and `HANDOFF.md` lines of its goal. Split a file's hunks across commits only when they serve different goals.
- Messages in Portuguese, `escopo: resumo no imperativo` (checked by `commit-msg-style`): lowercase aspect, module or area (`nh`, `hosts/aspire`, `agents`), several joined with `, `; subject ≤ 72 characters, no final period; a body explaining why and the impact.

## References

- Dendritic: https://github.com/mightyiam/dendritic
- Den: https://den.denful.dev/explanation/core-principles/, https://den.denful.dev/reference/batteries/, https://den.denful.dev/guides/mutual/
