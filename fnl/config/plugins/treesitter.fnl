(fn init []
  ;; nvim 0.13 dropped `all = false` (handler gets the last node per capture);
  ;; nvim-treesitter master still relies on it. Restore it for opted-in handlers.
  (let [q vim.treesitter.query
        unwrap (fn [h]
                 (fn [captures ...]
                   (let [m {}]
                     (each [k v (pairs captures)]
                       (tset m k (. v (length v))))
                     (h m ...))))
        wrap (fn [orig]
               (fn [name h opts]
                 (orig name
                       (if (and (= :table (type opts)) (= false opts.all))
                           (unwrap h)
                           h)
                       opts)))]
    (set q.add_directive (wrap q.add_directive))
    (set q.add_predicate (wrap q.add_predicate))))

(fn add-parsers []
  (let [config ((. (require :nvim-treesitter.parsers) :get_parser_configs))]
    (set config.prolog {:install_info {:url "https://github.com/Rukiza/tree-sitter-prolog"
                                       :files [:src/parser.c]
                                       :revision :ee1c64cc15e96430c51914dfee7ca205159b0586}
                        :filetype :prolog})
    (set config.pezzo {:install_info {:url "https://github.com/shurizzle/tree-sitter-pezzo"
                                      :files [:src/parser.c]
                                      :revision :782d4b528ed5b8d21909ff2c174c595f8dd02d09}
                       :filetype :pezzo})
    (set config.lean {:install_info {:url "https://github.com/Julian/tree-sitter-lean"
                                     :files [:src/parser.c :src/scanner.c]
                                     :branch :main
                                     :queries :queries}
                      :filetype :lean})))

(fn build []
  (add-parsers)
  (((. (require :nvim-treesitter.install) :update) {:with_sync (. (require :config.platform)
                                                                  :is :headless)})))

(fn config []
  (add-parsers)
  ((. (require :nvim-treesitter.configs) :setup) {:ensure_installed []
                                                  :sync_install (. (require :config.platform)
                                                                   :is :headless)
                                                  :ignore_install [:comment]
                                                  :auto_install true
                                                  :autopairs {:enable true}
                                                  :highlight {:enable true
                                                              :disable []
                                                              :additional_vim_regex_highlighting [:org]}
                                                  :indent {:enable true
                                                           :disable [:yaml]}
                                                  :textobjects {:select {:enable true
                                                                         :lookahead true
                                                                         :keymaps {:af "@function.outer"
                                                                                   :if "@function.inner"
                                                                                   :ac "@class.outer"
                                                                                   :ic "@class.inner"}}}})
  ;; disabling treesitter code folding because it's too slow in nvim 0.12
  ;; (set vim.o.foldenable false)
  ;; (set vim.o.foldmethod :expr)
  ;; (set vim.o.foldexpr "nvim_treesitter#foldexpr()")
  (vim.api.nvim_create_autocmd :FileType
                               {:pattern :prolog
                                :command "setlocal foldenable foldmethod=marker"}))

{:lazy true
 :event :BufReadPre
 :cmd [:TSInstall
       :TSUninstall
       :TSUpdate
       :TSUpdateSync
       :TSInstallInfo
       :TSInstallSync
       :TSInstallFromGrammar]
 :deps :nvim-treesitter/nvim-treesitter-textobjects
 : init
 : build
 : config}
