local M = {}
local fzf = require("fzf")

require("fzf").default_options = {
    window_on_create = function()
        vim.cmd("set winhl=Normal:Normal")
    end
}

local function get_buffer_lines()
    local lines = {}
    local buffers = vim.api.nvim_list_bufs()

    for _, bufnr in ipairs(buffers) do
        if vim.api.nvim_buf_is_loaded(bufnr) and vim.bo[bufnr].buflisted then
            local bufname = vim.api.nvim_buf_get_name(bufnr)
            if bufname ~= "" then
                local buf_lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
                for lnum, content in ipairs(buf_lines) do
                    -- format: filename:linenumber:content (rg互換)
                    -- ANSIカラー: ファイル名=マゼンタ, 行番号=グリーン
                    local formatted = string.format(
                        "\027[35m%s\027[0m:\027[32m%d\027[0m:%s",
                        bufname, lnum, content
                    )
                    table.insert(lines, formatted)
                end
            end
        end
    end

    return lines
end

local options = {
    "--ansi",
    "--multi",
    "--reverse",
    "--delimiter", ":",
    "--preview 'bat --plain --number --color always --highlight-line={2} {1}'",
    "--preview-window '+{2}-5:down:70%'",
}

M.run = function()
    coroutine.wrap(function()
        local result = fzf.fzf(get_buffer_lines(), table.concat(options, " "))
        if result then
            for _, line in ipairs(result) do
                -- ANSIエスケープコードを除去
                local clean_line = line:gsub("\027%[[%d;]*m", "")
                local file, lnum = clean_line:match("^([^:]+):(%d+)")
                if file and lnum then
                    vim.cmd("edit +" .. lnum .. " " .. file)
                end
            end
        end
    end)()
end

return M
