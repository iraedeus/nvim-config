return {
    {
        'Julian/lean.nvim',
        event = { 'BufReadPre *.lean', 'BufNewFile *.lean' },
        dependencies = {
            'nvim-lua/plenary.nvim',
            'nvim-telescope/telescope.nvim',
        },
        -- lean.nvim больше не имеет setup(): настраивается через vim.g.lean_config
        init = function()
            ---@type lean.Config
            vim.g.lean_config = {
                mappings = true,
                infoview = {
                    autoopen = true,
                    horizontal_position = 'bottom',
                    width = 50,
                },
            }

            vim.api.nvim_create_autocmd('FileType', {
                pattern = 'lean',
                callback = function(args)
                    local function map(lhs, rhs, desc)
                        vim.keymap.set('n', lhs, rhs, { buffer = args.buf, silent = true, desc = desc })
                    end
                    map('<leader>li', '<cmd>LeanInfoviewToggle<CR>', 'Lean: Toggle Infoview')
                    map('<leader>lp', '<cmd>LeanGoal<CR>', 'Lean: Goal')
                end,
            })
        end,
    }
}
