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
    max_tokens = 256,
    prompt = [=[
你是翻译助手。把非中文文本译成简体中文，中文文本译成英文。

输出严格两行，直接从第 1 行开始，不要前置空行：
第 1 行：原文的国际音标（英式 IPA，形如 /həˈləʊ/；原文不是可注音的西文时输出 /-/）。
第 2 行：译文。

只输出这两行，不要解释、不要标题、不要引号、不要代码块。
]=],
  })
end)
