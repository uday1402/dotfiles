-- ============================================================================
-- Plugin: Colorschemes & Theme Management
-- Purpose: Curated suite of high-contrast and aesthetically tuned Neovim
--          themes with instant startup optimization, persistent theme loading,
--          and an interactive Telescope theme picker with live preview.
--
-- Theme Persistence & Fast Startup Architecture:
--   1. Read State: Reads the last applied colorscheme from Neovim's state
--      directory (`stdpath("state")/last-colorscheme`).
--   2. Eager Load Active Theme: Only the currently saved theme plugin is loaded
--      at startup with `lazy = false` and `priority = 1000`, preventing any
--      visual flicker (FOUC) while keeping Neovim boot time minimal (<15ms).
--   3. Lazy Load Inactive Themes: All other 17+ installed theme plugins remain
--      lazy-loaded until explicitly requested.
--   4. On-Demand Loading: Changing themes via `:colorscheme <name>` dynamically
--      loads the target theme plugin through the `ColorSchemePre` autocmd.
--   5. Live Preview Picker: `<leader>fc` loads all themes on demand so Telescope
--      can preview every installed theme in real time.
--
-- Keymaps / Commands:
--   <leader>fc          (n) - Interactive colorscheme picker with live preview
--   :colorscheme <name> (c) - Switch to any installed theme (auto-loads on demand)
--
-- Available Themes:
--   kanagawa-paper, kanagawa, tokyonight, catppuccin, rose-pine, zenbones,
--   oxocarbon, flexoki, oasis, darkrose, meowsoot, noctis-high-contrast,
--   moonfly, vague, tender, vesper, Lemons, everblush
-- ============================================================================

-- ----------------------------------------------------------------------------
-- State File & Persistence Initialization
-- ----------------------------------------------------------------------------

-- Location of the persistent state file storing the user's active theme
local state_file = vim.fs.joinpath(vim.fn.stdpath("state"), "last-colorscheme")

-- Read the persisted theme name; fallback to "kanagawa-paper-ink" on fresh install
local ok, saved = pcall(vim.fn.readfile, state_file)
local saved_scheme = (ok and saved[1] and saved[1] ~= "") and saved[1] or "kanagawa-paper-ink"

-- ----------------------------------------------------------------------------
-- Colorscheme to Lazy.nvim Plugin Resolver
-- ----------------------------------------------------------------------------

-- Maps a colorscheme string (or variant name like 'kanagawa-wave', 'catppuccin-macchiato',
-- or 'rose-pine-moon') to its owning Lazy.nvim plugin repository key.
local scheme_patterns = {
	{ "^kanagawa%-paper", "kanagawa-paper.nvim" },
	{ "^kanagawa", "kanagawa.nvim" },
	{ "^tokyonight", "tokyonight.nvim" },
	{ "^catppuccin", "catppuccin" },
	{ "^rose%-pine", "rose-pine" },
	{ "^zen", "zenbones.nvim" },
	{ "bones$", "zenbones.nvim" },
	{ "^oxocarbon", "oxocarbon.nvim" },
	{ "^flexoki", "flexoki.nvim" },
	{ "^oasis", "oasis.nvim" },
	{ "^darkrose", "darkrose.nvim" },
	{ "^meowsoot", "meowsoot.nvim" },
	{ "^noctis", "noctis-high-contrast.nvim" },
	{ "^moonfly", "vim-moonfly-colors" },
	{ "^vague", "vague.nvim" },
	{ "^tender", "tender.vim" },
	{ "^vesper", "vesper.nvim" },
	{ "^lemon", "Lemons.nvim" },
	{ "^everblush", "everblush.vim" },
}

local function find_plugin_for_scheme(scheme)
	if not scheme or scheme == "" then
		return "kanagawa-paper.nvim"
	end
	scheme = scheme:lower()
	for _, entry in ipairs(scheme_patterns) do
		if scheme:find(entry[1]) then
			return entry[2]
		end
	end
	return nil
end

-- Determine which plugin owns the saved theme so only that one is eagerly loaded
local active_plugin = find_plugin_for_scheme(saved_scheme) or "kanagawa-paper.nvim"

-- ----------------------------------------------------------------------------
-- Lazy Loading & On-Demand Theme Activation
-- ----------------------------------------------------------------------------

-- Complete catalog of all theme plugins configured in this repository
local all_colorschemes = {
	"oxocarbon.nvim",
	"flexoki.nvim",
	"oasis.nvim",
	"darkrose.nvim",
	"meowsoot.nvim",
	"noctis-high-contrast.nvim",
	"kanagawa.nvim",
	"vim-moonfly-colors",
	"vague.nvim",
	"tender.vim",
	"zenbones.nvim",
	"kanagawa-paper.nvim",
	"vesper.nvim",
	"tokyonight.nvim",
	"catppuccin",
	"rose-pine",
	"Lemons.nvim",
	"everblush.vim",
}

-- Helper to build a Lazy.nvim theme spec that only boots eagerly when active
local function theme_spec(repo, extra)
	local spec = vim.tbl_extend("force", { repo }, extra or {})
	local name = spec.name or repo:match("[^/]+$")
	local active = name == active_plugin
	spec.lazy = not active
	spec.priority = active and 1000 or nil
	return spec
end

-- Eagerly loads all theme plugins into Neovim's runtime.
-- Called before launching Telescope's picker so that all installed themes
-- appear in the selection menu and can be previewed live.
local function load_all_colorschemes()
	local to_load = {}
	local lazy_config = require("lazy.core.config")
	for _, name in ipairs(all_colorschemes) do
		local plugin = lazy_config.plugins[name]
		if plugin and not plugin._.loaded then
			table.insert(to_load, name)
		end
	end
	if #to_load > 0 then
		require("lazy").load({ plugins = to_load })
	end
end

-- Automatically load colorscheme plugin on demand if switched via `:colorscheme <name>`:
-- Intercepts the theme switch before it executes, ensuring Lazy loads the
-- plugin files first so Vim does not throw an 'E185: Cannot find color scheme' error.
vim.api.nvim_create_autocmd("ColorSchemePre", {
	group = vim.api.nvim_create_augroup("user-colorscheme-lazy", { clear = true }),
	callback = function(ev)
		local plugin_name = find_plugin_for_scheme(ev.match)
		if plugin_name then
			local plugin = require("lazy.core.config").plugins[plugin_name]
			if plugin and not plugin._.loaded then
				require("lazy").load({ plugins = { plugin_name } })
			end
		end
	end,
})

-- ----------------------------------------------------------------------------
-- Plugin Specifications
-- ----------------------------------------------------------------------------

return {
	-- Oxocarbon: Minimal IBM-inspired dark contrast palette
	theme_spec("nyoom-engineering/oxocarbon.nvim"),

	-- Flexoki: Inky, warm, paper-inspired reading colors
	theme_spec("cpplain/flexoki.nvim"),

	-- Oasis: Lush desert oasis hues with soft gradients
	theme_spec("uhs-robert/oasis.nvim", { opts = {} }),

	-- Darkrose: Deep moody rose palette
	theme_spec("water-sucks/darkrose.nvim"),

	-- Meowsoot: Soot-black background with pastel accents
	theme_spec("marekh19/meowsoot.nvim", { opts = {} }),

	-- Noctis High Contrast: Deep dark theme with vivid syntax highlights
	theme_spec("iagorrr/noctis-high-contrast.nvim"),

	-- Kanagawa: Japanese woodblock print aesthetic (Wave, Dragon, Lotus)
	theme_spec("rebelot/kanagawa.nvim"),

	-- Moonfly: Classic dark charcoal with vibrant syntax highlights
	theme_spec("bluz71/vim-moonfly-colors"),

	-- Vague: Subdued, low-contrast grayscale aesthetic
	theme_spec("vague2k/vague.nvim"),

	-- Tender: Clean 24-bit colorscheme with smooth greens and yellows
	theme_spec("jacoborus/tender.vim"),

	-- Zenbones: High-contrast monochrome theme family powered by Lush
	theme_spec("zenbones-theme/zenbones.nvim", { dependencies = "rktjmp/lush.nvim" }),

	-- Kanagawa Paper: Enhanced warm paper variants of Kanagawa (Ink, Paper)
	theme_spec("thesimonho/kanagawa-paper.nvim"),

	-- Vesper: Clean, high-contrast dark theme with golden accents
	theme_spec("datsfilipe/vesper.nvim"),

	-- Tokyo Night: Clean dark theme inspired by the lights of Tokyo
	theme_spec("folke/tokyonight.nvim"),

	-- Catppuccin: Soothing pastel theme family (Mocha, Macchiato, Frappe, Latte)
	theme_spec("catppuccin/nvim", { name = "catppuccin" }),

	-- Rosé Pine: Soho vibes with muted pastels (Main, Moon, Dawn)
	theme_spec("rose-pine/neovim", { name = "rose-pine" }),

	-- Lemons: High-contrast pitch-black theme with neon citrus accents
	theme_spec("Kaikacy/Lemons.nvim"),

	-- Everblush: Dark blue-green atmospheric theme with black/transparent tuning
	theme_spec("Everblush/everblush.vim"),

	-- ------------------------------------------------------------------------
	-- Colorscheme Selector (Telescope Integration)
	-- ------------------------------------------------------------------------
	{
		"nvim-telescope/telescope.nvim",
		keys = {
			-- <leader>fc: Dynamically loads all themes and opens Telescope picker
			-- with live real-time preview before committing the change.
			{
				"<leader>fc",
				function()
					load_all_colorschemes()
					require("telescope.builtin").colorscheme({
						enable_preview = true,
					})
				end,
				desc = "Select colorscheme",
			},
		},
	},
}
