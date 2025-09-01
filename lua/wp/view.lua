-- 返回 view 指令 调用的函数

shell = require("wp.shell")

local function split_files(config_options) 
    -- 传给 sh -c
    vim.system(
        { "sh", "-c", shell.split(config_options) },
        { text = true },
        function(res)
            if res.code ~= 0 then
                vim.schedule(function()
                    vim.notify("分割origin.txt失败: " .. (res.stderr or ""), vim.log.levels.ERROR)
                end)
            else
                vim.schedule(function()
                    vim.cmd("view " .. res.stdout)  -- 这类命令必须放在 schedule 中
                    os.remove("origin.txt")
                    vim.notify("", vim.log.levels.INFO)
                end)
            end
        end
    )
end

return function(config_options)
    vim.notify("正在加载博客...", vim.log.levels.INFO)

    -- 传给 sh -c
    vim.system(
        { "sh", "-c", shell.get_origin_txt(config_options) },
        { text = true },
        function(res)
            if res.code ~= 0 then
                vim.schedule(function()
                    vim.notify("获取博客到origin.txt失败: " .. (res.stderr or ""), vim.log.levels.ERROR)
                end)
            else
                vim.schedule(function()
                    split_files(config_options)
                end)
            end
        end
    )
end
