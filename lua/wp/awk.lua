local M = {}

local utils = require("wp.utils")

-- 将 输入文件 按照 wp_view xx 的格式分离 并输出各文件名
function M.split(config_options) 
    local pp = config_options.pandoc_path
    return utils.trim_last_char(string.format([=[
        !/^wp_view/ {
            content = content "\n" $0
        }
        /^wp_view/ {
            outfile = $3 "." $2 ".md" 
            print substr(content, 2, length(content)) | "%s -f html -t gfm-raw_html -o" outfile 
            close("%s -f html -t gfm-raw_html -o" outfile) 
            outfiles = outfiles outfile "\n"; content = ""
        }
        END {
            print outfiles
        }
    ]=], pp, pp))
end

-- 得到 post 的自定义 flags 部分
function M.get_post_flags()
   return utils.trim_last_char([=[
        /^---$/ {
            printf "%s", content; exit
        } 
        /./ {
            content = content " --" $1 "=" $2
        }
    ]=])
end

-- 得到 post 的真实内容
function M.get_post_content() 
    return utils.trim_last_char([=[
        /./ {
            if (flag == 1) flag = 2
        } 
        {
            if (flag == 2) print $0
        } 
        /^---$/ {
            if (flag == 0) flag = 1
        }
    ]=])
end

return M
