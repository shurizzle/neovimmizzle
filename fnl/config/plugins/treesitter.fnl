(fn headless? []
  (. (require :config.platform) :is :headless))

(fn add-parsers []
  (let [parsers (require :nvim-treesitter.parsers)]
    (set parsers.prolog
         {:install_info {:url "https://github.com/Rukiza/tree-sitter-prolog"
                         :revision :ee1c64cc15e96430c51914dfee7ca205159b0586}})
    (set parsers.pezzo
         {:install_info {:url "https://github.com/shurizzle/tree-sitter-pezzo"
                         :revision :782d4b528ed5b8d21909ff2c174c595f8dd02d09}})
    (set parsers.lean
         {:install_info {:url "https://github.com/Julian/tree-sitter-lean"
                         :branch :main
                         :queries :queries}})))

(fn init []
  ;; nvim-treesitter (main) fires this before every install/update.
  (vim.api.nvim_create_autocmd :User
                               {:pattern :TSUpdate :callback add-parsers}))

(fn build []
  (add-parsers)
  (let [task ((. (require :nvim-treesitter) :update))]
    (when (headless?)
      (task:wait 300000))))

(fn start [buf lang ft]
  (when (pcall vim.treesitter.start buf lang)
    (when (not= ft :yaml)
      (set vim.bo.indentexpr "v:lua.require'nvim-treesitter'.indentexpr()"))
    (when (= ft :org)
      (set vim.bo.syntax :on))
    true))

(fn attach [ts buf ft]
  (let [lang (vim.treesitter.language.get_lang ft)]
    (when (and lang (not= lang :comment))
      ;; check installed, not just startable: a stray parser on the rtp
      ;; would start without the queries that install copies to site/
      (if (vim.tbl_contains (ts.get_installed) lang)
          (start buf lang ft)
          (when (vim.tbl_contains (ts.get_available) lang)
            ;; async install, then start on the still-valid buffer
            (: (ts.install lang) :await
               (fn []
                 (when (vim.api.nvim_buf_is_valid buf)
                   (vim.api.nvim_buf_call buf (fn []
                                                (start buf lang ft)))))))))))

(fn config []
  (add-parsers)
  (let [ts (require :nvim-treesitter)]
    (ts.setup {})
    (vim.api.nvim_create_autocmd :FileType
                                 {:group (vim.api.nvim_create_augroup :config-treesitter
                                                                      {:clear true})
                                  :callback (fn [args]
                                              (attach ts args.buf args.match))}))
  (vim.api.nvim_create_autocmd :FileType
                               {:pattern :prolog
                                :command "setlocal foldenable foldmethod=marker"})
  ((. (require :nvim-treesitter-textobjects) :setup) {:select {:lookahead true}})
  (let [select (. (require :nvim-treesitter-textobjects.select)
                  :select_textobject)]
    (each [lhs query (pairs {:af "@function.outer"
                             :if "@function.inner"
                             :ac "@class.outer"
                             :ic "@class.inner"})]
      (vim.keymap.set [:x :o] lhs (fn [] (select query :textobjects))))))

{:lazy false
 :deps :nvim-treesitter/nvim-treesitter-textobjects
 : init
 : build
 : config}
