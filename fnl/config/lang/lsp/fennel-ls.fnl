(local {: bin-or-install : lspconfig} (require :config.lang.util))

;; fennel-ls ignores flsproject fennel-path for `include`: mirror it into
;; FENNEL_PATH for this project's server only.
(fn fennel-path [root]
  (case (io.open (.. root :/flsproject.fnl))
    f (let [src (f:read :*a)
            _ (f:close)
            [ok? cfg] [(((. (require :fennel) :parser) src))]]
        (and ok? (= :table (type cfg)) (. cfg :fennel-path)))))

(fn config [bin]
  (local opts [])
  (set opts.cmd
       (fn [dispatchers config]
         (let [path (and config.root_dir (fennel-path config.root_dir))]
           (vim.lsp.rpc.start [(or bin :fennel-ls)] dispatchers
                              {:cwd config.root_dir
                               :env (when path {:FENNEL_PATH path})}))))
  (lspconfig :fennel_ls opts)
  lspconfig.fennel_ls)

(fn [cb]
  (bin-or-install :fennel-ls (fn [bin]
                               (cb (config bin)))))
