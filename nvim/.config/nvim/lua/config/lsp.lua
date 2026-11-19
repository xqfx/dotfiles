-- 只启用 rust-analyzer 的内联类型提示 + 手动补全，零插件。
-- 渲染交给 Neovim 0.12 内置 vim.lsp.inlay_hint（自带去重，不会跳动）。
vim.lsp.enable('rust_analyzer')


-- 诊断显示：波浪线 + 状态栏 E/W/H 计数，行尾不显示文字。
-- 完整检查交给 :make（makeprg 见 options.lua），结果进 quickfix。
vim.diagnostic.config({
  virtual_text = false,    -- 行尾不出文字
  underline = true,        -- 波浪线
  signs = false,           -- 左侧不出图标
  virtual_lines = false,   -- 下方整行不出文字
  update_in_insert = false -- insert 模式不刷新诊断，退出后一次更新
})

-- 补全菜单稳定化：0.12 默认 completeopt=menu,popup 会为选中项弹「详情浮窗」，
-- 其内容（文档/snippet）长短不一，上下移动时浮窗尺寸变化导致跳位。
-- 去掉 popup + 固定菜单宽度，候选项长短就不再影响位置。
vim.opt.completeopt = { 'menuone', 'noselect', 'popup' }
vim.opt.pumwidth = 30      -- 最小宽度固定
vim.opt.pummaxwidth = 50   -- 最大宽度固定（超长按 fillchars 截断）

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client or client.name ~= 'rust_analyzer' then return end

    local bufnr = args.buf

    -- 关掉语义高亮：它和 treesitter 高亮叠加，与「类型提示」无关，纯额外开销。
    -- 用 0.12 新 API（stop() 已 deprecated，0.13 移除）
    -- vim.lsp.semantic_tokens.enable(false, { bufnr = bufnr, client_id = client.id })

    -- 先 enable 一次（建立 bufstate）；此时服务器还在索引，请求会返回空
    vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
  end,
})

-- rust-analyzer 索引完成会发 LspProgress(kind=end)（Fetching / Building CrateGraph /
-- Roots Scanned / Indexing），也会发 workspace/inlayHint/refresh。
-- 在这些「就绪事件」里重刷一次，比固定延时更准，且不用猜时间。
vim.api.nvim_create_autocmd('LspProgress', {
  callback = function(args)
    local v = args.data.params and args.data.params.value or {}
    if v.kind ~= 'end' then return end
    local bufnr = args.buf
    if not bufnr or not vim.api.nvim_buf_is_valid(bufnr) then return end
    if vim.bo[bufnr].filetype ~= 'rust' then return end
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(bufnr) then
        vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
        vim.notify('rust-analyzer loading')
      end
    end)
  end,
})
