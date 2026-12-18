-- ~/.config/nvim/init.lua
-- Tokyo Night colorscheme + full mouse support + smear cursor + Python IDE.

-- ── Options ────────────────────────────────────────────────
vim.g.mapleader = " "

local o = vim.opt
o.termguicolors  = true          -- true colour (needed for tokyonight)
o.number         = true
o.relativenumber = false
o.cursorline     = true
o.signcolumn     = "yes"
o.scrolloff      = 6
o.splitright     = true
o.splitbelow     = true
o.ignorecase     = true
o.smartcase      = true
o.undofile       = true

-- Mouse: click to move the cursor, drag to select (visual mode),
-- scroll wheel to scroll, click/drag split borders to resize,
-- click tabs, and right-click for the context menu.
o.mouse          = "a"
o.mousescroll    = "ver:3,hor:6"
o.mousemodel     = "popup_setpos" -- right-click moves cursor, then shows menu
o.mousemoveevent = true

-- Use the system clipboard, so mouse-selected text can be yanked to it
-- (needs xclip, which you already use for polybar)
o.clipboard      = "unnamedplus"

-- ── Plugin manager (lazy.nvim, installs itself) ───────────
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "night",            -- night | storm | moon | day
      styles = {
        comments = { italic = true },
        keywords = { italic = false },
      },
      -- Match the tokyo-fjord terminal background so nvim blends in
      on_colors = function(c)
        c.bg = "#0b0f16"
      end,
    },
    config = function(_, opts)
      -- veil: glass themes (those with their own picom.conf) blur the wallpaper
      -- behind the terminal, so let it show through nvim too.
      local function glass()
        return vim.uv.fs_stat(vim.fn.expand("~/.config/rice/current/picom.conf")) ~= nil
      end
      local function apply()
        opts.transparent = glass()
        opts.styles.sidebars = opts.transparent and "transparent" or "dark"
        opts.styles.floats = opts.transparent and "transparent" or "dark"
        require("tokyonight").setup(opts)
        vim.cmd.colorscheme("tokyonight")
      end
      apply()
      -- follow theme switches made while nvim is open
      vim.api.nvim_create_autocmd("FocusGained", {
        callback = function()
          if glass() ~= opts.transparent then apply() end
        end,
      })
    end,
  },
  {
    -- animated "smear" trail when the cursor jumps (works in Alacritty:
    -- it's drawn with characters, no terminal support needed)
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    opts = {
      cursor_color = "#78b2f8",                -- i3 / tokyo-fjord accent
      smear_between_buffers = true,
      smear_between_neighbor_lines = true,
      smear_insert_mode = true,
      legacy_computing_symbols_support = false, -- Hack Nerd Font lacks those glyphs
      -- snappy but visible; raise stiffness for a shorter trail
      stiffness = 0.8,
      trailing_stiffness = 0.5,
      distance_stop_animating = 0.5,
    },
  },

  -- ── Python support ──────────────────────────────────────
  {
    -- installs language servers / tools into ~/.local/share/nvim/mason
    "williamboman/mason.nvim",
    lazy = false,
    opts = {},
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    lazy = false,
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = {
        "basedpyright",     -- types, hover, go-to-definition, completion
        "ruff",             -- linting, formatting, import sorting
        "debugpy",          -- debugger
        "tree-sitter-cli",  -- compiles treesitter parsers
      },
    },
  },
  {
    -- server definitions (lsp/*.lua) for nvim's built-in vim.lsp
    "neovim/nvim-lspconfig",
    lazy = false,
    dependencies = { "williamboman/mason.nvim", "saghen/blink.cmp" },
    config = function()
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      vim.lsp.config("basedpyright", {
        settings = {
          basedpyright = {
            disableOrganizeImports = true, -- ruff does that
            analysis = {
              typeCheckingMode = "standard", -- off | basic | standard | strict | all
              autoImportCompletions = true,
              diagnosticMode = "openFilesOnly",
              inlayHints = { callArgumentNames = true, variableTypes = true },
            },
          },
        },
        -- use the project's .venv / venv automatically
        on_init = function(client)
          local root = client.config.root_dir
          if not root then return end
          for _, d in ipairs({ ".venv", "venv", "env", ".env" }) do
            local py = root .. "/" .. d .. "/bin/python"
            if vim.uv.fs_stat(py) then
              client.config.settings.python = { pythonPath = py }
              client:notify("workspace/didChangeConfiguration",
                { settings = client.config.settings })
              return
            end
          end
        end,
      })

      vim.lsp.config("ruff", {
        on_attach = function(client)
          client.server_capabilities.hoverProvider = false -- leave hover to pyright
        end,
      })

      vim.lsp.enable({ "basedpyright", "ruff" })

      vim.diagnostic.config({
        virtual_text = { prefix = "●", spacing = 2 },
        severity_sort = true,
        float = { border = "rounded", source = true },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "",
            [vim.diagnostic.severity.WARN]  = "",
            [vim.diagnostic.severity.INFO]  = "",
            [vim.diagnostic.severity.HINT]  = "󰌵",
          },
        },
      })

      -- Built-in defaults already give: K hover, grn rename, gra code action,
      -- grr references, gri implementation, gO symbols, [d / ]d diagnostics.
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
          end
          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("gy", vim.lsp.buf.type_definition, "Go to type definition")
          map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("<leader>e", vim.diagnostic.open_float, "Line diagnostics")
          map("<leader>q", vim.diagnostic.setloclist, "Diagnostics list")
          map("<leader>ih", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }),
              { bufnr = ev.buf })
          end, "Toggle inlay hints")
        end,
      })
    end,
  },
  {
    -- completion menu (LSP, paths, snippets, buffer words)
    "saghen/blink.cmp",
    version = "1.*",
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
      keymap = {
        preset = "default",       -- <C-y> accept, <C-n>/<C-p> move, <C-space> open
        ["<Tab>"]   = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
        ["<CR>"]    = { "accept", "fallback" },
      },
      completion = {
        list = { selection = { preselect = false, auto_insert = true } },
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        menu = { border = "rounded" },
      },
      signature = { enabled = true },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
      fuzzy = { implementation = "prefer_rust_with_warning" },
    },
  },
  {
    -- syntax highlighting + indentation (main branch = nvim 0.12 rewrite)
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "python", "toml", "yaml", "json", "bash", "regex", "requirements",
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(ev)
          if pcall(vim.treesitter.start, ev.buf) then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
  {
    -- format on save with ruff (fix + sort imports + format)
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
      { "<leader>f", function() require("conform").format({ async = true }) end, desc = "Format" },
    },
    opts = {
      formatters_by_ft = {
        python = { "ruff_fix", "ruff_organize_imports", "ruff_format" },
      },
      format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
    },
  },
  {
    -- debugger
    "mfussenegger/nvim-dap",
    dependencies = {
      "mfussenegger/nvim-dap-python",
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text",
    },
    keys = {
      { "<F5>",       function() require("dap").continue() end,          desc = "Debug: start/continue" },
      { "<F10>",      function() require("dap").step_over() end,         desc = "Debug: step over" },
      { "<F11>",      function() require("dap").step_into() end,         desc = "Debug: step into" },
      { "<F12>",      function() require("dap").step_out() end,          desc = "Debug: step out" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      { "<leader>dB", function()
          require("dap").set_breakpoint(vim.fn.input("Condition: "))
        end, desc = "Conditional breakpoint" },
      { "<leader>du", function() require("dapui").toggle() end,          desc = "Toggle debug UI" },
      { "<leader>dt", function() require("dap-python").test_method() end, desc = "Debug test method" },
      { "<leader>dq", function() require("dap").terminate() end,         desc = "Stop debugging" },
    },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      require("dap-python").setup(
        vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python")
      require("dap-python").test_runner = "pytest"
      dapui.setup()
      require("nvim-dap-virtual-text").setup({})
      dap.listeners.after.event_initialized.dapui = function() dapui.open() end
      dap.listeners.before.event_terminated.dapui = function() dapui.close() end
      dap.listeners.before.event_exited.dapui = function() dapui.close() end
      vim.fn.sign_define("DapBreakpoint", { text = "", texthl = "DiagnosticError" })
      vim.fn.sign_define("DapStopped", { text = "", texthl = "DiagnosticWarn", linehl = "Visual" })
    end,
  },
}, {
  install = { colorscheme = { "tokyonight" } },
  rocks = { enabled = false },     -- no plugins need luarocks; silences checkhealth
  -- lazy.nvim resets runtimepath; Debian ships nvim's tree-sitter parsers
  -- (markdown, lua, c, vim, vimdoc, query) in /usr/lib/nvim, so keep it.
  performance = { rtp = { paths = { "/usr/lib/nvim" } } },
  change_detection = { notify = false },
})

-- ── Run the current Python file (<leader>r) ───────────────
-- Uses ./.venv or ./venv python when present, otherwise python3.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function(ev)
    vim.keymap.set("n", "<leader>r", function()
      vim.cmd.write()
      local py = "python3"
      for _, d in ipairs({ ".venv", "venv" }) do
        local cand = vim.fn.getcwd() .. "/" .. d .. "/bin/python"
        if vim.uv.fs_stat(cand) then py = cand break end
      end
      vim.cmd("botright 12split | terminal " .. py .. " " .. vim.fn.shellescape(vim.api.nvim_buf_get_name(ev.buf)))
      vim.cmd.startinsert()
    end, { buffer = ev.buf, desc = "Run Python file" })
  end,
})
