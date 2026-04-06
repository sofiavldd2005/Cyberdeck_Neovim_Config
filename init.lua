-- ~~~~~~~~~~~~~~ BASIC SETTINGS ~~~~~~~~~~~~~~
local opt = vim.opt

opt.number = true -- Show line numbers
opt.relativenumber = true -- Relative numbers help with jumping
opt.mouse = "a" -- Enable mouse support
opt.ignorecase = true -- Case insensitive searching
opt.smartcase = true -- ... unless uppercase is used
opt.tabstop = 4 -- 1 tab = 4 spaces
opt.shiftwidth = 4
opt.termguicolors = true -- True color support
opt.updatetime = 250 -- Faster completion/hover response

-- ~~~~~~~~~~~~~~ KEYMAPS ~~~~~~~~~~~~~~
vim.g.mapleader = " "
local keymap = vim.keymap.set

keymap("n", "<leader>e", vim.cmd.Ex) -- Open built-in file explorer
keymap("n", "<Esc>", ":nohlsearch<CR>", { desc = "Clear search highlights" })

-- ~~~~~~~~~~~~~~ PLUGIN BOOTSTRAP (Lazy.nvim) ~~~~~~~~~~~~~~
-- Lazy is fast and handles resource management well
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

-- ~~~~~~~~~~~~~~ PLUGIN LIST ~~~~~~~~~~~~~~
require("lazy").setup({
	-- A fast, lightweight theme (or use default for zero overhead)
	{
		"ellisonleao/gruvbox.nvim",
		priority = 1000,
		config = function()
			vim.cmd([[colorscheme gruvbox]])
		end,
		-- Rust: The official rust-analyzer integration
		{
			"mrcjkb/rustaceanvim",
			version = "^4", -- Recommended for Neovim 0.9+
			ft = { "rust" },
		},

		-- C/C++: Clangd is the gold standard here
		-- (No extra plugin needed, it uses nvim-lspconfig)

		-- Assembly: Highlighting for x86 and ARM
		{ "shirabia/vim-syntax-x86-objdump-d" },
	},

	-- Essential: Treesitter for better syntax highlighting
	{ "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },

	-- Essential: LSP Support (Native)
	{ "neovim/nvim-lspconfig" },

	-- Lightweight Completion
	{ "hrsh7th/nvim-cmp", dependencies = { "hrsh7th/cmp-nvim-lsp", "L3MON4D3/LuaSnip" } },
})

-- ~~~~~~~~~~~~~~ LSP CONFIGURATION ~~~~~~~~~~~~~~
local lspconfig = require("lspconfig")
-- Example: Pyright for Python (ensure 'pyright' is installed on the Pi)
lspconfig.pyright.setup({})

-- C/C++: Use clangd
-- Install on Pi via: sudo apt install clangd
lspconfig.clangd.setup({})

-- Assembly:
-- There isn't a widely used LSP for ASM, but you can use 'asm-lsp'
-- if you want completions. Otherwise, syntax highlighting is usually enough.
lspconfig.asm_lsp.setup({})

-- Disable certain features for large files
vim.api.nvim_create_autocmd("BufReadPre", {
	pattern = "*",
	callback = function()
		local size = vim.fn.getfsize(vim.fn.expand("%:p"))
		if size > 100000 then -- If file is > 100KB
			vim.opt_local.syntax = "off"
			vim.opt_local.undofile = false
		end
	end,
})
