-- 存放 Shell 命令

local M = {}

local utils = require("wp.utils")
local awk = require("wp.awk")

-- 获取并写入 origin_txt 的 shell 命令
function M.get_origin_txt(config_options) 
    local wcl = config_options.wp_cli_location
    local wl = config_options.wp_location
    local host = config_options.host
    -- 构造远程命令
    local remote_cmd = utils.trim_last_char(string.format([=[ 
        %s post list           \
        --path=%s              \
        --fields=ID,post_title |
        tail -n +2             |
        xargs -n2 bash -c      \
        '%s post get --path=%s --field=post_content \$0 && echo wp_view \$0 \$1'
    ]=], wcl, wl, wcl, wl))

    -- 构造完整 ssh 命令
    local ssh_cmd = string.format([=[ssh %s "%s" > origin.txt]=], host, remote_cmd)
    return ssh_cmd
end

-- 分割 origin.txt 到各个文件的 shell  命令
function M.split(config_options)
    local cmd = string.format("awk '%s' origin.txt | head -n1", awk.split(config_options))
    return cmd
end

-- 将 edit.md 转 content.html 返回额外post flags
function M.md2html(config_options)
    local mc = config_options.md2html_cmd
    local cmd = utils.trim_last_char(string.format([=[
        awk '%s' edit.md > content.md && 
        %s content.md > content.html &&
        awk '%s' edit.md
    ]=], awk.get_post_content(), mc, awk.get_post_flags()))
    return cmd
end

-- 发送到 content.html 到服务器
function M.send(config_options)
    local host = config_options.host
    local rtd = config_options.remote_tmp_dir
    local cmd = string.format("scp content.html %s:%s", host, rtd)
    return cmd
end

-- 提交 post 
function M.post(post_flags, config_options)
    --[[local push_cmd = "ssh " .. config_options.host .. 
                     " \"" .. config_options.wp_cli_location ..
                     " --path=" .. config_options.wp_location ..
                     " post create --post_status=publish" .. tmp_flags ..
                     " --post_content='" .. fix_content .. "'\""]]
    local host = config_options.host
    local rtd = config_options.remote_tmp_dir
    local wcl = config_options.wp_cli_location
    local wl = config_options.wp_location

    local remote_cmd = utils.trim_last_char(string.format([=[
        %s post create %s/content.html \
        --path=%s                      \
        --post_status=publish          \
        %s
    ]=], wcl, rtd, wl, post_flags))

    local ssh_cmd = string.format("ssh %s '%s'", host, remote_cmd)
    return ssh_cmd
end

return M;
