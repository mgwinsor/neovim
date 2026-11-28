local gh = require('core.pack').gh

vim.pack.add {
  gh 'nvim-treesitter/nvim-treesitter',
  gh 'nvim-tree/nvim-web-devicons',
  gh 'MeanderingProgrammer/render-markdown.nvim',
  gh 'iamcco/markdown-preview.nvim',
}

vim.keymap.set('n', '<leader>mp', '<cmd>MarkdownPreviewToggle<cr>', { desc = '[M]arkdown [p]review in browser' })
