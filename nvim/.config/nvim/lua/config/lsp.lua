-- 官网 nvim-lsp 方案：由 nvim-lspconfig 提供 rust_analyzer 的服务器定义，
-- 这里只负责启用 + 传 settings + LspAttach 时开内联提示与补全。
-- inlay hints 的刷新交给 Neovim 原生（didChange 时自动重取）。
vim.lsp.enable('rust_analyzer')

-- 行号旁不显示 E/W/I/H 图标；诊断仍以波浪线呈现
vim.diagnostic.config({ signs = false })

vim.lsp.config('rust_analyzer', {
  settings = {
    ['rust-analyzer'] = {
      imports = { granularity = { group = 'module' }, prefix = 'self' },
      cargo = { buildScripts = { enable = true }, targetDir = true },
      procMacro = { enable = true },
      checkOnSave = false, -- 完整检查交给手动 :make，避免每次保存卡一下
    },
  },
})

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    -- 内联提示：官网用 supports_method 判断，而不是硬编码客户端名
    if client:supports_method('inlayHint/resolve') then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end
    -- 官网原生补全（<C-x><C-o>）；blink.cmp 另管弹窗补全，两者可并存
    if client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, ev.buf, {})
    end
  end,
})
