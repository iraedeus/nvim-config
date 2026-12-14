return {
    {
        'neovim/nvim-lspconfig',
        config = function()
            -- nvim-lspconfig теперь только поставляет конфиги (lsp/*.lua),
            -- настройка идёт через встроенные vim.lsp.config / vim.lsp.enable (nvim 0.11+).

            vim.diagnostic.config({
                virtual_text = true
            })

            -- Клавиши для любого LSP-клиента. Буферные, чтобы перекрыть
            -- встроенные дефолты nvim (K -> vim.lsp.buf.hover), а `nowait` у `gr`
            -- убирает задержку из-за встроенных grr/grn/gra/gri/grt.
            vim.api.nvim_create_autocmd('LspAttach', {
                group = vim.api.nvim_create_augroup('user_lsp_keys', { clear = true }),
                callback = function(args)
                    local function map(lhs, rhs, desc)
                        vim.keymap.set('n', lhs, rhs, { buffer = args.buf, nowait = true, desc = desc })
                    end
                    map('<leader>rn', '<cmd>Lspsaga rename<CR>', 'LSP rename')
                    map('K', '<cmd>Lspsaga hover_doc<CR>', 'LSP saga hover docs')
                    map('gr', '<cmd>Lspsaga finder<CR>', 'LSP saga references')
                end,
            })

            vim.lsp.config('lua_ls', {
                settings = {
                    Lua = {
                        diagnostics = {
                            globals = { 'vim' }
                        }
                    }
                }
            })

            -- ######
            -- PYTHON
            -- ######

            vim.lsp.config('pyright', {
                settings = {
                    python = {
                        analysis = {
                            diagnosticMode = "workspace",
                        }
                    }
                }
            })

            -- ######
            -- GOLANG
            -- ######

            vim.lsp.config('gopls', {
                settings = {
                    gopls = {
                        analyses = {
                            unusedparams = true,
                        },
                        staticcheck = true,
                        gofumpt = true,
                    },
                },
            })

            local servers = { 'lua_ls', 'clangd', 'texlab', 'pyright' }
            -- gopls требует бинарник `go` в PATH, иначе падает при каждом открытии .go
            if vim.fn.executable('go') == 1 then
                table.insert(servers, 'gopls')
            end
            vim.lsp.enable(servers)

            vim.api.nvim_create_autocmd("BufWritePre", {
                pattern = "*.go",
                callback = function(args)
                    local client = vim.lsp.get_clients({ bufnr = args.buf, name = 'gopls' })[1]
                    if not client then return end
                    local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
                    params.context = { only = { "source.organizeImports" } }
                    local result = vim.lsp.buf_request_sync(args.buf, "textDocument/codeAction", params, 1000)
                    for cid, res in pairs(result or {}) do
                        for _, r in pairs(res.result or {}) do
                            if r.edit then
                                local enc = (vim.lsp.get_client_by_id(cid) or {}).offset_encoding or "utf-16"
                                vim.lsp.util.apply_workspace_edit(r.edit, enc)
                            end
                        end
                    end
                    vim.lsp.buf.format({ bufnr = args.buf, async = false })
                end
            })
        end,
    },
}
