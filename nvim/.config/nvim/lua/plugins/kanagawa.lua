
vim.pack.add({
	'https://github.com/rebelot/kanagawa.nvim'
})

pcall(function()
	require('kanagawa').setup({
		theme = "dragon",
	})
end)
