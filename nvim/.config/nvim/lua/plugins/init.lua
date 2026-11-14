local plugins_dir = vim.fn.stdpath('config') .. '/lua/plugins'

for _,file in ipairs(vim.fn.readdir(plugins_dir)) do 
    local name = file:gsub("%.lua$", "")
    if name ~= "init" then
        -- pcall 保护
        
        local ok,err = pcall(require,"plugins." .. name)
        if not ok then
            vim.notify("插件加载失败：" .. name .. ": " .. err, vim.log.levels.ERROR)
        end
    end
end
