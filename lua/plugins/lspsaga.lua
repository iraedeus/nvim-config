return {
    'nvimdev/lspsaga.nvim',
    commit = '562d9724e3869ffd1801c572dd149cc9f8d0cc36',
    event = 'LspAttach',
    config = function()
        require('lspsaga').setup({})
    end,
    dependencies = {
        'nvim-treesitter/nvim-treesitter', -- optional
        'nvim-tree/nvim-web-devicons',     -- optional
    }
}
