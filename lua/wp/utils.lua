local M = {}

function M.contains(tbl, value)
    for _, v in ipairs(tbl) do
        if v == value then
            return true
        end
    end
    return false
end

function M.has_opened_file()
  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(bufnr) and vim.api.nvim_buf_get_option(bufnr, "buftype") == "" then
      return true
    end
  end
  return false
end

-- 去掉最后一个字符
function M.trim_last_char(s)
  return s:sub(1, -2)
end

return M
