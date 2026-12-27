--------------------------------------------------------------------------------
-- 1. SET LEADER KEYS (Must be defined before plugins/mappings)
--------------------------------------------------------------------------------
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

--------------------------------------------------------------------------------
-- 2. BOOTSTRAP MINI.DEPS
--------------------------------------------------------------------------------
local path_package = vim.fn.stdpath 'data' .. '/site/'
local mini_path = path_package .. 'pack/deps/start/mini.deps'

if not vim.loop.fs_stat(mini_path) then
  vim.cmd 'echo "Installing mini.deps..."'
  vim.fn.system {
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/echasnovski/mini.deps',
    mini_path,
  }
  vim.cmd 'packadd mini.deps'
  vim.cmd 'echo "mini.deps installed!"'
end

-- Initialize mini.deps
require('mini.deps').setup { path = { package = path_package } }

local add = MiniDeps.add

--------------------------------------------------------------------------------
-- 3. SENSIBLE NEOVIM OPTIONS
--------------------------------------------------------------------------------
local opt = vim.opt

opt.number = true -- Turn on line numbers
opt.relativenumber = false -- Static line numbers (1 to ...)
opt.splitright = true
opt.splitbelow = true
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.smartindent = true
opt.ignorecase = true
opt.smartcase = true
opt.termguicolors = true
opt.signcolumn = 'yes'
opt.clipboard = 'unnamedplus'

--------------------------------------------------------------------------------
-- 4. THEME & VISUAL CUSTOMIZATION (Gruvbox Dark)
--------------------------------------------------------------------------------
-- Load Gruvbox using mini.deps
add { source = 'ellisonleao/gruvbox.nvim' }

local has_gruvbox, gruvbox = pcall(require, 'gruvbox')
if has_gruvbox then
  gruvbox.setup {
    terminal_colors = true,
    transparent_mode = false, -- Paint gruvbox's own background (matches OpenCode)
    contrast = '', -- Options: 'hard', '' (medium), 'soft'
    italic = { comments = false }, -- Crisp, non-italic comments
  }
end

vim.o.background = 'dark'
vim.cmd.colorscheme 'gruvbox'

--------------------------------------------------------------------------------
-- 5. THE MINI ECOSYSTEM
--------------------------------------------------------------------------------
add { source = 'echasnovski/mini.nvim' }

local has_mini = pcall(require, 'mini.files')

if has_mini then
  -- Mini.icons
  require('mini.icons').setup()

  -- Mini.files
  require('mini.files').setup()

  -- Mini.statusline
  require('mini.statusline').setup()

  -- Mini.tabline
  require('mini.tabline').setup()

  -- Mini.ai
  require('mini.ai').setup()

  -- Mini.pairs
  require('mini.pairs').setup()

  -- Mini.bracketed
  require('mini.bracketed').setup()

  -- Mini.extra
  require('mini.extra').setup()

  -- Mini.visits
  require('mini.visits').setup()

  -- Mini.indentscope
  require('mini.indentscope').setup { symbol = '│' }

  -- Mini.notify (Silenced background noise)
  require('mini.notify').setup {
    lsp_progress = { enable = false }, -- This turns off the core "validate document" spam
    ERROR = { duration = 5000 },
    WARN = { duration = 3000 },
    INFO = { duration = 0 }, -- Mutes regular info logs completely
  }
  vim.notify = require('mini.notify').make_notify()

  -- Mini.starter
  require('mini.starter').setup()

  -- Mini.trailspace
  require('mini.trailspace').setup()

  -- Mini.diff: changed-line signs, ]h / [h to jump, gh to stage, gH to reset a hunk
  require('mini.diff').setup { view = { style = 'sign' } }

  -- Mini.animate
  require('mini.animate').setup()

  -- Mini.cursorword
  require('mini.cursorword').setup()

  -- Mini.completion
  require('mini.completion').setup {
    delay = { completion = 100, info = 200 },
    window = {
      info = { border = 'single' },
      signature = { border = 'single' },
    },
  }

  -- Mini.hipatterns
  local hipatterns = require 'mini.hipatterns'
  hipatterns.setup {
    highlighters = {
      hex_color = hipatterns.gen_highlighter.hex_color(),
    },
  }

  -- Mini.cmdline
  vim.schedule(function() require('mini.cmdline').setup() end)

  -- Mini.clue (Native Keymap Guide Setup)
  local miniclue = require 'mini.clue'
  miniclue.setup {
    triggers = {
      { mode = { 'n', 'x' }, keys = '<Leader>' },
      { mode = 'n', keys = '[' },
      { mode = 'n', keys = ']' },
      { mode = 'i', keys = '<C-x>' },
      { mode = { 'n', 'x' }, keys = 'g' },
      { mode = { 'n', 'x' }, keys = "'" },
      { mode = { 'n', 'x' }, keys = '`' },
      { mode = { 'n', 'x' }, keys = '"' },
      { mode = { 'i', 'c' }, keys = '<C-r>' },
      { mode = 'n', keys = '<C-w>' },
      { mode = { 'n', 'x' }, keys = 'z' },
    },
    clues = {
      miniclue.gen_clues.square_brackets(),
      miniclue.gen_clues.builtin_completion(),
      miniclue.gen_clues.g(),
      miniclue.gen_clues.marks(),
      miniclue.gen_clues.registers(),
      miniclue.gen_clues.windows(),
      miniclue.gen_clues.z(),

      { mode = 'n', keys = '<leader>f', desc = '+Find/Telescope' },
      { mode = { 'n', 'x' }, keys = '<leader>o', desc = '+OpenCode' },
      { mode = 'n', keys = '<leader>q', desc = '+Quit' },
      { mode = 'n', keys = '<leader>w', desc = '+Write/Save' },
      { mode = 'n', keys = '<leader>t', desc = '+Trim Space' },
      { mode = 'n', keys = '<leader>g', desc = '+Git' },
      { mode = 'n', keys = '<leader>l', desc = '+LSP/Code' },
      { mode = 'n', keys = '<leader>m', desc = '+Minimap/Markdown' },
    },
    window = { config = { border = 'single' } },
  }

  local minimap = require 'mini.map'
  minimap.setup {
    integrations = {
      minimap.gen_integration.builtin_search(),
      minimap.gen_integration.diagnostic {
        error = 'DiagnosticFloatingError',
        warn = 'DiagnosticFloatingWarn',
        info = 'DiagnosticFloatingInfo',
        hint = 'DiagnosticFloatingHint',
      },
    },
    symbols = {
      encode = minimap.gen_encode_symbols.dot '2x2',
    },
    window = {
      side = 'right',
      width = 12,
    },
  }
end

--------------------------------------------------------------------------------
-- 6. MASON & LSP AUTOMATED SETUP (Updated for Neovim 0.11+)
--------------------------------------------------------------------------------
add {
  source = 'neovim/nvim-lspconfig',
  depends = {
    'mason-org/mason.nvim',
    'mason-org/mason-lspconfig.nvim',
  },
}

local has_mason, mason = pcall(require, 'mason')

if has_mason then
  mason.setup {
    ui = { border = 'single' },
  }

  local capabilities = vim.lsp.protocol.make_client_capabilities()

  -- Set up global default capabilities across all servers
  vim.lsp.config('*', {
    capabilities = capabilities,
  })

  -- Explicitly setup the Lua Language Server natively
  vim.lsp.config('lua_ls', {
    settings = {
      Lua = {
        runtime = { version = 'LuaJIT' },
        diagnostics = { globals = { 'vim' } },
        workspace = {
          -- Optimized library lookup paths to eliminate lag
          library = {
            vim.env.VIMRUNTIME,
            os.getenv 'HOME' .. '/.config/nvim/lua',
          },
          checkThirdParty = false,
        },
        telemetry = { enable = false },
      },
    },
  })
  vim.lsp.enable 'lua_ls'

  -- Explicitly enable XML language server
  vim.lsp.config('lemminx', {})
  vim.lsp.enable 'lemminx'

  -- Go language server (autocomplete, go-to-definition, diagnostics, refactors)
  -- Starts automatically when you open a .go file; project root = go.work / go.mod / .git
  vim.lsp.config('gopls', {
    settings = {
      gopls = {
        gofumpt = true, -- Stricter gofmt style
        staticcheck = true, -- Extra GoLand-style inspections
        completeUnimported = true, -- Suggest packages you haven't imported yet
        analyses = { unusedparams = true, unusedwrite = true, nilness = true, shadow = true },
        hints = {
          parameterNames = true,
          assignVariableTypes = true,
          compositeLiteralFields = true,
          constantValues = true,
          rangeVariableTypes = true,
        },
      },
    },
  })
  vim.lsp.enable 'gopls'

  -- Vue + TypeScript: vue_ls handles templates/CSS, vtsls handles TS (also inside .vue)
  vim.lsp.config('vtsls', {
    filetypes = { 'typescript', 'javascript', 'typescriptreact', 'javascriptreact', 'vue' },
    settings = {
      vtsls = {
        tsserver = {
          globalPlugins = {
            {
              name = '@vue/typescript-plugin',
              location = vim.fn.stdpath 'data' .. '/mason/packages/vue-language-server/node_modules/@vue/language-server',
              languages = { 'vue' },
              configNamespace = 'typescript',
            },
          },
        },
      },
    },
  })
  vim.lsp.enable { 'vtsls', 'vue_ls' }

  -- Docker, Compose and YAML (schemas from SchemaStore)
  vim.filetype.add {
    pattern = {
      ['compose.*%.ya?ml'] = 'yaml.docker-compose',
      ['docker%-compose.*%.ya?ml'] = 'yaml.docker-compose',
    },
  }
  add { source = 'b0o/SchemaStore.nvim' }
  local has_schemastore, schemastore = pcall(require, 'schemastore')
  if has_schemastore then
    vim.lsp.config('yamlls', {
      settings = {
        yaml = {
          schemaStore = { enable = false, url = '' },
          schemas = schemastore.yaml.schemas {
            -- Kubernetes manifests are matched by folder name
            extra = {
              {
                name = 'Kubernetes',
                description = 'Kubernetes manifests',
                url = 'kubernetes',
                fileMatch = { '**/k8s/**/*.yaml', '**/kubernetes/**/*.yaml', '**/manifests/**/*.yaml' },
              },
            },
          },
        },
      },
    })
  end
  vim.lsp.enable { 'dockerls', 'docker_compose_language_service', 'yamlls' }

  -- Python: basedpyright for types/completion, ruff for lint/format
  vim.lsp.enable { 'basedpyright', 'ruff' }

  -- Pick a venv or conda env with <leader>lv; restarts the Python LSP with it
  add { source = 'linux-cultist/venv-selector.nvim' }
  local has_venv, venv = pcall(require, 'venv-selector')
  if has_venv then
    venv.setup {
      search = {
        -- Miniconda lives in /opt here, which the built-in searches skip
        conda_envs = { command = "$FD '/bin/python$' /opt/miniconda3/envs --full-path --color never", type = 'anaconda' },
        conda_base = { command = "$FD '/python$' /opt/miniconda3/bin --full-path --color never", type = 'anaconda' },
      },
    }
  end

  -- Rust: rustaceanvim configures and starts rust-analyzer itself (do not lsp.enable it)
  vim.g.rustaceanvim = { server = { default_settings = { ['rust-analyzer'] = { check = { command = 'clippy' } } } } }
  add { source = 'mrcjkb/rustaceanvim' }
end

-- Silence background LSP progress notifications
vim.lsp.handlers['$/progress'] = function() end --------------------------------------------------------------------------------
-- 7. OTHER EXTRA PLUGINS
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- GitHub Copilot (Official Core Engine)
--------------------------------------------------------------------------------
add { source = 'github/copilot.vim' }

-- Disable Copilot's default Tab mapping so it doesn't break your mini.completion
-- or conflict with Sidekick's Next Edit Suggestion navigation!
vim.g.copilot_no_tab_map = true

-- Configure Copilot to use Alt + Enter (or Meta + Return) to accept suggestions safely
vim.keymap.set('i', '<M-CR>', 'copilot#Accept("\\<CR>")', {
  expr = true,
  replace_keycodes = false,
  desc = 'Accept Copilot Suggestion',
})

--------------------------------------------------------------------------------
-- Snacks.nvim (UI Enhancements)
--------------------------------------------------------------------------------
add { source = 'folke/snacks.nvim' }
local has_snacks, snacks = pcall(require, 'snacks')
if has_snacks then
  -- Basic initialization to pretty-up the editor UI
  snacks.setup {
    bigfile = { enabled = true },
    quickfile = { enabled = true },
    statuscolumn = { enabled = true },
    words = { enabled = true },
    styles = {
      notification = {
        border = 'single', -- Matches your crisp layout
      },
    },
  }
end

--------------------------------------------------------------------------------
-- Sidekick.nvim (Folke's Next Edit Suggestions & CLI Dock)
--------------------------------------------------------------------------------
add { source = 'folke/sidekick.nvim' }
local has_sidekick, sidekick = pcall(require, 'sidekick')
if has_sidekick then
  sidekick.setup {
    -- Passing your desired options seamlessly here
    cli = {
      mux = {
        enabled = false,
      },
    },
    -- Ensure your suggestions engine hooks right into your active copilot provider
    suggest = {
      engine = 'copilot',
    },
  }
end

-- Toggleterm Configuration (IntelliJ Bottom-Dock Style)
add { source = 'akinsho/toggleterm.nvim' }
local has_toggleterm, toggleterm = pcall(require, 'toggleterm')
if has_toggleterm then
  toggleterm.setup {
    -- Calculates exactly 1/3 of the total screen height dynamically
    size = function(term)
      if term.direction == 'horizontal' then
        return math.floor(vim.o.lines * 0.33)
      elseif term.direction == 'vertical' then
        return math.floor(vim.o.columns * 0.33)
      end
    end,
    open_mapping = [[<C-\>]], -- Globally toggles terminal from ANY mode
    hide_numbers = true,
    shade_terminals = true,
    direction = 'horizontal', -- Crucial: Changes it from a float to an anchored bottom dock!
    persist_size = true, -- Remembers the 1/3 size adjustments manually made
    start_in_insert = true,
    insert_mappings = true, -- Ensures <C-\> works even while typing in the terminal
    terminal_mappings = true,
  }
end

-- Code Formatter (Conform)
add { source = 'stevearc/conform.nvim' }
local has_conform, conform = pcall(require, 'conform')
if has_conform then
  conform.setup {
    formatters_by_ft = {
      lua = { 'stylua' },
      -- Use jdtls (LSP) to format Java, or specify an external tool like google-java-format
      java = { 'lsp' },
      xml = { 'lsp' },
      -- Go: fix imports, then format (like GoLand's "Optimize imports" + "Reformat")
      go = { 'goimports', 'gofumpt' },
      vue = { 'prettier' },
      typescript = { 'prettier' },
      javascript = { 'prettier' },
      typescriptreact = { 'prettier' },
      javascriptreact = { 'prettier' },
      css = { 'prettier' },
      scss = { 'prettier' },
      html = { 'prettier' },
      json = { 'prettier' },
      yaml = { 'prettier' },
      rust = { 'lsp' },
      python = { 'ruff_organize_imports', 'ruff_format' },
      dockerfile = { 'lsp' },
    },
    -- Format on save for Go only (other languages keep the manual g= behaviour)
    format_on_save = function(bufnr)
      if vim.bo[bufnr].filetype == 'go' then return { timeout_ms = 1000, lsp_format = 'fallback' } end
    end,
  }
end

-- Treesitter (new `main` branch API: install parsers, then start highlighting per filetype)
add {
  source = 'nvim-treesitter/nvim-treesitter',
  hooks = { post_checkout = function() vim.cmd 'TSUpdate' end },
}
local has_ts, ts = pcall(require, 'nvim-treesitter')
if has_ts then
  local ts_langs = {
    'lua',
    'vim',
    'vimdoc',
    'query',
    'markdown',
    'markdown_inline',
    'xml',
    'java',
    'go',
    'gomod',
    'gosum',
    'gowork',
    'vue',
    'typescript',
    'tsx',
    'javascript',
    'css',
    'scss',
    'html',
    'json',
    'python',
    'rust',
    'toml',
    'dockerfile',
    'yaml',
  }
  ts.install(ts_langs) -- Async; skips parsers already installed

  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('UserTreesitter', {}),
    callback = function(ev)
      -- Only start if a parser exists for this filetype
      if pcall(vim.treesitter.start, ev.buf) then vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
    end,
  })
end

-- Markdown rendering inside Neovim
add { source = 'MeanderingProgrammer/render-markdown.nvim' }
local has_render_md, render_md = pcall(require, 'render-markdown')
if has_render_md then render_md.setup {} end

-- Telescope
add {
  source = 'nvim-telescope/telescope.nvim',
  depends = { 'nvim-lua/plenary.nvim' },
}

-- Lazygit Bridge
add { source = 'kdheepak/lazygit.nvim' }

-- JDTLS Rich Extension
add { source = 'mfussenegger/nvim-jdtls' }

--------------------------------------------------------------------------------
-- 9. DEDICATED JAVA WORKSPACE CONFIGURATION (libGDX Optimized)
--------------------------------------------------------------------------------
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'java',
  callback = function()
    local has_jdtls, jdtls = pcall(require, 'jdtls')
    if not has_jdtls then return end

    -- 1. FIXED: Prioritize master build settings files for proper multi-module resolution
    local root_markers = { 'settings.gradle', 'settings.gradle.kts', 'pom.xml', 'build.gradle', '.git' }
    local root_dir = jdtls.setup.find_root(root_markers)
    if root_dir == '' then return end

    -- 2. Define isolated workspace storage paths for the language compiler cache
    local project_name = vim.fn.fnamemodify(root_dir, ':p:h:t')
    local workspace_dir = vim.fn.stdpath 'cache' .. '/jdtls/workspace/' .. project_name

    -- 3. Point directly to Mason's underlying binary wrapper execution path
    local cmd = { os.getenv 'HOME' .. '/.local/share/nvim/mason/bin/jdtls' }

    -- 4. Using pure native capabilities to safely bypass the default_capabilities nil crash
    local capabilities = vim.lsp.protocol.make_client_capabilities()

    -- 5. Launch the compilation engine specifically configured for this project
    jdtls.start_or_attach {
      cmd = cmd,
      root_dir = root_dir,
      capabilities = capabilities,
      data_dir = workspace_dir, -- FIXED: Actually passing the cache directory here!
      settings = {
        java = {
          -- libGDX Upgrades: Auto-fetch framework sources & native binaries
          eclipse = {
            downloadSources = true,
          },
          maven = {
            downloadSources = true,
          },
          configuration = {
            updateBuildConfiguration = 'interactive',
          },
          signatureHelp = { enabled = true },
          contentProvider = { preferred = 'fernflower' },
          completion = {
            favoriteStaticMembers = {
              'org.hamcrest.MatcherAssert.assertThat',
              'org.hamcrest.Matchers.*',
              'org.hamcrest.CoreMatchers.*',
              'org.junit.jupiter.api.Assertions.*',
              'java.util.Objects.requireNonNull',
              'java.util.Objects.requireNonNullElse',
              'org.mockito.Mockito.*',
              -- Added libGDX specific static helpers
              'com.badlogic.gdx.Gdx.*',
              'com.badlogic.gdx.graphics.GL20.*',
            },
            filteredTypes = {
              'com.sun.*',
              'sun.*',
              'org.omg.*',
              'javax.swing.*',
            },
          },
          sources = {
            organizeImports = {
              starThreshold = 9999,
              staticStarThreshold = 9999,
            },
          },
        },
      },
    }
  end,
})

--------------------------------------------------------------------------------
-- 8. KEYMAPS (Custom Mappings & Shortcuts)
--------------------------------------------------------------------------------
local keymap = vim.keymap.set

-- Clear search highlights on pressing <Esc>
keymap('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Global File Saving with Ctrl + S
keymap({ 'n', 'i', 'v' }, '<C-s>', '<cmd>w<CR><Esc>', { desc = 'Save File' })

-- Quick Quit All / Save All Mappings
keymap('n', '<leader>qa', '<cmd>qa<CR>', { desc = 'Quit All' })
keymap('n', '<leader>wa', '<cmd>wa<CR>', { desc = 'Save All Files' })

-- Lazygit Shortcut
keymap('n', '<leader>gg', '<cmd>LazyGit<CR>', { desc = 'Toggle Lazygit' })

-- Git diff and blame (lazygit covers whole-repo diffs)
if has_mini then
  require('mini.git').setup()
  keymap('n', '<leader>gd', function() require('mini.diff').toggle_overlay(0) end, { desc = 'Toggle Inline Diff' })
  keymap('n', '<leader>gB', '<cmd>vertical Git blame -- %<CR>', { desc = 'Blame File' })
end
if has_snacks then keymap('n', '<leader>gb', function() snacks.git.blame_line() end, { desc = 'Blame Line' }) end

-- Mini.trailspace Shortcuts
if has_mini then
  keymap('n', '<leader>tw', function() require('mini.trailspace').trim() end, { desc = 'Trim Trailing Whitespace' })
  keymap('n', '<leader>tl', function() require('mini.trailspace').trim_last_lines() end, { desc = 'Trim Trailing Empty Lines' })
end

-- Mini.completion Keymaps (Super-Tab behavior for popups)
if has_mini then
  vim.g.minipairs_disable = false
  keymap('i', '<S-Tab>', [[pumvisible() ? "\<C-p>" : "\<S-Tab>"]], { expr = true })
end

-- Toggle IntelliJ-Style Minimap
if has_mini then
  keymap('n', '<leader>mc', function() require('mini.map').close() end, { desc = 'Close Minimap' })
  keymap('n', '<leader>mo', function() require('mini.map').open() end, { desc = 'Open Minimap' })
  keymap('n', '<leader>mm', function() require('mini.map').toggle() end, { desc = 'Toggle Minimap' })
end

-- Markdown Rendering
if has_render_md then
  keymap('n', '<leader>mr', '<cmd>RenderMarkdown toggle<CR>', { desc = 'Toggle Markdown Render' })
  keymap('n', '<leader>mv', '<cmd>RenderMarkdown preview<CR>', { desc = 'Markdown Preview (split)' })
end

-- Native LSP Navigation Shortcuts (Only active when an LSP attaches to a file)
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', {}),
  callback = function(ev)
    -- Floating contextual action items
    keymap('n', 'K', vim.lsp.buf.hover, { buffer = ev.buf, desc = 'LSP Hover Docs' })
    keymap('n', 'gd', vim.lsp.buf.definition, { buffer = ev.buf, desc = 'Go to Definition' })
    keymap('n', 'gD', vim.lsp.buf.declaration, { buffer = ev.buf, desc = 'Go to Declaration' })
    keymap('n', 'gi', vim.lsp.buf.implementation, { buffer = ev.buf, desc = 'Go to Implementation' })
    keymap('n', 'gr', vim.lsp.buf.references, { buffer = ev.buf, desc = 'Show References' })

    -- Leader Grouped Actions (Will show cleanly in mini.clue!)
    keymap('n', '<leader>lR', vim.lsp.buf.rename, { buffer = ev.buf, desc = 'Rename Symbol' })
    keymap({ 'n', 'v' }, '<leader>lc', vim.lsp.buf.code_action, { buffer = ev.buf, desc = 'Code Actions' })
    keymap('n', '<leader>ld', vim.diagnostic.open_float, { buffer = ev.buf, desc = 'Line Diagnostics' })

    keymap('n', 'gl', vim.diagnostic.open_float, { buffer = ev.buf, desc = 'Line Diagnostics' })
    keymap('n', 'g=', function()
      if pcall(require, 'conform') then
        require('conform').format { async = true, lsp_fallback = true }
      else
        vim.lsp.buf.format { async = true }
      end
    end, { buffer = ev.buf, desc = 'Format File (Conform)' })

    -- Inline type/parameter hints (GoLand-style), toggle with <leader>lh
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method 'textDocument/inlayHint' then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
      keymap(
        'n',
        '<leader>lh',
        function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = ev.buf }, { bufnr = ev.buf }) end,
        { buffer = ev.buf, desc = 'Toggle Inlay Hints' }
      )
    end
  end,
})

-- Go: run / test / tidy in the bottom ToggleTerm dock
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'go',
  group = vim.api.nvim_create_augroup('UserGo', {}),
  callback = function(ev)
    local term = function(cmd)
      return function() vim.cmd('TermExec cmd="' .. cmd .. '"') end
    end
    keymap('n', '<leader>lr', term 'go run .', { buffer = ev.buf, desc = 'Go Run' })
    keymap('n', '<leader>lt', term 'go test ./...', { buffer = ev.buf, desc = 'Go Test All' })
    keymap('n', '<leader>lb', term 'go build ./...', { buffer = ev.buf, desc = 'Go Build' })
    keymap('n', '<leader>lm', term 'go mod tidy', { buffer = ev.buf, desc = 'Go Mod Tidy' })
  end,
})

-- Python: pick env / run current file with the picked interpreter
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'python',
  group = vim.api.nvim_create_augroup('UserPython', {}),
  callback = function(ev)
    keymap('n', '<leader>lv', '<cmd>VenvSelect<CR>', { buffer = ev.buf, desc = 'Select venv / conda env' })
    keymap('n', '<leader>lr', function()
      vim.cmd 'silent! update'
      local ok, venv = pcall(require, 'venv-selector')
      local python = ok and venv.python() or 'python3'
      require('toggleterm').exec(vim.fn.shellescape(python) .. ' ' .. vim.fn.shellescape(vim.api.nvim_buf_get_name(ev.buf)))
    end, { buffer = ev.buf, desc = 'Python Run File' })
  end,
})

-- Mini.files Toggle
if has_mini then
  local toggle_mini_files = function()
    if not require('mini.files').close() then
      local current_buf_name = vim.api.nvim_buf_get_name(0)
      local target_path = current_buf_name

      -- If we are on the dashboard or a blank buffer, open the current workspace directory instead
      if current_buf_name == '' or current_buf_name:match '^ministarter:' then
        target_path = vim.uv.cwd() -- Or use vim.loop.cwd() if on an older neovim version
      end

      require('mini.files').open(target_path)
    end
  end
  keymap('n', '<leader>e', toggle_mini_files, { desc = 'Toggle File Explorer (Mini)' })
end

-- Telescope Keymaps
local has_tele, builtin = pcall(require, 'telescope.builtin')
if has_tele then
  keymap('n', '<leader>ff', builtin.find_files, { desc = 'Find Files' })
  keymap('n', '<leader>fg', builtin.live_grep, { desc = 'Live Grep' })
  keymap('n', '<leader>fb', builtin.buffers, { desc = 'Find Buffers' })
end

-- Quick window navigation
keymap('n', '<C-h>', '<C-w>h', { desc = 'Go to Left Window' })
keymap('n', '<C-j>', '<C-w>j', { desc = 'Go to Bottom Window' })
keymap('n', '<C-k>', '<C-w>k', { desc = 'Go to Top Window' })
keymap('n', '<C-l>', '<C-w>l', { desc = 'Go to Right Window' })

--------------------------------------------------------------------------------
-- Folke/Sidekick Mappings
--------------------------------------------------------------------------------
if has_sidekick then
  -- One Tab for everything: completion menu, snippet field, Copilot text, next edit, plain Tab
  keymap('i', '<Tab>', function()
    if vim.fn.pumvisible() == 1 then
      -- Nothing highlighted yet: take the first item
      return vim.keycode(vim.fn.complete_info({ 'selected' }).selected == -1 and '<C-n><C-y>' or '<C-y>')
    end
    if vim.snippet.active { direction = 1 } then return vim.keycode '<Cmd>lua vim.snippet.jump(1)<CR>' end
    local ok, suggestion = pcall(vim.fn['copilot#GetDisplayedSuggestion'])
    if ok and suggestion.text ~= '' then return vim.fn['copilot#Accept'] '' end
    if require('sidekick').nes_jump_or_apply() then return '' end
    return vim.keycode '<Tab>'
  end, { expr = true, replace_keycodes = false, desc = 'Accept completion / suggestion' })

  -- Focus CLI Frame
  keymap({ 'n', 't', 'i', 'x' }, '<c-.>', function() require('sidekick.cli').focus() end, { desc = 'Sidekick Focus' })

  -- Toggle sidekick frame using the leader namespace you specified
  keymap('n', '<leader>aa', function() require('sidekick.cli').toggle() end, { desc = 'Sidekick Toggle CLI' })
  keymap('n', '<leader>as', function() require('sidekick.cli').select() end, { desc = 'Select CLI' })
  keymap('n', '<leader>ad', function() require('sidekick.cli').close() end, { desc = 'Detach a CLI Session' })

  -- Context Payload Dispatch Commands
  keymap({ 'x', 'n' }, '<leader>at', function() require('sidekick.cli').send { msg = '{this}' } end, { desc = 'Send This' })
  keymap('n', '<leader>af', function() require('sidekick.cli').send { msg = '{file}' } end, { desc = 'Send File' })
  keymap('x', '<leader>av', function() require('sidekick.cli').send { msg = '{selection}' } end, { desc = 'Send Visual Selection' })
  keymap({ 'n', 'x' }, '<leader>ap', function() require('sidekick.cli').prompt() end, { desc = 'Sidekick Select Prompt' })

  -- Copilot CLI toggle explicitly
  keymap('n', '<leader>ac', function() require('sidekick.cli').toggle { name = 'copilot', focus = true } end, { desc = 'Sidekick Toggle Copilot' })
end

--------------------------------------------------------------------------------
-- OpenCode: mentions, buffer reload, edit quickfix, status (terminal via Sidekick)
--------------------------------------------------------------------------------
add { source = 'nickjvandyke/opencode.nvim' }
local has_opencode, opencode = pcall(require, 'opencode')
if has_opencode then
  if has_sidekick then
    keymap('n', '<leader>oo', function() require('sidekick.cli').toggle { name = 'opencode', focus = true } end, { desc = 'Toggle OpenCode' })
  end
  -- Mentions are read from disk, so save first
  keymap('x', '<leader>om', '<Cmd>silent! update<CR><Cmd>lua vim.api.nvim_feedkeys(require("opencode").operator(), "n", false)<CR>', { desc = 'Mention selection' })
  keymap('n', '<leader>om', function()
    vim.cmd 'silent! update'
    vim.api.nvim_feedkeys(opencode.operator(), 'ni', false)
  end, { desc = 'Mention motion' })
  keymap('n', '<leader>of', function()
    vim.cmd 'silent! update'
    opencode.mention(vim.api.nvim_buf_get_name(0))
  end, { desc = 'Mention file' })

  -- Status icon in mini.statusline
  if has_mini then
    local statusline = require 'mini.statusline'
    local fileinfo = statusline.section_fileinfo
    statusline.section_fileinfo = function(args) return opencode.statusline() .. ' ' .. fileinfo(args) end
    vim.api.nvim_create_autocmd('User', { pattern = 'OpencodeEvent:*', command = 'redrawstatus' })
  end
end

-- GODOT PROJECT DETECTION & SERVER MANAGEMENT
-- paths to check for project.godot file
local paths_to_check = { '/', '/../' }
local is_godot_project = false
local godot_project_path = ''
local cwd = vim.fn.getcwd()

-- iterate over paths and check
for key, value in pairs(paths_to_check) do
  if vim.uv.fs_stat(cwd .. value .. 'project.godot') then
    is_godot_project = true
    godot_project_path = cwd .. value
    break
  end
end

-- check if server is already running in godot project path
local is_server_running = vim.uv.fs_stat(godot_project_path .. '/server.pipe')
-- start server, if not already running
if is_godot_project and not is_server_running then vim.fn.serverstart(godot_project_path .. '/server.pipe') end
