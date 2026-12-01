vim.pack.add({
	'https://github.com/ej-shafran/compile-mode.nvim',
	'https://github.com/nvim-lua/plenary.nvim'
})

pcall(function()
  require('compile-mode').setup({})
end)
