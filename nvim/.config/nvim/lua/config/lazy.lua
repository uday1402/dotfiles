-- contains the bootstrap code for lazy.nvim manager, and the code to pull the lazy.nvim into nvim's runtime

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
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

require("lazy").setup({
    spec = {
        { import = "plugins" },
    },
    checker = {
        enabled = false, -- turns off the lazy update checking
        notify = false,
    },
    -- None of the configured plugins need LuaRocks. Avoid probing and managing
    -- an unused toolchain during plugin resolution.
    rocks = {
        enabled = false,
    },
    -- Skip unused built-in runtime plugins to reduce startup I/O
    -- (keep matchparen for bracket matching and rplugin for wilder.nvim)
    performance = {
        rtp = {
            disabled_plugins = {
                "gzip",
                "matchit",
                "netrwPlugin",
                "tarPlugin",
                "tohtml",
                "tutor",
                "zipPlugin",
            },
        },
    },
})
