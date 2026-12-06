---
date: 2026-11-26T23:42:53+0100
author: enriquemelgar
commit: cc8c633
branch: no-branch
repository: nvim
topic: "vim.pack migration"
tags: [design, vim-pack, plugin-management, neovim]
status: in-progress
parent: .rpiv/artifacts/research/2026-11-26_23-34-11_vim-pack-migration.md
last_updated: 2026-11-26T23:42:53+0100
last_updated_by: enriquemelgar
---

# Design: vim.pack migration

## Summary
Replace lazy.nvim with a single central `lua/config/pack.lua` module using the installed Neovim 0.12 vim.pack API. The module will own package declarations, setup callbacks, explicit maintenance commands, dependency-safe eager loading, Telescope build handling, and Hunk's deferred command loading while preserving the existing startup seam at `init.lua:3`.

## Requirements
- Replace lazy.nvim entirely; no lazy.nvim bootstrap or runtimepath entry remains.
- Keep plugin setup before `config.keymaps` and `config.options`.
- Use a central manifest/config module with initial lockfile revisions and mutable refs for updates.
- Require explicit `:PackInstall`; do not perform startup network installation or updates.
- Expose `:PackInstall` and `:PackUpdate` with actionable error reporting.
- Preserve current plugin setup, keymaps, colorscheme, dependency order, and Hunk command behavior.
- Preserve Telescope's native extension build through the target vim.pack-supported build mechanism.
- Remove Mason and other demonstrably unnecessary manager-shaped metadata.
- Target the installed Neovim 0.12.6 API; no older-version fallback.

## Current State Analysis
The startup entrypoint calls `require("config.lazy")` before keymaps, options, and LSP setup (`init.lua:1-7`). `lua/config/lazy.lua:1-35` currently bootstraps lazy.nvim, mutates `runtimepath`, imports all `lua/plugins/*.lua` specs, and provides callback execution and command-trigger loading. The plugin files are not standalone modules: their returned tables are interpreted by lazy.nvim.

### Key Discoveries
- `init.lua:3-5` is the required replacement boundary and ordering contract.
- `lua/config/lazy.lua:5-13` is the existing error-reporting pattern to reuse.
- `lua/plugins/telescope.lua:4-8` contains Plenary, telescope-fzf-native, and lazy.nvim's `build = "make"` metadata.
- `lua/plugins/neotree.lua:365-387` requires Neo-tree before file operations and configures window picker.
- `lua/plugins/nonels.lua:7-24` directly requires none-ls and none-ls-extras modules.
- `lua/plugins/jujutsu.lua:1-5` has no local commands; lazy.nvim supplies the only command-loader mechanism.
- `lazy-lock.json:1-21` maps short plugin names to initial branches and commits; `lazy.nvim` at line 3 must be excluded.
- The installed binary is Neovim 0.12.6 and exposes `vim.pack.add`, `vim.pack.del`, `vim.pack.get`, and `vim.pack.update`.
- Official vim.pack references: `https://neovim.io/doc/user/pack.html`, `https://neovim.io/doc/user/autocmd.html#PackChanged`.

## Scope
### Building
- Central package manifest and callback runner in `lua/config/pack.lua`.
- Explicit installation/update commands and failure reporting.
- Dependency-safe eager plugin loading and setup migration.
- Telescope native build integration.
- Hunk command shims with deferred activation and command forwarding.
- Startup wiring change and removal of lazy-specific files/specs/Mason.

### Not Building
- Neovim versions before the installed 0.12.6 target.
- Automatic startup network reconciliation or update checks.
- A compatibility layer that keeps lazy.nvim available.
- A redesign of unrelated LSP, options, or global keymap configuration.
- Mason tool installation or external CLI provisioning.

## Decisions

### Startup seam
Follow the ordered startup-module pattern and replace the implementation behind `init.lua:3`; keep plugin setup before `init.lua:4-5`.

### Error handling
Follow `lua/config/lazy.lua:5-13`: capture command output, display actionable errors with `vim.api.nvim_echo`, and fail visibly rather than silently continuing.

### Central ownership
Use one central `lua/config/pack.lua` module for package declarations, setup callbacks, load order, commands, and Hunk loading. Do not preserve lazy-shaped returned tables.

### Build handling
Use the native vim.pack-supported build-hook mechanism for telescope-fzf-native, validating the installed API and repository hook instead of copying lazy.nvim's `build` field.

### Startup installation
Do not install or update over the network during startup. Missing packages direct the user to `:PackInstall`.

### Revision updates
Use lockfile commits for the initial state, then use mutable branch/tag refs for packages intended to advance with `:PackUpdate`.

### Hunk loading
Preserve deferred loading with explicit command stubs that activate Hunk, run its setup, and forward the original command.

### Dependency cleanup
Remove Mason because its current setup is standalone and does not manage the configured external tools (`lua/plugins/mason.lua:1-8`). Retain direct runtime dependencies proven by `require` calls and setup ordering.

## Architecture

### `lua/config/pack.lua` — NEW
Central vim.pack manifest, package loading/configuration, maintenance commands, error handling, and Hunk command shim.

```lua
local M = {}

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local packages = {
  { src = "https://github.com/julienvincent/hunk.nvim", name = "hunk.nvim", pin = "0c75192802f2a12020155cdb92a0f7b723cef499", ref = "master" },
  { src = "https://github.com/nvim-lualine/lualine.nvim", name = "lualine.nvim", pin = "221ce6b2d999187044529f49da6554a92f740a96", ref = "master" },
  { src = "https://github.com/nvim-mini/mini.icons", name = "mini.icons", pin = "98faae31e9be1cc054ae63485e58ceb185efcad0", ref = "main" },
  { src = "https://github.com/nvim-neo-tree/neo-tree.nvim", name = "neo-tree.nvim", pin = "1a14083046d96e88e361d1da00761c40d45012f3", ref = "v3.x" },
  { src = "https://github.com/nvimtools/none-ls-extras.nvim", name = "none-ls-extras.nvim", pin = "9a8b8a9aeb43382e5aaf49b00b7cfb5d42d32118", ref = "main" },
  { src = "https://github.com/nvimtools/none-ls.nvim", name = "none-ls.nvim", pin = "c4b82bb63b13856ba4d6b971b7aad3bb38fc6fe2", ref = "main" },
  { src = "https://github.com/shaunsingh/nord.nvim", name = "nord.nvim", pin = "80c1e5321505aeb22b7a9f23eb82f1e193c12470", ref = "master" },
  { src = "https://github.com/MunifTanjim/nui.nvim", name = "nui.nvim", pin = "10fc361835c856ba4233ef5ea135b919bf3dce97", ref = "main" },
  { src = "https://github.com/norcalli/nvim-colorizer.lua", name = "nvim-colorizer.lua", pin = "a065833f35a3a7cc3ef137ac88b5381da2ba302e", ref = "master" },
  { src = "https://github.com/antosha417/nvim-lsp-file-operations", name = "nvim-lsp-file-operations", pin = "276f096ef324c140d00bd0188a0e70382e156771", ref = "master" },
  { src = "https://github.com/nvim-tree/nvim-web-devicons", name = "nvim-web-devicons", pin = "5f032a85be210cd1c6ac98861eb3b187ff3bd5eb", ref = "master" },
  { src = "https://github.com/s1n7ax/nvim-window-picker", name = "nvim-window-picker", pin = "6382540b2ae5de6c793d4aa2e3fe6dbb518505ec", ref = "main" },
  { src = "https://github.com/stevearc/oil.nvim", name = "oil.nvim", pin = "b73018b75affd13fa38e2fc94ef753b465f770d7", ref = "master" },
  { src = "https://github.com/pablopunk/pi.nvim", name = "pi.nvim", pin = "fab2a7932a5478e522d609a9fd39a7aac6c0440d", ref = "main" },
  { src = "https://github.com/nvim-lua/plenary.nvim", name = "plenary.nvim", pin = "74b06c6c75e4eeb3108ec01852001636d85a932b", ref = "master" },
  { src = "https://github.com/nvim-telescope/telescope-fzf-native.nvim", name = "telescope-fzf-native.nvim", pin = "b25b749b9db64d375d782094e2b9dce53ad53a40", ref = "main" },
  { src = "https://github.com/nvim-telescope/telescope.nvim", name = "telescope.nvim", pin = "5255aa27c422de944791318024167ad5d40aad20", ref = "master" },
}

local function specs(field)
  return vim.tbl_map(function(package)
    return { src = package.src, name = package.name, version = package[field] }
  end, packages)
end

local function show_failure(command, err)
  vim.api.nvim_echo({
    { command .. " failed:\n", "ErrorMsg" },
    { tostring(err), "WarningMsg" },
    { "\nRun the command again after fixing the reported problem.", "WarningMsg" },
  }, true, {})
end

function M.install()
  local ok, err = pcall(vim.pack.add, specs("pin"), { load = false })
  if not ok then
    show_failure(":PackInstall", err)
    return
  end
  vim.notify("vim.pack packages installed at their initial revisions", vim.log.levels.INFO)
end

function M.update()
  local ok, err = pcall(vim.pack.add, specs("ref"), { load = false })
  if ok then
    ok, err = pcall(vim.pack.update)
  end
  if not ok then
    show_failure(":PackUpdate", err)
    return
  end
  vim.notify("vim.pack packages updated", vim.log.levels.INFO)
end

vim.api.nvim_create_user_command("PackInstall", M.install, {})
vim.api.nvim_create_user_command("PackUpdate", M.update, {})

return M
```

### `init.lua:3-4` — MODIFY
Replace the old startup seam with a transitional native command layer while preserving lazy.nvim callbacks until Slice 2.

```lua
require("config.lazy")
require("config.pack")
```

## Slices

### Slice 1: Native package foundation

**Files**: `lua/config/pack.lua`, `init.lua`

#### Automated Verification:
- [ ] The package registry contains the non-manager lockfile revisions and excludes lazy.nvim and Mason.
- [ ] `:PackInstall` and `:PackUpdate` are registered and report failures visibly.
- [ ] No native package install or update runs automatically during startup; only explicit commands call vim.pack operations.
- [ ] Existing lazy.nvim startup behavior remains available while the native command layer is introduced.

#### Manual Verification:
- [ ] Starting Neovim preserves the existing plugin behavior while exposing `:PackInstall` and `:PackUpdate`.
- [ ] Running `:PackInstall` explicitly reconciles the declared package set at the initial revisions.

### Slice 2: Eager plugin configuration

**Files**: `lua/config/pack.lua`, `lua/plugins/*.lua` (DELETE), `lua/plugins/mason.lua` (DELETE)

#### Automated Verification:
- [ ] The central module contains the non-Hunk package refs and setup callbacks in dependency-safe order.
- [ ] No remaining `lua/plugins/*.lua` spec is imported or required by startup.
- [ ] Mason is absent from the manifest and no `require("mason")` remains.
- [ ] Telescope, Neo-tree, Oil, Nord, Lualine, Colorizer, none-ls, Pi, file operations, and window picker setup code is represented.

#### Manual Verification:
- [ ] Telescope mappings, Neo-tree `<leader>e`, Oil, Nord colorscheme, Lualine, Colorizer, none-ls mappings, and Pi mappings work after startup.
- [ ] Telescope's native extension build succeeds through the validated vim.pack build path.

### Slice 3: Deferred Hunk and cleanup

**Files**: `lua/config/pack.lua`, `lua/config/lazy.lua` (DELETE), `lazy-lock.json` (DELETE)

#### Automated Verification:
- [ ] Hunk is not active on ordinary startup and the two Hunk command stubs are registered.
- [ ] Each Hunk command activates Hunk, runs setup once, and forwards command arguments without recursion.
- [ ] No `require("lazy")`, lazy bootstrap path, or lazy lock entry remains.
- [ ] Repository search confirms no lazy.nvim runtimepath mutation remains.

#### Manual Verification:
- [ ] `:HunkDiffView` and `:HunkDiffEditor` both load Hunk on demand and execute successfully.
- [ ] `:set runtimepath?` contains managed plugins but no lazy.nvim path.

## Desired End State

```lua
-- init.lua
require("config.pack")
require("config.keymaps")
require("config.options")
```

```vim
:PackInstall
:PackUpdate
:HunkDiffView
:HunkDiffEditor
```

## File Map
- `lua/config/pack.lua` — NEW/MODIFY — central vim.pack manifest, setup callbacks, command layer, and Hunk shim.
- `init.lua` — MODIFY — replace lazy module entrypoint while preserving order.
- `lua/plugins/*.lua` — DELETE — remove lazy.nvim-shaped specs after callback migration.
- `lua/plugins/mason.lua` — DELETE — remove unused standalone Mason setup.
- `lua/config/lazy.lua` — DELETE — remove lazy.nvim bootstrap/configuration.
- `lazy-lock.json` — DELETE — replace with central manifest revisions and exclude lazy.nvim.

## Ordering Constraints
- Set `mapleader` and `maplocalleader` before any callback creates mappings.
- Nord must load before its colorscheme callback and before dependent visual setup.
- Web Devicons, Plenary, Nui, Mini Icons, and none-ls-extras must be active before consumers configure.
- Neo-tree setup precedes LSP file operations setup.
- Telescope-fzf-native build must complete before treating the Telescope dependency set as ready.
- Hunk remains inactive until one of its command stubs is invoked.
- Cleanup/deletion follows successful callback migration and verification.

## Verification Notes
- Validate exact local API signatures with `:help vim.pack`, `:help vim.pack.add()`, `:help vim.pack.update()`, and `:help PackChanged`.
- Verify package installation does not occur during normal startup.
- Verify immutable initial revisions and mutable update refs are represented intentionally.
- Verify telescope-fzf-native's build hook under Neovim 0.12.6; do not assume lazy.nvim's `build = "make"` transfers directly.
- Verify Hunk command forwarding does not recurse into its own shim.
- Preserve `lua/config/keymaps.lua:1-25` and `init.lua:7-44` unchanged.
- Git history has no prior vim.pack migration; validate behavior explicitly rather than copying precedent.

## Performance Considerations
Startup must avoid network activity and update checks. Eager plugin activation remains comparable to the current configuration; Hunk remains deferred to avoid loading its implementation during ordinary startup. Maintenance work is explicit and may perform network/build operations only when invoked.

## Migration Notes
Initial package refs derive from `lazy-lock.json` commits, excluding lazy.nvim and Mason. After the first verified install, updateable entries may use the recorded branch/tag refs so `vim.pack.update()` can advance them. The migration is not backward-compatible with the old lazy.nvim bootstrap; rollback requires restoring the prior `init.lua`, `lua/config/lazy.lua`, plugin specs, and lockfile.

## Pattern References
- `init.lua:1-5` — ordered startup modules; preserve the plugin-before-keymaps/options contract.
- `lua/config/lazy.lua:5-13` — visible fatal resource error handling.
- `lua/plugins/jujutsu.lua:1-5` — existing command-trigger contract to reimplement explicitly.
- `lua/plugins/neotree.lua:53-67` — guarded optional dependency and fallback pattern.
- `lua/plugins/telescope.lua:1-19` — complete plugin metadata plus setup/mapping pattern.

## Developer Context
- `init.lua:3` — follow the existing startup seam: **Follow startup seam**.
- `lua/config/lazy.lua:5-13` — follow the existing error style: **Follow error pattern**.
- `lua/plugins/telescope.lua:1-20`, `lua/plugins/neotree.lua:1-411` — central module owns all callbacks: **One central module**.
- `lua/plugins/telescope.lua:7` — Telescope build: **Native build hook**.
- `init.lua:3`, vim.pack install semantics — startup installation: **No startup network**.
- `lazy-lock.json:1-21` — update semantics: **Mutable refs for updates**.
- `lua/plugins/mason.lua:1-8` — Mason: **Remove Mason**.
- `init.lua:3-4`, `lua/config/lazy.lua:24-29` — Slice 1 micro-checkpoint: **retain the lazy bridge temporarily so existing callbacks remain active while the native command foundation is introduced**.
- `lua/plugins/jujutsu.lua:1-5` — Hunk: **Preserve deferred loading**.

## Design History
- Slice 1: Native package foundation — approved as generated
- Slice 2: Eager plugin configuration — pending
- Slice 3: Deferred Hunk and cleanup — pending

## References
- `.rpiv/artifacts/research/2026-11-26_23-34-11_vim-pack-migration.md`
- `.rpiv/artifacts/discover/2026-11-26_23-26-30_vim-pack-migration.md`
- `https://neovim.io/doc/user/pack.html`
- `https://neovim.io/doc/user/autocmd.html#PackChanged`
