local opt = vim.opt

-- Line numbers
opt.number = true
opt.relativenumber = true

-- Tabs
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true

-- Prettier default configuration
vim.env.PRETTIERD_DEFAULT_CONFIG = vim.fn.stdpath("config") .. "/.prettierrc.json"

-- Disable autoformat-on-save by default
vim.g.disable_autoformat = true

-- Lualine already displays the current mode
opt.showmode = false

-- Indentations
opt.smartindent = true
opt.breakindent = true

opt.wrap = true
opt.linebreak = true
opt.showbreak = "↪ "

-- show preview as you type the commands
opt.inccommand = "split"

-- Show which line your cursor is on
opt.cursorline = true

-- cursor shape
opt.guicursor = "n-v-c:block-blinkon0,i:block-blinkwait700-blinkon250-blinkoff400"

-- Keep the cursor constrained to actual text (disable virtual editing)
opt.virtualedit = ""

-- Enable mouse support
opt.mouse = "a"
opt.mousescroll = { "ver:1", "hor:1" }

-- Clipboard integration
vim.schedule(function()
	opt.clipboard = "unnamedplus"
end)

-- Search behavior
opt.ignorecase = true
opt.smartcase = true

-- Better splitting
opt.splitright = true
opt.splitbelow = true

-- Do not keep a cursor offset while scrolling
opt.scrolloff = 0

-- Scroll six lines with <C-d> and <C-u>
opt.scroll = 6

-- Persistent undo
opt.undofile = true

-- Faster updates
opt.updatetime = 250
opt.timeoutlen = 300

-- Show invisible characters
opt.list = true
opt.listchars = { tab = "│ ", trail = "·", nbsp = "␣" }

-- Disable swap files
opt.swapfile = false
opt.backup = false

-- signcolumn for gutter marks
opt.signcolumn = "yes"

vim.g.have_nerd_font = true

-- see :help confirm
opt.confirm = true

-- Compose needs its own filetype so yamlls cannot compete with the compose LSP.
vim.filetype.add({
	pattern = {
		[".*/docker%-compose%.ya?ml"] = "yaml.docker-compose",
		[".*/compose%.ya?ml"] = "yaml.docker-compose",
	},
})
