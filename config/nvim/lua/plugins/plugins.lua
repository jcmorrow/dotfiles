-- turbopuffer-style splash box with a random CS quote inside.
local function build_splash()
  -- Edsger W. Dijkstra
  local quotes = {
    "Simplicity is prerequisite for reliability.",
    "The art of programming is the art of organizing complexity.",
    "The competent programmer is fully aware of the strictly limited size of his own skull.",
    "Elegance is not a dispensable luxury but a quality that decides between success and failure.",
    "Simplicity is a great virtue but it requires hard work to achieve it and education to appreciate it. And to make matters worse: complexity sells better.",
    "Computer science is no more about computers than astronomy is about telescopes.",
    "Perfecting oneself is as much unlearning as it is learning.",
    "If debugging is the process of removing software bugs, then programming must be the process of putting them in.",
    "The purpose of abstracting is not to be vague, but to create a new semantic level in which one can be absolutely precise.",
    "Prolonged contact with the computer turns mathematicians into clerks and vice versa.",
  }

  -- hrtime (nanoseconds) so quotes still vary across rapid restarts
  math.randomseed(vim.loop.hrtime())
  -- ASCII hyphen (not an em-dash) so widths are deterministic across terminals
  local quote, author = quotes[math.random(#quotes)], "- Edsger Dijkstra"

  local text_w = 52 -- usable width for text between the side padding

  -- word-wrap the quote to text_w
  local lines = {}
  local line = ""
  for word in quote:gmatch("%S+") do
    if #line == 0 then
      line = word
    elseif #line + 1 + #word <= text_w then
      line = line .. " " .. word
    else
      table.insert(lines, line)
      line = word
    end
  end
  if #line > 0 then
    table.insert(lines, line)
  end

  local inner = text_w + 2 -- one space of padding on each side of the box
  -- box-drawing chars are multi-byte, so measure display width, not byte length
  local dw = vim.fn.strdisplaywidth
  local function center(s)
    local pad = inner - dw(s)
    local left = math.floor(pad / 2)
    return string.rep(" ", left) .. s .. string.rep(" ", pad - left)
  end
  local function rjust(s)
    -- right-align within the inner width, keeping a trailing space of padding
    return string.rep(" ", inner - dw(s) - 1) .. s .. " "
  end

  local out = {}
  -- trailing space keeps this row the same display width as the shadowed rows
  -- below it, so snacks centers every line with the same indent (no off-by-one)
  table.insert(out, "╔" .. string.rep("═", inner) .. "╗ ")
  table.insert(out, "║" .. string.rep(" ", inner) .. "║░")
  for _, l in ipairs(lines) do
    table.insert(out, "║" .. center(l) .. "║░")
  end
  table.insert(out, "║" .. string.rep(" ", inner) .. "║░")
  -- right-align the author
  table.insert(out, "║" .. rjust(author) .. "║░")
  table.insert(out, "╚" .. string.rep("═", inner) .. "╝░")
  table.insert(out, " " .. string.rep("░", inner + 2))

  return table.concat(out, "\n")
end

return {
  { "nvim-tree/nvim-web-devicons" },
  {
    "rose-pine/neovim",
    name = "rose-pine",
    lazy = false,
    priority = 1000,
  },
  { "towolf/vim-helm" },
  {
    -- The `main` branch: it only installs parsers. Highlighting comes from
    -- Neovim itself, started per buffer below.
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "c",
        "lua",
        "vim",
        "vimdoc",
        "query",
        "javascript",
        "typescript",
        "ruby",
        "html",
        "markdown",
        "markdown_inline",
        "bash",
        "json",
        "yaml",
        "toml",
        "css",
        "python",
        "regex",
      })

      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          local max_filesize = 100 * 1024
          local ok, stats =
            pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(args.buf))
          if ok and stats and stats.size > max_filesize then
            return
          end
          -- Fails quietly when there is no parser for this filetype.
          pcall(vim.treesitter.start, args.buf)
        end,
      })

      vim.filetype.add({
        extension = { mdx = "markdown" },
      })
    end,
  },
  { "mbbill/undotree" },
  { "tpope/vim-fugitive" },
  { "tpope/vim-rhubarb" },
  { "tpope/vim-commentary" },
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-k>"] = cmp.mapping.select_prev_item(),
          ["<C-j>"] = cmp.mapping.select_next_item(),
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<CR>"] = cmp.mapping.confirm({ select = false }), -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },
  { "neovim/nvim-lspconfig" },
  {
    "stevearc/conform.nvim",
    opts = {},
  },
  { "bakpakin/janet.vim" },
  { "mason-org/mason.nvim", opts = {} },
  { "folke/trouble.nvim", opts = {} },
  { "folke/which-key.nvim" },
  { "MeanderingProgrammer/render-markdown.nvim" },
  { "nvim-lualine/lualine.nvim" },
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      bigfile = { enabled = true },
      dashboard = {
        preset = {
          pick = nil,
          ---@type snacks.dashboard.Item[]
          keys = {
            {
              icon = " ",
              key = "f",
              desc = "Find File",
              action = ":lua Snacks.dashboard.pick('files')",
            },
            {
              icon = " ",
              key = "p",
              desc = "Open Project",
              action = ":lua Snacks.picker.projects()",
            },
            {
              icon = " ",
              key = "n",
              desc = "New File",
              action = ":ene | startinsert",
            },
            {
              icon = " ",
              key = "/",
              desc = "Find Text",
              action = ":lua Snacks.dashboard.pick('live_grep')",
            },
            {
              icon = " ",
              key = "r",
              desc = "Recent Files",
              action = ":lua Snacks.dashboard.pick('oldfiles')",
            },
            {
              icon = " ",
              key = "c",
              desc = "Config",
              action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})",
            },
            {
              icon = " ",
              key = "s",
              desc = "Restore Session",
              section = "session",
            },
            {
              icon = "󰒲 ",
              key = "l",
              desc = "Lazy",
              action = ":Lazy",
              enabled = package.loaded.lazy ~= nil,
            },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
          header = build_splash(),
        },
        sections = {
          { section = "header" },
          {
            section = "keys",
            indent = 1,
            padding = 1,
          },
          {
            section = "recent_files",
            icon = " ",
            title = "Recent Files",
            indent = 3,
            padding = 2,
          },
          { section = "startup" },
        },
      },
      explorer = { enabled = true },
      indent = { enabled = true },
      input = { enabled = true },
      notifier = {
        enabled = true,
        timeout = 1000,
      },
      picker = { enabled = true },
      quickfile = { enabled = true },
      scope = { enabled = true },
      scroll = { enabled = false },
      statuscolumn = { enabled = true },
      words = { enabled = true },
    },
    keys = {
      -- Top pickers
      {
        "<leader>f",
        function()
          Snacks.picker.smart()
        end,
        desc = "Smart Find Files",
      },
      {
        "<leader>,",
        function()
          Snacks.picker.buffers()
        end,
        desc = "Buffers",
      },
      {
        "<leader>/",
        function()
          Snacks.picker.grep()
        end,
        desc = "Grep",
      },
      {
        "<leader>:",
        function()
          Snacks.picker.command_history()
        end,
        desc = "Command History",
      },
      {
        "<leader>n",
        function()
          Snacks.picker.notifications()
        end,
        desc = "Notification History",
      },
      {
        "<leader>z",
        function()
          Snacks.zen()
        end,
        desc = "Toggle Zen Mode",
      },
    },
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        callback = function()
          -- Setup some globals for debugging (lazy-loaded)
          _G.dd = function(...)
            Snacks.debug.inspect(...)
          end
          _G.bt = function()
            Snacks.debug.backtrace()
          end

          -- Override print to use snacks for `:=` command
          if vim.fn.has("nvim-0.11") == 1 then
            vim._print = function(_, ...)
              dd(...)
            end
          else
            vim.print = _G.dd
          end

          -- Create some toggle mappings
          Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
          Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
          Snacks.toggle
            .option("relativenumber", { name = "Relative Number" })
            :map("<leader>uL")
          Snacks.toggle.diagnostics():map("<leader>ud")
          Snacks.toggle.line_number():map("<leader>ul")
          Snacks.toggle
            .option("conceallevel", {
              off = 0,
              on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2,
            })
            :map("<leader>uc")
          Snacks.toggle.treesitter():map("<leader>uT")
          Snacks.toggle
            .option(
              "background",
              { off = "light", on = "dark", name = "Dark Background" }
            )
            :map("<leader>ub")
          Snacks.toggle.inlay_hints():map("<leader>uh")
          Snacks.toggle.indent():map("<leader>ug")
          Snacks.toggle.dim():map("<leader>uD")
        end,
      })
    end,
  },
  {
    "christoomey/vim-tmux-navigator",
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
      "TmuxNavigatorProcessList",
    },
    keys = {
      { "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
      { "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
      { "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
      { "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
      { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
    },
  },
}
