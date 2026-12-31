-- ~/.config/nvim/init.lua
--
-- Layout matches typecraft's "Neovim for Newbs": every plugin gets its own
-- file in lua/plugins/ and lazy imports the whole folder. When a video says
-- "create lua/plugins/telescope.lua", create it — nothing else to wire up.

-- ── options ──────────────────────────────────────────────────────────────
-- (vim.opt.x = y is the lua form of :set x=y)
vim.opt.number = true            -- line numbers
vim.opt.relativenumber = true    -- ...counted from the cursor, so 5k / 12j are easy
vim.opt.cursorline = true        -- highlight the line you're on
vim.opt.signcolumn = "yes"       -- keep the left gutter open; stops text jumping
vim.opt.wrap = false             -- don't wrap long lines
vim.opt.scrolloff = 8            -- keep 8 lines visible above/below the cursor
vim.opt.termguicolors = true     -- 24-bit colour

vim.opt.tabstop = 4                  -- a tab looks 4 wide
vim.opt.shiftwidth = 4               -- and indents by 4
vim.opt.expandtab = false            -- insert real tabs, not spaces
vim.opt.smartindent = true
vim.opt.autoindent = true

vim.opt.ignorecase = true        -- searching is case-insensitive
vim.opt.smartcase = true         -- ...unless you type a capital
vim.opt.incsearch = true         -- jump to matches as you type
vim.opt.hlsearch = true          -- keep matches highlighted (<Esc> clears, below)

vim.opt.splitright = true        -- new vertical splits open to the right
vim.opt.splitbelow = true        -- new horizontal splits open below
vim.opt.mouse = "a"              -- the mouse works, for while you're learning
vim.opt.clipboard = "unnamedplus" -- yank goes to the system clipboard
vim.opt.undofile = true          -- undo survives closing the file
vim.opt.updatetime = 250         -- faster gutter/diagnostic updates
vim.opt.timeoutlen = 400         -- how long to wait mid-keybind (which-key pops up after this)

-- ── leader ───────────────────────────────────────────────────────────────
-- Must be set before lazy loads, or plugin keymaps bind to the wrong key.
-- <leader> is the spacebar: press it and which-key shows what's available.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- ── a few keymaps of your own ────────────────────────────────────────────
local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "clear search highlight" })
map("n", "<leader>w", "<cmd>write<CR>", { desc = "write file" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "quit window" })
map("n", "<leader>Q", "<cmd>qa!<CR>", { desc = "quit everything, no saving" })
map("n", "<leader>i", function() vim.cmd("normal! gg=G") end, { desc = "indent whole file" })
-- move the current line / the visual selection up and down
map("n", "<A-j>", ":m .+1<CR>==", { desc = "move line down" })
map("n", "<A-k>", ":m .-2<CR>==", { desc = "move line up" })
map("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "move selection down" })
map("v", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "move selection up" })

-- move between splits with ctrl+hjkl instead of ctrl+w then hjkl
map("n", "<C-h>", "<C-w>h", { desc = "window left" })
map("n", "<C-j>", "<C-w>j", { desc = "window down" })
map("n", "<C-k>", "<C-w>k", { desc = "window up" })
map("n", "<C-l>", "<C-w>l", { desc = "window right" })

-- keep the cursor put when joining lines, and centre the screen when jumping
map("n", "J", "mzJ`z", { desc = "join line, cursor stays" })
map("n", "<C-d>", "<C-d>zz", { desc = "half page down, centred" })
map("n", "<C-u>", "<C-u>zz", { desc = "half page up, centred" })
map("n", "n", "nzzzv", { desc = "next match, centred" })
map("n", "N", "Nzzzv", { desc = "previous match, centred" })

-- move the selected lines up/down in visual mode
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "move selection up" })

-- stay in indent mode when shifting a selection
map("v", "<", "<gv", { desc = "outdent, keep selection" })
map("v", ">", ">gv", { desc = "indent, keep selection" })

-- ── lazy.nvim ────────────────────────────────────────────────────────────
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins" },   -- every file in lua/plugins/ is loaded from here
  },
  install = { colorscheme = { "habamax" } },
  checker = { enabled = true, notify = false },  -- check for updates, quietly
  change_detection = { notify = false },
})
