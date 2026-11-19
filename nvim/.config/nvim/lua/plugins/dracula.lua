vim.pack.add({
	'https://github.com/Mofiqul/dracula.nvim',
})

pcall(function()
	require('dracula').setup({})
end)

