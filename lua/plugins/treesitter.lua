-- Ветка master заморожена и на nvim 0.12 падает (markdown/инъекции:
-- "attempt to call method 'range'"), поэтому используем main.
-- main: не ленивая загрузка, парсеры ставятся через tree-sitter CLI,
-- подсветка включается встроенным vim.treesitter.start().
local ensure_installed = {
    'lua', 'vim', 'vimdoc', 'query', 'markdown', 'markdown_inline',
    'python', 'go', 'gomod', 'gosum', 'c', 'cpp', 'bash', 'json', 'yaml', 'toml',
}

-- Для LaTeX подсветку делает vimtex, treesitter с ним конфликтует
local no_highlight = { latex = true }

return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = 'main',
        lazy = false,
        build = ":TSUpdate",

        config = function()
            local ts = require('nvim-treesitter')
            ts.install(ensure_installed)

            local function start(buf, lang)
                if no_highlight[lang] or not vim.api.nvim_buf_is_valid(buf) then return end
                pcall(vim.treesitter.start, buf, lang)
            end

            vim.api.nvim_create_autocmd('FileType', {
                group = vim.api.nvim_create_augroup('user_treesitter', { clear = true }),
                callback = function(args)
                    local lang = vim.treesitter.language.get_lang(args.match)
                    if not lang or no_highlight[lang] then return end

                    if vim.list_contains(ts.get_installed(), lang) then
                        start(args.buf, lang)
                    elseif vim.list_contains(ts.get_available(), lang) then
                        -- аналог auto_install из master
                        ts.install(lang):await(function()
                            vim.schedule(function() start(args.buf, lang) end)
                        end)
                    end
                end,
            })
        end
    }
}
