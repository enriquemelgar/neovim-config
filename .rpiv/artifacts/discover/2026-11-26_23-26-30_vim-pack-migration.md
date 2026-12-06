---
date: 2026-11-26T23:26:30+0100
author: enriquemelgar
commit: cc8c633
branch: no-branch
repository: nvim
topic: "vim.pack migration"
tags: [intent, frd, plugin-management, vim-pack]
status: ready
last_updated: 2026-11-26T23:26:30+0100
last_updated_by: enriquemelgar
---

# FRD: vim.pack migration

## Summary
Migrate the current Neovim configuration from lazy.nvim to native vim.pack so the developer can learn and use native plugin installation and update workflows. Preserve current plugin behavior, keymaps, and configuration where practical, while consolidating plugin declarations into a central manifest and auditing dependencies aggressively.

## Problem & Intent
Learn vim.pack.

The desired learning outcome is to use native install/update capabilities while keeping the existing setup usable.

## Goals
- Replace lazy.nvim entirely with vim.pack.
- Provide explicit, discoverable user commands for plugin installation and updates.
- Preserve current plugin configurations, keymaps, startup behavior, and Hunk command-triggered loading.
- Initially pin plugins to the revisions recorded in `lazy-lock.json` for a reproducible migration.
- Use a central plugin manifest to make the native setup easy to inspect and learn from.
- Aggressively remove dependencies that are demonstrably unnecessary while retaining required runtime dependencies and build steps.

## Non-Goals
- Redesign the overall plugin-loading strategy beyond preserving the current startup behavior and Hunk's command-triggered behavior.
- Maintain compatibility with older Neovim versions that do not provide the target vim.pack API.
- Preserve lazy.nvim-specific metadata or continue running lazy.nvim alongside vim.pack.

## Functional Requirements
1. The system SHALL bootstrap and manage the configured plugins using vim.pack without requiring lazy.nvim.
2. The system SHALL define the current plugin set and initial pinned revisions in a central manifest.
3. The system SHALL preserve existing plugin configuration, keymaps, and user-visible functionality unless a dependency audit proves a declaration redundant.
4. The system SHALL preserve the current behavior in which most plugins load at startup and Hunk loads for `HunkDiffView` and `HunkDiffEditor`.
5. The system SHALL preserve required plugin dependencies and Telescope's native `make` build step, while removing dependencies proven unnecessary by the audit.
6. The system SHALL expose explicit commands for installing/reconciling plugins and updating plugins, including `:PackInstall` and `:PackUpdate` or their validated native equivalents.
7. The system SHALL allow the configuration to be reconstructed from the central manifest and pinned revisions during the initial migration.

## Non-Functional Requirements
- **Performance**: Preserve current startup behavior; no automatic update or network reconciliation during every startup.
- **Security**: Clone and update only the explicitly declared plugin repositories; do not introduce unreviewed executable bootstrap code beyond the native plugin workflow.
- **UX / Accessibility**: Maintenance operations must be discoverable through named Neovim commands and report failures clearly.
- **Reliability**: Installation and update failures must produce actionable errors and must not silently leave the configuration believing a plugin is available when it is not.

## Constraints & Assumptions
- The target is the current Neovim version and its supported vim.pack API; older-version fallback support is out of scope.
- The existing configuration uses lazy.nvim bootstrapping in `lua/config/lazy.lua:1-35` and plugin specs under `lua/plugins/`.
- The current plugin set and pinned revisions are recorded in `lazy-lock.json`.
- Most current plugin specs are startup-loaded; Hunk is command-triggered through `lua/plugins/jujutsu.lua:1-4`.
- Telescope's native extension currently requires `build = "make"` in `lua/plugins/telescope.lua:4-8`.
- The central manifest is preferred over retaining the existing per-plugin lazy.nvim specification layout.

## Acceptance Criteria
- [ ] Starting Neovim after the migration succeeds without bootstrapping, requiring, or adding lazy.nvim to `runtimepath`.
- [ ] Existing configured keymaps and representative plugin features work after startup, including Telescope mappings, Neo-tree toggle, and the configured colorscheme.
- [ ] Hunk remains available through `HunkDiffView` and `HunkDiffEditor` without being loaded eagerly if the native implementation supports the preserved behavior.
- [ ] `:PackInstall` and `:PackUpdate` (or documented validated native equivalents) are available and produce clear success/failure output.
- [ ] A clean plugin directory can be populated from the central manifest using the initial pinned revisions, and Telescope's native extension build completes with `make`.
- [ ] The dependency audit removes only dependencies identified as unnecessary while retaining dependencies required by the surviving plugin configurations.

## Recommended Approach
Replace `lua/config/lazy.lua` with a central native plugin manifest and a small command layer built around the current vim.pack API. Translate plugin declarations and configuration into the new layout, preserve startup and Hunk command-triggered behavior, carry over initial revisions from `lazy-lock.json`, and remove lazy.nvim-specific files after verification.

## Decisions

### Intent and learning outcome
**Question**: What problem are you solving with this migration, and what would success look like for you when using this Neovim setup?
**Recommended**: n/a — `intent` question
**Chosen**: Learn vim.pack.
**Rationale**: This is the developer's stated motivation.

### Native installation and preservation target
**Question**: What would you like to be able to do with vim.pack after the migration: install/update plugins natively, reproduce your current configuration unchanged, or also redesign plugin loading and configuration around vim.pack?
**Recommended**: Native install/update
**Chosen**: Native install/update.
**Rationale**: Learn the native workflow while preserving the current setup as much as possible.

### Startup and command loading
**Question**: From the probe I inferred that most current plugins load at startup, while Hunk is loaded only for `HunkDiffView`/`HunkDiffEditor` (`lua/config/lazy.lua:25-29`, `lua/plugins/jujutsu.lua:1-4`). Keep this behavior for the migration, or change it as part of the work?
**Recommended**: Keep behavior
**Chosen**: Keep behavior.
**Rationale**: Avoid changing the current editing experience while replacing the manager; evidence confirmed from the existing plugin setup.

### Dependency and build handling
**Question**: From the probe I inferred that the migration must preserve declared dependencies and Telescope's `make` build step (`lua/plugins/neotree.lua:5-9`, `lua/plugins/telescope.lua:4-8`). Keep these requirements?
**Recommended**: Keep dependencies
**Chosen**: Reevaluate them.
**Rationale**: The developer wants dependency cleanup as part of the migration while retaining requirements proven necessary.

### Manager replacement scope
**Question**: Should this migration replace lazy.nvim entirely, while keeping your current plugin configurations and keymaps working, and add a small native workflow for installing and updating plugins with vim.pack?
**Recommended**: Yes, replace lazy
**Chosen**: Yes, replace lazy.
**Rationale**: A complete native migration best supports learning vim.pack.

### Plugin layout
**Question**: How should the native setup be organized?
**Recommended**: Central manifest
**Chosen**: Central manifest.
**Rationale**: Optimizes discoverability and makes the complete native plugin set easy to inspect.

### Dependency cleanup level
**Question**: For the dependency audit, should we remove only dependencies that are demonstrably unused or redundant, while retaining runtime-required plugins and Telescope's native extension build?
**Recommended**: Conservative audit
**Chosen**: Aggressive cleanup.
**Rationale**: The developer prefers a smaller, cleaner native setup and accepts increased migration risk.

### Neovim compatibility
**Question**: What compatibility target should the migration use for vim.pack?
**Recommended**: Current Neovim only
**Chosen**: Current Neovim only.
**Rationale**: Use the full native API without adding an older-version fallback.

### Maintenance interface
**Question**: How should you invoke native plugin maintenance?
**Recommended**: User commands
**Chosen**: User commands.
**Rationale**: Named commands optimize learnability and discoverability during daily use.

### Initial plugin revisions
**Question**: Should the migration initially pin plugins to the revisions recorded in `lazy-lock.json`, then let `:PackUpdate` move them forward?
**Recommended**: Pin initially
**Chosen**: Pin initially.
**Rationale**: Reproducibility makes the first migration easier to troubleshoot.

### Completion verification
**Question**: Which verification should define a successful migration?
**Recommended**: Behavior + commands
**Chosen**: Behavior + commands.
**Rationale**: The migration must preserve the editing experience and demonstrate the native maintenance workflow.

## Open Questions

## References
- `init.lua`
- `lua/config/lazy.lua`
- `lua/plugins/`
- `lazy-lock.json`
