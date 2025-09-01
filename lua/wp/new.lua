local buffer_content = ""

local function when_quit(config_options) 
    local post_flags = vim.fn.system(shell.md2html(config_options))
    vim.notify("正在发送博客...", vim.log.levels.INFO)
    vim.fn.system(shell.send(config_options))
    vim.notify("正在提交博客...", vim.log.levels.INFO)
    vim.fn.system(shell.post(post_flags, config_options))
    return 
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
        end
    })
end
