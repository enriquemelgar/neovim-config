# Neovim Configuration

Personal Neovim configuration built around [lazy.nvim](https://github.com/folke/lazy.nvim), Neovim's native LSP, Telescope, Neo-tree, and JJ integration.

## Requirements

- Neovim 0.11+
- Git
- A compiler/toolchain for plugins that build native extensions
- Optional: `ripgrep` for Telescope live grep
- Optional: Java 25 for the Java tooling configuration

The configuration uses Mason to install and manage several language servers and tools automatically.

## Installation

Back up your existing configuration, then clone this repository as your Neovim config directory:

```bash
mv ~/.config/nvim ~/.config/nvim.backup
git clone https://github.com/enriquemelgar/neovim-config.git ~/.config/nvim
```

Start Neovim and allow `lazy.nvim` to install the configured plugins:

```bash
nvim
```

Plugin state is pinned in `lazy-lock.json`.

## Included Features

- Native LSP configuration with diagnostics, code actions, rename, navigation, and restart support
- Language tooling for Lua, Rust, TypeScript, Tailwind CSS, C/C++, Kotlin, and Java
- Mason-managed language servers, formatters, and linters
- Telescope file search, grep, buffers, help, and man pages
- Neo-tree filesystem, buffers, Git status, diagnostics, and JJ status views
- JJ conflict and change-management integrations
- Debug Adapter Protocol support with:
  - Breakpoints and conditional breakpoints
  - Debug UI and REPL
  - Virtual-text variable values
- Hunk-based diff editing
- Completion through blink.cmp
- Bufferline and Lualine status/navigation bars
- Nord theme, colorizer, and developer-focused editor defaults
- Pi integration for sending prompts and files to a Pi session

## Useful Keymaps

The leader key is `<Space>`.

### Search

| Keymap | Action |
| --- | --- |
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fb` | List buffers |
| `<leader>fh` | Help tags |
| `<leader>fo` | Man pages |

### Explorer and Diagnostics

| Keymap | Action |
| --- | --- |
| `<leader>e` | Toggle Neo-tree |
| `<leader>ej` | Toggle Neo-tree JJ view |
| `<leader>od` | Open diagnostic float |
| `<leader>la` | LSP code action |
| `<leader>lr` | Rename symbol |
| `K` | Hover documentation |
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gr` | Find references |

### Debugging

| Keymap | Action |
| --- | --- |
| `<leader>db` | Toggle breakpoint |
| `<leader>dB` | Add conditional breakpoint |
| `<leader>dc` | Continue or start debugging |
| `<leader>dt` | Terminate debugging |
| `<leader>do` | Toggle debug UI |
| `<leader>dr` | Toggle debug REPL |

### Splits and File Changes

| Keymap | Action |
| --- | --- |
| `<leader>sv` | Vertical split |
| `<leader>sh` | Horizontal split |
| `<leader>ct` | Check for external file changes |

Use `<leader>?` or press `<Space>` and wait to browse available mappings through Which-Key.

## Language Servers

The following tools are configured through Mason where available:

- `clangd`
- `lua-language-server`
- `rust-analyzer`
- `typescript-language-server`
- `tailwindcss-language-server`
- `kotlin-lsp`

Java is configured through `nvim-java` and JDTLS. Project JDKs can be exposed with environment variables such as:

```bash
export JAVA_HOME_17=/path/to/jdk-17
export JAVA_HOME_25=/path/to/jdk-25
```

Java 25 is configured as the default runtime for JDTLS.

## Configuration Layout

```text
init.lua                 Entry point
lua/config/lazy.lua      lazy.nvim bootstrap and plugin loading
lua/config/options.lua   Editor options and file-change handling
lua/config/keymaps.lua   Global keymaps
lua/config/lsp.lua       Native LSP and diagnostics setup
lua/plugins/             Individual plugin specifications
lsp/                     Additional LSP configuration
lazy-lock.json           Locked plugin revisions
```

## Updating Plugins

Inside Neovim:

```vim
:Lazy
```

From the command line, plugin updates can also be managed with lazy.nvim's normal commands. Review changes to `lazy-lock.json` before committing them.

## JJ Workflow

This repository can be used with Jujutsu in a colocated Git repository:

```bash
jj status
jj log
jj bookmark list
jj git fetch
jj git push -b your-bookmark
```

Neo-tree includes a JJ status source, and `<leader>ej` opens it.
