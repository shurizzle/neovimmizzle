(include :config.bootstrap)

(require :config.ft)
(require :config.utils)
(require :config.options)
((. (require :config.colors) :setup))
(require :config.keymaps)
((. (require :config.winbar) :setup))
(vim.api.nvim_create_autocmd :User
                             {:pattern :LazyDone
                              :callback #((. (require :config.lang) :config))})

(require :config.plugins)
