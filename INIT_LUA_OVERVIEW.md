# init.lua overview

This Neovim config:

- Sets `mapleader` and `maplocalleader` to space.
- Bootstraps `mini.deps` and uses it to manage plugins.
- Uses Xcode Dark colorscheme with custom comment and transparent highlight groups.
- Configures many `mini.nvim` modules, including statusline, tabline, ai, pairs, bracketed, completion, clue, map, and more.
- Sets up LSP support for `lua_ls`, `lemminx`, and Java/JDTLS.
- Uses `snacks.nvim` for the main UI: explorer, pickers, dashboard, notifications, input, indent guides, scrolling, and Lazygit.
- Adds Copilot, Sidekick, ToggleTerm, Conform, and Treesitter.
- Defines keymaps for saving, quitting, file navigation, LSP actions, formatting, minimap control, and Sidekick commands.

Notable details:

- Copilot is configured to avoid the default Tab mapping and uses `<M-CR>` for acceptance.
- Java buffers auto-start JDTLS with project-root detection and a dedicated workspace directory.
- `mini.trailspace`, `conform`, and LSP formatting are wired into a single `g=` formatting key.
- Sidekick uses Copilot as its suggestion engine and exposes several leader mappings under `<leader>a`.
