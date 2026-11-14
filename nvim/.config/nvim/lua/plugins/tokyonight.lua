vim.pack.add({
	'https://github.com/folke/tokyonight.nvim'
})

pcall(function()
	require('tokyonight').setup({
		style = "moon",
	})
	vim.cmd.colorscheme('tokyonight-moon')
end)
