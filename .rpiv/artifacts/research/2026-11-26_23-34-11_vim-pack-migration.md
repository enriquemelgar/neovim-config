---
date: 2026-11-26T23:34:11+0100
author: enriquemelgar
commit: cc8c633
branch: no-branch
repository: nvim
topic: "vim.pack migration"
tags: [research, codebase, vim-pack, plugin-management]
status: ready
last_updated: 2026-11-26T23:34:11+0100
last_updated_by: enriquemelgar
---

# Research: vim.pack migration

## Research Question
How should this Neovim configuration migrate from lazy.nvim to a central vim.pack manifest with explicit install/update commands while preserving current plugin behavior, pinned initial revisions, dependency/build requirements, and Hunk's command-triggered loading?

## Summary
The current startup boundary is `init.lua:3`, where `config.lazy` bootstraps lazy.nvim, prepends its runtime path, imports `lua/plugins/`, and executes plugin configuration callbacks. A native migration can replace that boundary with a central manifest and explicit command layer, but vim.pack does not provide lazy.nvim's command-trigger DSL; Hunk therefore needs a local command shim that loads the package and then dispatches the command.

The current configuration contains 19 non-manager plugin revisions in `lazy-lock.json`, including transitive dependencies. Direct runtime imports prove that none-ls, none-ls-extras, Mason, Telescope, Neo-tree, Oil, Lualine, and their relevant dependencies must be assessed independently of lazy metadata. Mason currently only initializes itself and is not wired to install the external `stylua`, `prettierd`, or `eslint_d` tools; the developer chose to remove it.

The vim.pack API is a Neovim 0.12-era experimental/native API, not available in stable 0.11. `vim.pack.add()` supports repository declarations, immutable `version` pins, and `load = false`; `vim.pack.update()` performs updates. The official guidance indicates that build hooks use repository-side `build.lua`, so Telescope's existing `build = "make"` cannot be mechanically copied into a vim.pack spec and requires validation or a compatible build wrapper.

## Detailed Findings

### Startup and replacement boundary
- `init.lua:1-5` enables terminal colors, loads `config.lazy`, then loads `config.keymaps` and `config.options`; LSP configuration follows afterward.
- `lua/config/lazy.lua:2-15` computes `stdpath("data") .. "/lazy/lazy.nvim"`, clones lazy.nvim when absent, reports clone failure, and prepends the checkout to `runtimepath`.
- `lua/config/lazy.lua:18-22` sets `mapleader` and `maplocalleader`; `lua/config/keymaps.lua:1` also sets the leader to space. The replacement must set leaders before plugin configuration callbacks execute.
- `lua/config/lazy.lua:24-35` calls `require("lazy").setup`, imports `plugins`, sets an install fallback colorscheme, and enables update checking. The native boundary must replace this call without startup-time network reconciliation.
- Removing lazy.nvim also removes its clone-failure path and its interpretation of plugin metadata. Installation/update failures must instead be reported by the new explicit command layer.

### Central manifest and eager plugin configuration
- `lua/plugins/telescope.lua:1-20` declares Telescope, Plenary, and telescope-fzf-native; setup and five builtin mappings are in `lua/plugins/telescope.lua:9-19`.
- `lua/plugins/lualine.lua:1-52` declares Lualine and Web Devicons and executes the full Lualine setup callback, including the Nord theme at `lua/plugins/lualine.lua:7-10`.
- `lua/plugins/oil.lua:1-14` declares Oil, Mini Icons, `opts = {}`, and explicitly marks Oil eager with `lazy = false` at `lua/plugins/oil.lua:9-10`; setup runs at `lua/plugins/oil.lua:11-13`.
- `lua/plugins/themes.lua:1-7` marks Nord eager, assigns priority 1000, and applies `vim.cmd.colorscheme("nord")` at `lua/plugins/themes.lua:3-7`.
- `lua/plugins/colorizer.lua:1-8` has no dependency or trigger metadata; its setup callback runs at `lua/plugins/colorizer.lua:3-7`.
- A central manifest must separate install metadata from executable configuration callbacks and run the current eager callbacks after their packages are on `runtimepath`.

### Neo-tree and related plugins
- `lua/plugins/neotree.lua:3-9` pins Neo-tree to branch `v3.x` through the declaration and lists Plenary, Nui, and Web Devicons.
- Neo-tree initializes at `lua/plugins/neotree.lua:10-18`; its custom icon provider directly attempts `require("nvim-web-devicons")` at `lua/plugins/neotree.lua:53-67` and has fallback icon behavior.
- Neo-tree adds `<leader>e` at `lua/plugins/neotree.lua:10-11`; this is not defined by `lua/config/keymaps.lua:1-25`, whose global mappings remain independent.
- The LSP file-operations spec at `lua/plugins/neotree.lua:365-372` requires Plenary and Neo-tree, explicitly using the latter to ensure ordering. Window picker is configured at `lua/plugins/neotree.lua:375-387` and constrained to version `2.*`.
- The initial lockfile revisions are `neo-tree.nvim`, `nui.nvim`, `plenary.nvim`, `nvim-web-devicons`, `nvim-lsp-file-operations`, and `nvim-window-picker` at `lazy-lock.json:7`, `lazy-lock.json:11`, `lazy-lock.json:18`, `lazy-lock.json:14`, `lazy-lock.json:13`, and `lazy-lock.json:15` respectively.

### Dependency audit
- `lua/plugins/nonels.lua:1-5` declares none-ls and none-ls-extras. `lua/plugins/nonels.lua:7` imports `null-ls`, supplied by none-ls, and `lua/plugins/nonels.lua:18` imports `none-ls.diagnostics.eslint_d`, supplied by none-ls-extras; both are direct runtime requirements.
- The none-ls sources reference external executables: Stylua at `lua/plugins/nonels.lua:10-12`, eslint_d at `lua/plugins/nonels.lua:18`, and prettierd at `lua/plugins/nonels.lua:19-24`. The repository does not prove that these tools are installed.
- `lua/plugins/mason.lua:1-8` only imports Mason and calls `require("mason").setup()` at `lua/plugins/mason.lua:5`. There is no `ensure_installed`, Mason-LSP integration, or connection to none-ls. The developer chose to remove Mason rather than retain an unconnected standalone plugin.
- `lua/plugins/lualine.lua:2`, `lua/plugins/neotree.lua:5-9`, `lua/plugins/oil.lua:6-8`, and `lua/plugins/telescope.lua:4-8` identify direct dependency declarations. Dependency cleanup must distinguish these runtime relationships from optional/recommended comments.

### Revisions and reproducibility
- `lazy-lock.json:1-21` contains one manager entry (`lazy.nvim`) plus the plugin and transitive dependency revisions. The central manifest must exclude `lazy.nvim` (`lazy-lock.json:3`) and carry the remaining repository identities from their plugin declarations.
- Lockfile names are short names rather than always full repository identities: for example Neo-tree maps to `nvim-neo-tree/neo-tree.nvim` (`lua/plugins/neotree.lua:3`), Nui to `MunifTanjim/nui.nvim` (`lua/plugins/neotree.lua:7`), and Hunk to `julienvincent/hunk.nvim` (`lua/plugins/jujutsu.lua:2`).
- Initial reproducibility requires immutable commit values, not only branch names. Neo-tree's `v3.x` branch constraint appears both in `lua/plugins/neotree.lua:4` and `lazy-lock.json:7`, but the commit is the exact initial checkout.
- The complete non-manager lock set includes Hunk, Lualine, Mason (to be removed by decision), Mini Icons, Neo-tree, none-ls packages, Nord, Nui, Colorizer, LSP file operations, Web Devicons, Window Picker, Oil, Pi, Plenary, Telescope FZF native, and Telescope. The final manifest must reflect the dependency audit before removing Mason.

### Telescope build workflow
- Telescope's native extension is declared at `lua/plugins/telescope.lua:7` with `build = "make"`; its initial revision is `lazy-lock.json:19`. Telescope itself is pinned at `lazy-lock.json:20`.
- The local configuration does not call `telescope.load_extension("fzf")`; Telescope core setup and builtin mappings are independent at `lua/plugins/telescope.lua:9-19`.
- The repository has no native build or command implementation. Official vim.pack documentation indicates build hooks use a repository-side `build.lua` convention, so the design must verify how the installed Neovim revision handles telescope-fzf-native's existing build mechanism rather than copying lazy.nvim's `build` field.
- Build failure must cause `PackInstall`/reconciliation to report failure rather than silently treating the plugin as ready.

### Hunk deferred loading
- `lua/plugins/jujutsu.lua:1-4` declares Hunk with command triggers `HunkDiffView` and `HunkDiffEditor`; the setup callback occupies `lua/plugins/jujutsu.lua:4-89`.
- There is no repository-local command registration for either command. `lua/config/lazy.lua:24-29` is the only seam that interprets `cmd` and makes the commands available before Hunk is loaded.
- Removing lazy.nvim without a replacement would remove command availability and deferred loading. The developer chose to preserve deferred behavior, so the design must create command stubs that load Hunk with `vim.pack.add(..., load = true)`, run the existing setup, and then dispatch the requested command.
- Hunk's initial revision is `lazy-lock.json:2`; ordinary startup must not add Hunk to the active runtime path or run its setup callback.

### Native vim.pack surface
- Official user documentation: `https://neovim.io/doc/user/pack.html`.
- Current implementation/help sources: `https://github.com/neovim/neovim/blob/master/runtime/lua/vim/pack.lua` and `https://github.com/neovim/neovim/blob/master/runtime/doc/pack.txt`.
- `vim.pack.add()` accepts repository specifications with `src`, `version`, and `load`; adding a missing package installs it and loaded packages are added to `runtimepath`.
- `load = false` supports declaring/installing a package without immediately activating it. Re-adding the same specification with loading enabled can be used for deferred loading, subject to the exact target Neovim revision.
- `vim.pack.update()` is the native update operation. Exact inspection/cleanup signatures must be checked with `:help vim.pack`, `:help pack-add`, and `:help pack-update` on the installed version.
- `version` can be an immutable commit SHA, which is the appropriate initial representation of `lazy-lock.json` revisions.
- The API is experimental/0.12-era and unavailable in stable Neovim 0.11; the repository's “current Neovim only” decision must be verified against the installed binary.

### Verification path
- Startup verification must confirm `init.lua:3` no longer reaches lazy.nvim, no lazy path is prepended, and `config.keymaps`/`config.options` still load at `init.lua:4-5`.
- Representative behavior includes Telescope mappings from `lua/plugins/telescope.lua:13-18`, Neo-tree from `lua/plugins/neotree.lua:10-12`, Nord from `lua/plugins/themes.lua:5-6`, Oil from `lua/plugins/oil.lua:11-13`, none-ls mappings from `lua/plugins/nonels.lua:28-30`, and Hunk command entry points from `lua/plugins/jujutsu.lua:1-5`.
- `lua/config/keymaps.lua:1-25` must remain intact, especially the leader and split/window mappings.
- A clean package directory must reconstruct the manifest's pinned revisions, include required dependencies, exclude lazy.nvim, and successfully build telescope-fzf-native.
- `:PackInstall` and `:PackUpdate` or validated equivalents must be available, explicit, and produce clear failure/success output.

## Code References
- `init.lua:1-5` — startup order and plugin-manager boundary.
- `lua/config/lazy.lua:1-35` — lazy.nvim bootstrap, runtimepath, import, checker, and install behavior.
- `lua/config/keymaps.lua:1-25` — global leader and core mappings.
- `lua/plugins/telescope.lua:1-20` — Telescope dependencies, build metadata, setup, and mappings.
- `lua/plugins/neotree.lua:3-18` — Neo-tree declaration and setup.
- `lua/plugins/neotree.lua:53-67` — Web Devicons usage and fallback behavior.
- `lua/plugins/neotree.lua:365-387` — LSP file operations and window picker specs.
- `lua/plugins/jujutsu.lua:1-89` — Hunk trigger and deferred configuration body.
- `lua/plugins/nonels.lua:1-30` — none-ls runtime imports, tools, sources, and mappings.
- `lua/plugins/mason.lua:1-8` — standalone Mason initialization.
- `lua/plugins/lualine.lua:1-52` — Lualine dependency and setup.
- `lua/plugins/oil.lua:1-14` — Oil eager declaration and setup.
- `lua/plugins/themes.lua:1-7` — Nord eager loading and colorscheme.
- `lua/plugins/colorizer.lua:1-8` — Colorizer setup.
- `lazy-lock.json:1-21` — locked manager/plugin revisions.
- `.rpiv/artifacts/discover/2026-11-26_23-26-30_vim-pack-migration.md:1-151` — settled intent, requirements, and decisions.

## Integration Points

### Inbound References
- `init.lua:3` — loads the plugin-management module.
- `init.lua:4-5` — loads keymaps and options after plugin setup.
- `lua/config/keymaps.lua:1-25` — core mappings that must not be displaced by plugin migration.
- Plugin configuration callbacks in `lua/plugins/*.lua` — current consumers of the plugin-manager import mechanism.

### Outbound Dependencies
- `lua/config/lazy.lua:2-16` — lazy.nvim checkout and runtimepath dependency to remove.
- `lua/plugins/neotree.lua:5-9` — Plenary, Nui, and Web Devicons.
- `lua/plugins/neotree.lua:366-368` — Plenary and Neo-tree for LSP file operations.
- `lua/plugins/telescope.lua:4-8` — Plenary and telescope-fzf-native with native build requirement.
- `lua/plugins/oil.lua:6-8` — Mini Icons.
- `lua/plugins/lualine.lua:2` — Web Devicons.
- `lua/plugins/nonels.lua:2-5` — none-ls-extras.

### Infrastructure Wiring
- `lua/config/lazy.lua:24-29` — current plugin discovery/config execution wiring.
- `lua/plugins/jujutsu.lua:2-4` — current Hunk command-trigger contract; native replacement must create equivalent command wiring.
- `lazy-lock.json:1-21` — current revision source for the initial central manifest.

## Architecture Insights
- Plugin metadata and behavior are currently co-located in lazy specs; a central native manifest must preserve an explicit configuration execution phase rather than treating installation as configuration.
- Hunk is the only plugin whose current deferred semantics require a custom native command shim; ordinary startup plugins can be loaded and configured from the manifest.
- The manager currently provides more than installation: runtimepath activation, dependency ordering, callback execution, and command-trigger loading.
- Dependency removal should be evidence-driven even though the developer selected aggressive cleanup; Mason is the first confirmed removal because its setup has no tool-installation wiring.
- The native API's `load = false` model is suitable for Hunk, but exact command replacement and update semantics must be validated against the installed Neovim revision.
- Telescope's lazy.nvim `build` field is not a portable vim.pack manifest field; build handling is a design risk requiring direct validation.

## Precedents & Lessons
3 similar past changes analyzed.

### Precedent: Initial lazy.nvim setup
**Commit(s)**: `3182156` — "Created my neovim setup from scratch" (2026-05-17)
**Blast radius**: 8 files across startup, plugin bootstrap, plugin declarations, and lockfile.
**Follow-up fixes**: none found.
**Takeaway**: Translate both plugin metadata and behavioral configuration; replacing only the bootstrap is insufficient.

### Precedent: Expanded plugin and LSP configuration
**Commit(s)**: `411aafb` — "Created my neovim setup from scratch" (2026-05-17)
**Blast radius**: 16 files across startup, plugin specs, LSP/tool configuration, and lockfile.
**Follow-up fixes**: none found.
**Takeaway**: Account for transitive dependencies and build hooks, not only top-level repositories.

### Precedent: Final lazy.nvim snapshot
**Commit(s)**: `cc8c633` — "Neovim config" (2026-05-17)
**Blast radius**: 18 files across startup, plugin specs, and lockfile.
**Follow-up fixes**: none found through the current tip.
**Takeaway**: Use the lockfile as the initial revision source and verify clean installation before updates.

### Composite Lessons
- No historical vim.pack precedent exists; validate behavior against the installed Neovim version.
- Preserve Hunk command loading, Telescope's native build, transitive dependencies, and explicit startup ordering.
- Treat dependency deletion as a separate verification surface.

## Historical Context (from `.rpiv/artifacts/`)
- `.rpiv/artifacts/discover/2026-11-26_23-26-30_vim-pack-migration.md` — settled migration intent and requirements.

## Developer Context
**Q (discover: Intent and learning outcome): What problem are you solving with this migration, and what would success look like for you when using this Neovim setup?**
A: Learn vim.pack.

**Q (discover: Native installation and preservation target): What would you like to be able to do with vim.pack after the migration?**
A: Native install/update.

**Q (discover: Startup and command loading): Should current startup and Hunk command-triggered loading be preserved?**
A: Keep behavior.

**Q (discover: Dependency and build handling): Should declared dependencies and Telescope's build step be preserved unchanged?**
A: Reevaluate them.

**Q (discover: Manager replacement scope): Should lazy.nvim be replaced entirely while preserving current configuration and adding native maintenance commands?**
A: Yes, replace lazy.

**Q (discover: Plugin layout): How should the native setup be organized?**
A: Central manifest.

**Q (discover: Dependency cleanup level): Conservative or aggressive dependency cleanup?**
A: Aggressive cleanup.

**Q (discover: Neovim compatibility): What compatibility target should the migration use?**
A: Current Neovim only.

**Q (discover: Maintenance interface): How should native plugin maintenance be invoked?**
A: User commands.

**Q (discover: Initial plugin revisions): Should initial revisions be pinned from `lazy-lock.json`?**
A: Pin initially.

**Q (discover: Completion verification): What should define success?**
A: Behavior + commands.

**Q (research checkpoint: Hunk loading): Which Hunk loading tradeoff should the design prioritize?**
A: Preserve deferred loading.

**Q (research checkpoint: Tool deps): What should happen to Mason given it only initializes itself and does not manage configured external tools?**
A: Remove Mason.

## Related Research

## Open Questions
- The exact `vim.pack` API signatures and build-hook behavior must be checked against the installed Neovim binary before implementation; the API is still 0.12-era/experimental.
- The design must determine how to invoke or wrap Telescope's `make` build under the target vim.pack revision without copying lazy.nvim's `build` field mechanically.
