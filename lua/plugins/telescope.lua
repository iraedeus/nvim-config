return {
    'nvim-telescope/telescope.nvim',
    branch = 'master', -- 0.1.8 завязан на API nvim-treesitter master, которого больше нет
    cmd = "Telescope",
    dependencies = { 'nvim-lua/plenary.nvim' }
}
