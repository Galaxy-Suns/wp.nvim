local buffer_content = ""

local function when_quit(config_options) 
    local tmp_flags_cmd = "cat << 'EOF' | awk '/^---$/ {printf \"%s\", content; exit} /./ {content = content \" --\" $1 \"=\" $2}'" .. buffer_content .. "\nEOF\n"
    local tmp_flags = vim.fn.system(tmp_flags_cmd) 
    local md_cmd = "cat << 'EOF' | awk '/./ {if (flag == 1) flag = 2} {if (flag == 2) print $0} /^---$/ {if (flag == 0) flag = 1}' > post.md" .. buffer_content .. "\nEOF\n"
    vim.fn.system(md_cmd) 
    local html_cmd = config_options.md2html_cmd .. " post.md"
    local content = vim.fn.system(html_cmd)
    local fix_quota_cmd = "cat << 'EOF' | sed -E \"s/'/'\\\\\\\\''/g\"\n" .. content .. "\nEOF\n"
    local fix_content = vim.fn.system(fix_quota_cmd)
    -- BUG ' 嵌套问题
    local push_cmd = "ssh " .. config_options.host .. 
                     " \"" .. config_options.wp_cli_location ..
                     " --path=" .. config_options.wp_location ..
                     " post create --post_status=publish" .. tmp_flags ..
                     " --post_content='" .. fix_content .. "'\""
    --print(tmp_flags_cmd)
    print(push_cmd)
    print(vim.fn.system(push_cmd))
end

return function(config_options)
    local filename = "edit.md"
    vim.cmd("edit " .. filename)
    vim.api.nvim_create_autocmd("BufUnload", {
        buffer = 0, -- 当前 buffer
        callback = function()
            when_quit(config_options)
        end
    })
    vim.api.nvim_create_autocmd("BufWritePost", {
        buffer = 0, -- 当前 buffer
        callback = function()
            local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
            buffer_content = table.concat(lines, "\n")
            when_quit(config_options)
        end
    })
end
