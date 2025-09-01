local buffer_content = ""

local function when_quit(config_options) 
    local res = vim.system({ "sh", "-c", shell.md2html(config_options) }):wait()
    if res.code ~= 0 then
        vim.notify("转换html失败: " .. (res.stderr or ""), vim.log.levels.ERROR)
        return 
    end
    local post_flags = res.stdout
    vim.notify("正在发送博客...", vim.log.levels.INFO)
    res = vim.system({ "sh", "-c", shell.send(config_options) }):wait()
    if res.code ~= 0 then
        vim.notify("博客发送失败: " .. (res.stderr or ""), vim.log.levels.ERROR)
        return 
    end
    vim.notify("正在提交博客...", vim.log.levels.INFO)
    res = vim.system({ "sh", "-c", shell.post(post_flags, config_options) }):wait()
    if res.code ~= 0 then
        vim.notify("博客提交失败: " .. (res.stderr or ""), vim.log.levels.ERROR)
        return 
    end
    vim.notify("博客提交成功！", vim.log.levels.INFO)
end

return function(config_options)
    local filename = "edit.md"
    vim.cmd("edit " .. filename)
    vim.api.nvim_create_autocmd("BufUnload", {
        buffer = 0, -- 当前 buffer
        callback = function()
            local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
            buffer_content = table.concat(lines, "\n")
            when_quit(config_options)
            vim.api.nvim_echo({
                  { "按任意键退出...", "None" }
                }, false, {})  -- `false` 表示不换行，保持光标在最后
            vim.fn.getchar()  -- 阻塞直到用户按任意键
        end
    })
end
