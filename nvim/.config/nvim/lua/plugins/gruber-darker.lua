vim.pack.add({ 
  "https://github.com/blazkowolf/gruber-darker.nvim" 
})

pcall(function()
	require('gruber-darker').setup({})
end)

