local gh = require('core.pack').gh

vim.pack.add { gh 'mfussenegger/nvim-lint' }
local lint = require 'lint'
lint.linters_by_ft = {
  dockerfile = { 'hadolint' },
  html = { 'htmlhint' },
  json = { 'jsonlint' },
  markdown = { 'markdownlint-cli2' },
  python = { 'ruff' },
  yaml = { 'yamllint' },
}

---@param global_path string
---@param local_filename string
---@return string|nil
local function resolve_config(global_path, local_filename)
  local local_path = vim.fn.getcwd() .. '/' .. local_filename
  if vim.fn.filereadable(local_path) == 1 then
    return local_path
  elseif vim.fn.filereadable(global_path) == 1 then
    return global_path
  end
  return nil
end

local nvim_root = vim.fn.stdpath 'config'

local md_config_global = nvim_root .. '/tool_configs/markdownlint-cli2.yaml'
local md_config = resolve_config(md_config_global, '.markdownlint-cli2.yaml')
if md_config then
  lint.linters['markdownlint-cli2'].args = { '--config', md_config, '-' }
end

local lint_enabled = true

local function try_lint()
  if lint_enabled and vim.bo.modifiable then
    lint.try_lint()
  end
end

vim.api.nvim_create_user_command('LintToggle', function()
  lint_enabled = not lint_enabled
  for _, linters in pairs(lint.linters_by_ft) do
    for _, name in ipairs(linters) do
      vim.diagnostic.enable(lint_enabled, { ns_id = lint.get_namespace(name) })
    end
  end
  if lint_enabled then
    try_lint()
  end
  vim.notify('Linting ' .. (lint_enabled and 'enabled' or 'disabled'))
end, { desc = 'Toggle linting globally' })

vim.keymap.set('n', '<leader>tl', '<cmd>LintToggle<cr>', { desc = '[T]oggle [l]inting' })

local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = lint_augroup,
  callback = try_lint,
})
