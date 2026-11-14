vim.pack.add({
  { src = 'https://github.com/devilsakuya/nvim-translate', version = 'main' },
})

pcall(function()
  require('nvim-translate').setup({
    base_url = 'https://apihub.agnes-ai.com/v1',
    api_key = function()
      return os.getenv('AGNES_API_KEY')
    end,
    model = 'agnes-2.5-flash',
    trigger_key = '<leader>t',
  })
end)
