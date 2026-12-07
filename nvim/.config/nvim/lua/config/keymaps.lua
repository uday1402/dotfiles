local map = vim.keymap.set

local opts = { silent = true }

local function motion_and_center(keys)
	local count = vim.v.count > 0 and tostring(vim.v.count) or ""
	local winid = vim.api.nvim_get_current_win()

	vim.cmd.normal({ args = { count .. keys }, bang = true })

	local center = function()
		if vim.api.nvim_win_is_valid(winid) then
			vim.api.nvim_win_call(winid, function()
				vim.cmd.normal({ args = { "zz" }, bang = true })
			end)
		end
	end

	local animate = rawget(_G, "MiniAnimate")
	if animate then
		animate.execute_after("scroll", center)
	else
		center()
	end
end

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<cr>", opts)

-- Better window navigation
map("n", "<C-h>", "<C-w>h", opts)
map("n", "<C-j>", "<C-w>j", opts)
map("n", "<C-k>", "<C-w>k", opts)
map("n", "<C-l>", "<C-w>l", opts)

-- Move through wrapped lines normally
map("n", "j", "gj", opts)
map("n", "k", "gk", opts)

-- Exit Insert Mode using "jk"
map("i", "jk", "<Esc>", { silent = true, desc = "Exit insert mode", nowait = true })

-- Exit Terminal mode with "jk"
map("t", "jk", [[<C-\><C-n>]], { silent = true, desc = "Exit terminal mode" })

-- the below config allows for the use of keymaps such as dL, yL, cL etc
map({ "n", "v", "o", "x" }, "L", "$")
map({ "n", "v", "o", "x" }, "H", "^")
-- Use the "D" key to delete to the end of the current line

-- commands for autocentering the cursor after jumps
local ctrl_d = vim.keycode("<C-d>")
local ctrl_u = vim.keycode("<C-u>")

map("n", "<C-d>", function()
	motion_and_center(ctrl_d)
end)
map("n", "<C-u>", function()
	motion_and_center(ctrl_u)
end)

map("n", "G", function()
	motion_and_center("G")
end)
map("n", "gg", function()
	motion_and_center("gg")
end)

-- Split horizontally and vertically using <leader> key
map("n", "<leader>w", vim.cmd.write, { desc = "Save file" })
map("n", "<leader>wq", vim.cmd.wq, { desc = "Save and quit" })
map("n", "<leader>q", vim.cmd.quit, { desc = "Quit" })

map("n", "<leader>sh", "<cmd>split<CR>", { desc = "Split horizontally" })
map("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Split vertically" })
map("n", "<leader>sx", "<cmd>wq<CR>", { desc = "Close Pane" })

local zoom_restore_by_tab = {}

map("n", "<leader>sz", function()
	local tabpage = vim.api.nvim_get_current_tabpage()
	local restore = zoom_restore_by_tab[tabpage]

	if restore then
		vim.cmd(restore)
		zoom_restore_by_tab[tabpage] = nil
		return
	end

	zoom_restore_by_tab[tabpage] = vim.fn.winrestcmd()
	vim.cmd("resize")
	vim.cmd("vertical resize")
end, { desc = "Toggle split zoom" })

-- LSP Actions keymap
map("n", "<leader>xrn", function()
	vim.lsp.buf.rename()
end, { desc = "Rename symbol" })

-- Match the diagnostics workflow from the previous Kickstart configuration:
-- keep the buffer quiet while typing, show signs and warning/error underlines,
-- and open a float automatically after using Neovim's diagnostic jumps.
vim.diagnostic.config({
	update_in_insert = false,
	severity_sort = true,
	underline = {
		severity = {
			min = vim.diagnostic.severity.WARN,
		},
	},
	virtual_text = false,
	float = {
		border = "rounded",
		source = "if_many",
		style = "minimal",
		focusable = true,
	},
	signs = true,
	virtual_lines = false,
	jump = {
		on_jump = function(_, bufnr)
			vim.diagnostic.open_float({
				bufnr = bufnr,
				scope = "cursor",
				focus = false,
			})
		end,
	},
})

map("n", "<leader>dd", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
map("n", "<leader>dq", vim.diagnostic.setloclist, { desc = "Open diagnostic location list" })

-- ============================================================================
-- Linters & Syntax Checkers Toggles & Commands (Diagnostics)
-- ============================================================================
local function toggle_diagnostics(bufnr)
	local filter = bufnr and { bufnr = bufnr } or nil
	local next_state = not vim.diagnostic.is_enabled(filter)
	vim.diagnostic.enable(next_state, filter)
	local scope = bufnr and "Buffer" or "Global"
	local state = next_state and "enabled" or "disabled"
	vim.notify(scope .. " linters & diagnostics " .. state, vim.log.levels.INFO, { title = "Diagnostics" })
end

local function set_diagnostics(enabled, is_buf)
	vim.diagnostic.enable(enabled, is_buf and { bufnr = 0 } or nil)
	local state = enabled and "on" or "off"
	local level = enabled and vim.log.levels.INFO or vim.log.levels.WARN
	vim.notify(
		"Linters & diagnostics turned " .. state .. (is_buf and " (buffer)" or " (global)"),
		level,
		{ title = "Diagnostics" }
	)
end

vim.api.nvim_create_user_command("DiagnosticToggle", function(args)
	toggle_diagnostics(args.bang and vim.api.nvim_get_current_buf() or nil)
end, {
	desc = "Toggle linters/diagnostics (use ! for buffer only)",
	bang = true,
})

vim.api.nvim_create_user_command("DiagnosticDisable", function(args)
	set_diagnostics(false, args.bang)
end, {
	desc = "Turn off linters and syntax checkers",
	bang = true,
})

vim.api.nvim_create_user_command("DiagnosticEnable", function(args)
	set_diagnostics(true, args.bang)
end, {
	desc = "Turn on linters and syntax checkers",
	bang = true,
})

map("n", "<leader>td", function()
	toggle_diagnostics()
end, { desc = "Toggle linters & diagnostics" })

map("n", "<leader>tD", function()
	toggle_diagnostics(vim.api.nvim_get_current_buf())
end, { desc = "Toggle buffer linters & diagnostics" })
