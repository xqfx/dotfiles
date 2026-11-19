vim.pack.add({
	'https://github.com/catppuccin/nvim',
})

pcall(function()
	require('catppuccin').setup({
		flavour = 'macchiato',
	})
end)
