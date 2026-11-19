-- 
vim.api.nvim_create_autocmd("QuickFixCmdPost",{
  callback = function()
    vim.cmd("cwindow")
  end
})

vim.api.nvim_create_autocmd("UIenter", {
  callback = function()
    vim.o.clipboard = "unnamedplus"
  end
})


