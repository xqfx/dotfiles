vim.pack.add({
  {
    src = 'https://github.com/nvim-treesitter/nvim-treesitter',
    version = 'main', -- 0.12 必须指定 main 分支
    build = ':TSUpdate', -- 更新插件时自动同步解析器版本
  },
})

-- 安装你需要的语言解析器（异步执行，首次启动会自动下载并编译）
require('nvim-treesitter').install({ 'c', 'rust', 'lua', 'vim', 'query' })

-- 通过 FileType 自动命令，为已安装解析器的语言启用 Treesitter 功能
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'c', 'rust', 'lua', 'vim', 'query' },
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
    -- 如果对应语言的解析器已经就绪，则启用功能
    if pcall(vim.treesitter.language.add, lang) then
      -- 1. 高亮（由 Neovim 本体提供）
      vim.treesitter.start(args.buf, lang)

      -- 2. 折叠（由 Neovim 本体提供）
      vim.wo[0][0].foldmethod = 'expr'
      vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
      vim.wo[0][0].foldlevel = 99

      -- 3. 缩进（由 nvim-treesitter 插件提供，实验性功能）
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

