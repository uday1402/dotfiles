-- ============================================================================
-- Plugin: nvim-treesitter-textobjects
-- Purpose: Syntax-aware text objects and AST-based code motions powered by Tree-sitter.
--
-- How to Use Text Objects (in Visual 'v' or with Operators: d, c, y):
--   af / if           - Around / Inner Function
--                       • daf : Delete entire function (header + body)
--                       • cif : Clear function body and enter Insert mode
--                       • yaf : Copy (yank) entire function
--   ac / ic           - Around / Inner Class / Struct
--                       • dac : Delete class definition and contents
--                       • vic : Visually select inside of class body
--   aa / ia           - Around / Inner Argument / Parameter
--                       • daa : Delete function parameter and its surrounding comma
--                       • cia : Change argument value cleanly without touching commas
--
-- AST Navigation Motions (Normal, Visual, Operator modes):
--   ]f / [f           - Jump to Next / Previous function start
--   ]c / [c           - Jump to Next / Previous class start
--   (Jumps are recorded in Neovim's jumplist; use <C-o> to jump back, <C-i> forward)
-- ============================================================================

return {
	"nvim-treesitter/nvim-treesitter-textobjects",

	event = "BufReadPost",

	dependencies = {
		"nvim-treesitter/nvim-treesitter",
	},

	config = function()
		require("nvim-treesitter-textobjects").setup({
			select = {
				-- Automatically jump forward to the nearest text object if cursor is not directly on it
				lookahead = true,
			},
			move = {
				-- Track AST motions in Neovim's jumplist (<C-o> / <C-i>)
				set_jumps = true,
			},
		})

		local select = require("nvim-treesitter-textobjects.select")
		local move = require("nvim-treesitter-textobjects.move")

		-- ------------------------------------------------------------------------
		-- Text Object Selections (Visual 'x' & Operator-Pending 'o' modes)
		-- ------------------------------------------------------------------------
		local select_maps = {
			-- Functions: 'af' includes header/closing; 'if' targets body contents
			{ "af", "@function.outer", "Around function" },
			{ "if", "@function.inner", "Inner function" },
			-- Classes: 'ac' includes class declaration; 'ic' targets inner definitions
			{ "ac", "@class.outer", "Around class" },
			{ "ic", "@class.inner", "Inner class" },
			-- Parameters: 'aa' includes delimiter/comma; 'ia' targets parameter value only
			{ "aa", "@parameter.outer", "Around parameter" },
			{ "ia", "@parameter.inner", "Inner parameter" },
		}
		for _, m in ipairs(select_maps) do
			vim.keymap.set({ "x", "o" }, m[1], function()
				select.select_textobject(m[2], "textobjects")
			end, { desc = m[3] })
		end

		-- ------------------------------------------------------------------------
		-- Code Navigation Motions (Normal 'n', Visual 'x', & Operator 'o' modes)
		-- ------------------------------------------------------------------------
		local move_maps = {
			-- Function jumping
			{ "]f", move.goto_next_start, "@function.outer", "Next function start" },
			{ "[f", move.goto_previous_start, "@function.outer", "Previous function start" },
			-- Class jumping
			{ "]c", move.goto_next_start, "@class.outer", "Next class start" },
			{ "[c", move.goto_previous_start, "@class.outer", "Previous class start" },
		}
		for _, m in ipairs(move_maps) do
			vim.keymap.set({ "n", "x", "o" }, m[1], function()
				m[2](m[3], "textobjects")
			end, { desc = m[4] })
		end
	end,
}
