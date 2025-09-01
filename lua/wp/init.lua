local M = {}

local utils = require("wp.utils")
local view = require("wp.view")
local new = require("wp.new")

local function read_field(field, err_field_name, err_table_name) 
    if field then
        return field
    else
        error("[wp] setup: required field '" .. err_field_name .. "' missing in " ..  err_table_name .. " table.")
    end
end

local function common(config_options) 
    -- 删除临时目录
    vim.fn.delete(config_options.tmp_dir, "rf")
    -- 创建目录
    vim.fn.mkdir(config_options.tmp_dir)
    vim.cmd("cd " .. config_options.tmp_dir)
end

function M.setup(opts)
    local config_file = read_field(opts.config_file, "config_file", "arg")
    local config_options = dofile(config_file)

    read_field(config_options.host, "host", "config file return")
    read_field(config_options.wp_location, "wp_location", "config file return")
    read_field(config_options.wp_cli_location, "wp_cli_location", "config file return")
    read_field(config_options.tmp_dir, "tmp_dir", "config file return")
    read_field(config_options.pandoc_path, "pandoc_path", "config file return")
    read_field(config_options.md2html_cmd, "md2html_cmd", "config file return")
    read_field(config_options.remote_tmp_dir, "remote_tmp_dir", "config file return")

    local vaild_args = { "view", "new" }
    vim.api.nvim_create_user_command("WordPress", function(opts)
        local arg = opts.args
        if not utils.contains(vaild_args, arg) then
            vim.notify(arg .. "is not a viald arg", vim.log.levels.ERROR)
            return 
        end
        common(config_options)
        if arg == "view" then view(config_options) end
        if arg == "new" then new(config_options) end
    end, {
      nargs = 1,    -- 参数数量，*表示任意
      complete = function(ArgLead, CmdLine, CursorPos)
          return vaild_args
      end,
      desc = "WordPress Reader and Writer", -- 命令描述，可选
    })
end

return M
