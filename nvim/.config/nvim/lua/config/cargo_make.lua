-- cargo check：quickfix 里显示 short 诊断，按 K 手动展开当前错误的完整 rustc 输出（保留颜色）。
-- 数据来自 cargo 的 --message-format=json-diagnostic-rendered-ansi：
--   每条诊断同时有 message(short) 和 rendered(带 ANSI 的完整展开)。
local api = vim.api
local ns = api.nvim_create_namespace('cargo_make_ansi')

-- 索引 -> { rendered, filename, lnum }，与 quickfix 条目一一对应
local entries = {}
local float_win = nil

-- 从当前文件向上找 Cargo.toml，找不到就用 cwd
local function find_root()
  local dir = vim.fn.fnamemodify(api.nvim_buf_get_name(0), ':p:h')
  while dir and dir ~= '/' and dir ~= '' do
    if vim.fn.filereadable(dir .. '/Cargo.toml') == 1 then return dir end
    dir = vim.fn.fnamemodify(dir, ':h')
  end
  return vim.fn.getcwd()
end

-- ANSI SGR 码 -> Neovim highlight group（保留颜色）
local function code_to_hl(code, current)
  if code == '' or code == '0' then return nil end
  local hl = current
  for c in code:gmatch('%d+') do
    c = tonumber(c)
    if c == 0 then hl = nil
    elseif c == 31 or c == 91 then hl = 'ErrorMsg'      -- error 红 / 亮红
    elseif c == 32 or c == 92 then hl = 'DiagnosticOk'  -- 绿 / 亮绿
    elseif c == 33 or c == 93 then hl = 'WarningMsg'    -- warning 黄 / 亮黄
    elseif c == 34 or c == 94 then hl = 'Directory'     -- --> 蓝 / 亮蓝
    elseif c == 35 or c == 95 then hl = 'DiagnosticWarn'
    elseif c == 36 or c == 96 then hl = 'DiagnosticHint' -- 青 / 亮青
    end
    -- 1(bold)/4(underline) 等样式忽略，沿用当前颜色
  end
  return hl
end

-- 把带 ANSI 的完整渲染文本写进浮窗 buffer，并转成 Neovim 高亮
local function render_ansi(buf, rendered)
  local lines = vim.split(rendered, '\n', { plain = true })
  local clean, hls = {}, {}
  for i, line in ipairs(lines) do
    local text, segs = '', {}
    local seg_start, pos, cur = 0, 1, nil
    while true do
      local s, e, code = line:find('\027%[([%d;]*)m', pos)
      if not s then
        text = text .. line:sub(pos)
        if seg_start < #text then table.insert(segs, { seg_start, #text, cur }) end
        break
      end
      local plain = line:sub(pos, s - 1)
      text = text .. plain
      if seg_start < #text then table.insert(segs, { seg_start, #text, cur }) end
      cur = code_to_hl(code, cur)
      seg_start, pos = #text, e + 1
    end
    clean[i] = text
    hls[i] = segs
  end
  api.nvim_buf_set_lines(buf, 0, -1, false, clean)
  for i, segs in ipairs(hls) do
    for _, seg in ipairs(segs) do
      if seg[3] and seg[1] < seg[2] then
        api.nvim_buf_add_highlight(buf, ns, seg[3], i - 1, seg[1], seg[2])
      end
    end
  end
  return clean
end

local function close_float()
  if float_win and api.nvim_win_is_valid(float_win) then
    api.nvim_win_close(float_win, true)
  end
  float_win = nil
end

-- 展开当前错误的完整诊断
local function expand()
  local item
  if vim.bo.buftype == 'quickfix' then
    item = entries[vim.fn.line('.')]
  else
    local fname = vim.fn.expand('%:p')
    local lnum = vim.fn.line('.')
    for _, e in ipairs(entries) do
      if e.fullpath == fname and e.lnum == lnum then item = e break end
    end
  end
  if not item or not item.rendered or item.rendered == '' then
    vim.notify('[cargo] 这里没有可展开的诊断', vim.log.levels.WARN)
    return
  end

  close_float()
  local buf = api.nvim_create_buf(false, true)
  local lines = render_ansi(buf, item.rendered)
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = 'cargo-diagnostic'

  local width = 0
  for _, l in ipairs(lines) do width = math.max(width, #l) end
  width = math.min(math.max(width + 2, 50), math.floor(vim.o.columns * 0.85))
  local height = math.min(#lines + 1, math.floor(vim.o.lines * 0.75))

  float_win = api.nvim_open_win(buf, false, {
    relative = 'cursor', row = 1, col = 0,
    width = width, height = height,
    border = 'rounded', style = 'minimal', zindex = 50,
  })
  api.nvim_buf_set_keymap(buf, 'n', '<Esc>', '<cmd>lua require("config.cargo_make").close()<CR>',
    { noremap = true, silent = true })
end

-- 跑 cargo check，填 short quickfix，缓存完整诊断
local function run()
  close_float()
  local cwd = find_root()
  vim.system({ 'cargo', 'check', '--message-format=json-diagnostic-rendered-ansi' },
    { cwd = cwd, text = true }, function(obj)
      local qf, ents = {}, {}
      for _, line in ipairs(vim.split(obj.stdout or '', '\n', { plain = true })) do
        local ok, d = pcall(vim.json.decode, line)
        if ok and type(d) == 'table' and d.reason == 'compiler-message' then
          local m = d.message or {}
          local span = (m.spans or {})[1] or {}
          -- 注意：JSON null 会被解析成 vim.NIL，直接 .. 拼接会变成字面量 "v:null"
          local fname = span.file_name
          if type(fname) ~= 'string' then fname = '' end
          local fullpath = fname ~= '' and vim.fn.fnamemodify(cwd .. '/' .. fname, ':p') or ''
          local function num(v) return type(v) == 'number' and v or 0 end
          table.insert(qf, {
            filename = fullpath ~= '' and fullpath or cwd,
            lnum = num(span.line_start),
            col = num(span.column_start),
            text = type(m.message) == 'string' and m.message or '',
            type = m.level == 'error' and 'E' or 'W',
          })
          table.insert(ents, {
            rendered = type(m.rendered) == 'string' and m.rendered or '',
            filename = fname,
            lnum = num(span.line_start),
            fullpath = fullpath,
          })
        end
      end
      vim.schedule(function()
        entries = ents
        vim.fn.setqflist(qf, 'r')
        if #qf > 0 then
          vim.cmd('copen')
        else
          vim.notify('[cargo] 编译通过，无诊断', vim.log.levels.INFO)
        end
      end)
    end)
end

vim.api.nvim_create_user_command('CargoCheck', run, {})

-- <leader>m 跑检查；quickfix 里 K 展开当前错误（局部映射，不影响普通 buffer 的 K）
vim.keymap.set('n', '<leader>m', '<cmd>CargoCheck<CR>', { silent = true, desc = 'cargo check (short quickfix)' })

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'qf',
  callback = function(ev)
    vim.keymap.set('n', 'K', expand, { buffer = ev.buf, silent = true, desc = '展开完整 rustc 诊断' })
  end,
})

return { close = close_float, expand = expand, run = run }
