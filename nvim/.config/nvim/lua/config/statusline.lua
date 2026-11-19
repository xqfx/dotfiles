-- 零插件状态栏：纯 Lua，配色跟 catppuccin mocha 一致
local M = {}

local C = {
  bg       = '#1e1e2e', -- 底
  fg       = '#cdd6f4', -- 主文字
  surface0 = '#313244', -- 分段底
  blue     = '#89b4fa', -- 模式
  green    = '#a6e3a1',
  yellow   = '#f9e2af', -- git
  red      = '#f38ba8',
  teal     = '#94e2d5', -- 右侧信息
}

-- 定义高亮组（换主题时通过 ColorScheme 自动重设）
local function setup_hl()
  vim.api.nvim_set_hl(0, 'StlMode',  { fg = C.bg, bg = C.blue, bold = true })
  vim.api.nvim_set_hl(0, 'StlFill',  { fg = C.fg, bg = C.surface0 })
  vim.api.nvim_set_hl(0, 'StlGit',   { fg = C.yellow, bg = C.surface0 })
  vim.api.nvim_set_hl(0, 'StlInfo',  { fg = C.teal, bg = C.surface0 })
end
setup_hl()
vim.api.nvim_create_autocmd('ColorScheme', { callback = setup_hl })

local MODE = {
  n = 'NORMAL', i = 'INSERT', v = 'VISUAL', V = 'V-LINE',
  ['\22'] = 'V-BLOCK', c = 'COMMAND', R = 'REPLACE', t = 'TERMINAL',
}

local function mode_label()
  local m = vim.api.nvim_get_mode().mode
  return MODE[m] or m:upper()
end

-- git 分支（按 cwd 缓存，避免每次重绘都跑 git）
local cache = {}
local function git_branch()
  local dir = vim.fn.getcwd()
  if cache.dir ~= dir then
    cache.dir = dir
    cache.branch = vim.fn.systemlist(
      'git -C ' .. vim.fn.shellescape(dir) .. ' branch --show-current 2>/dev/null'
    )[1] or ''
  end
  return cache.branch
end

function M.render()
  local mode = '%#StlMode# ' .. mode_label() .. ' %#StlFill#'
  local branch = git_branch()
  local git = branch ~= '' and ('%#StlGit# git:' .. branch .. ' ') or ''
  local name = vim.fn.expand('%:t')
  if name == '' then name = '[No Name]' end
  local file = name .. (vim.bo.modified and ' [+]' or '')
  local right = '%#StlInfo# ' .. vim.bo.filetype .. ' ' ..
                vim.fn.line('.') .. ':' .. vim.fn.col('.') .. ' '
  -- %= 把右侧推到最右；左侧依次：模式、git、文件名
  return '%#StlFill#' .. mode .. git .. '%#StlFill# ' .. file ..
         '%=' .. right
end

vim.opt.laststatus = 3
vim.opt.statusline = '%!v:lua.require("config.statusline").render()'

return M
