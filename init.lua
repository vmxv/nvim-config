-- Personal Neovim configuration. Requires Neovim 0.12 for vim.pack.
vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require "options"
require "plugins"
require "monochrome"
require "ui"
require "mappings"
require "autocmds"
require "lsp"
