-- 
vim.api.nvim_create_autocmd("QuickFixCmdPost",{
    callback = function()
        vim.cmd("cwindow")
    end
})


