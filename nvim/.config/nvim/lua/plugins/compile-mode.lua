vim.pack.add({
	'https://github.com/ej-shafran/compile-mode.nvim',
	'https://github.com/nvim-lua/plenary.nvim'
})

-- compile-mode 要求先设置 vim.g.compile_mode，否则会提示 no configuration found
vim.g.compile_mode = {
  -- :Compile 后自动进入编译窗口，按 q 即可关闭
  focus_compilation_buffer = true,
  -- 让 cargo/rustc 的 " --> src/main.rs:5:9" 能被识别并跳转
  error_regexp_table = {
    rust = {
      regex = [[^\s*-->\s*\([^:]\+\):\([0-9]\+\):\([0-9]\+\)]],
      filename = 1,
      row = 2,
      col = 3,
      priority = 10,
    },
  },
}

pcall(function()
  require('compile-mode').setup({})
end)
