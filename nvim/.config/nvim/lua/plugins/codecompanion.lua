-- ============================================================================
-- CodeCompanion.nvim Configuration & OpenRouter Free Model Setup
-- ============================================================================
--
-- ============================================================================
-- 💡 HOW TO ADD NEW MODELS DIRECTLY FROM OPENROUTER:
-- ============================================================================
-- 1. Visit: https://openrouter.ai/models?max_price=0
-- 2. Find any free model and copy its slug ID (e.g. "poolside/laguna-s-2.1:free")
-- 3. Add it to the `openrouter_models` list below!
--
--    METHOD 1: Quick Slug (Just add the string! Display name is auto-generated):
--      "cohere/north-mini-code:free",
--      "google/gemma-4-31b-it:free",
--
--    METHOD 2: Detailed Table (Custom name, description, and icon):
--      {
--        id = "poolside/laguna-s-2.1:free",
--        name = "Poolside Laguna S 2.1",
--        desc = "118B MoE coding agent (262k ctx)",
--        icon = "💻",
--      },
-- ============================================================================

-- Leave empty to use the curated default list in `lua/config/ai_model_picker.lua`
-- (`M.default_models`), or add entries here to override the picker's model list.
local openrouter_models = {}

return {
	{
		"olimorris/codecompanion.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-treesitter/nvim-treesitter",
		},
		cmd = {
			"CodeCompanion",
			"CodeCompanionChat",
			"CodeCompanionActions",
			"CodeCompanionCmd",
		},
		keys = {
			{ "<leader>ii", "<cmd>CodeCompanion<cr>", mode = { "n", "v" }, desc = "AI: Inline Prompt (Edit/Generate)" },
			{ "<leader>ic", "<cmd>CodeCompanionChat toggle<cr>", mode = { "n", "v" }, desc = "AI: Toggle Chat" },
			{ "<leader>ia", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "AI: Actions Palette" },
			{ "<leader>if", "<cmd>CodeCompanion /fix<cr>", mode = { "v" }, desc = "AI: Fix Selected Code" },
			{ "<leader>ie", "<cmd>CodeCompanion /explain<cr>", mode = { "v" }, desc = "AI: Explain Selected Code" },
			{
				"<leader>im",
				function()
					local picker = require("config.ai_model_picker")
					picker.set_models(openrouter_models)
					picker.open()
				end,
				mode = { "n" },
				desc = "AI: Switch Model (Telescope)",
			},
		},
		config = function(_, opts)
			require("config.ai_model_picker").set_models(openrouter_models)
			require("codecompanion").setup(opts)
		end,
		opts = {
			-- Target all interaction types (chat, inline, cmd) to openrouter
			interactions = {
				chat = {
					adapter = "openrouter",
				},
				inline = {
					adapter = "openrouter",
				},
				cmd = {
					adapter = "openrouter",
				},
			},
			-- Backwards compatibility with strategies
			strategies = {
				chat = {
					adapter = "openrouter",
				},
				inline = {
					adapter = "openrouter",
				},
				cmd = {
					adapter = "openrouter",
				},
			},
			-- HTTP Adapters configuration
			adapters = {
				http = {
					-- Dynamic OpenRouter adapter that always reads the currently
					-- selected model from the AI model picker!
					openrouter = function()
						local current_model = require("config.ai_model_picker").get_model()
						return require("codecompanion.adapters").extend("openrouter", {
							env = {
								api_key = "OPENROUTER_API_KEY",
							},
							schema = {
								model = {
									default = current_model,
								},
							},
						})
					end,
				},
			},
			display = {
				diff = {
					provider = "default", -- Uses Neovim's built-in diff mode
				},
			},
		},
	},
}
