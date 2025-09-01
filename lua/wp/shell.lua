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

return M;
