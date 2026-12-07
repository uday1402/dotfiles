-- asm_lsp: Assembly LSP (GAS / NASM / Go). Defaults come from nvim-lspconfig.

---@type vim.lsp.Config
local config = {
	filetypes = { "asm", "nasm", "vmasm" },
}

return config
