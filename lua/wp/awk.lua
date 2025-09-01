local M = {}

local utils = require("wp.utils")

function M.split(config_options) 
    local pp = config_options.pandoc_path
    return utils.trim_last_char(string.format([=[
        BEGIN {
            content = ""
            outfiles = ""
        }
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

return M
