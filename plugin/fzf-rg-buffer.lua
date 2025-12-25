-- 二重読み込み防止
if vim.g.loaded_fzf_rg_buffer then
  return
end
vim.g.loaded_fzf_rg_buffer = true

-- キーマッピング設定
vim.keymap.set('n', '<Plug>fzf-rg-buffer-keymap', function()
  require('fzf-rg-buffer').run()
end, { silent = true })

