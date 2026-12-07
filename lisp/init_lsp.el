;; -*- lexical-binding: t -*-

;;; init_lsp --- Completion popup, eglot, tree-sitter, formatting.

(use-package corfu
  :ensure t
  :defer 1
  :bind
  (:map corfu-map
        ("TAB" . corfu-next)
        ("S-TAB" . corfu-previous)
        ("s-SPC" . corfu-insert-separator))
  :custom
  (corfu-cycle t)
  (corfu-quit-at-boundary nil)
  (corfu-quit-no-match 'separator)
  (corfu-preview-current nil)
  (corfu-preselect 'insert)
  (corfu-on-exact-match nil)
  ;; `global-corfu-mode' must run after corfu is loaded; in :init it would be
  ;; called while the function is still void.
  :config
  (global-corfu-mode 1))

;; Swap M-/ and C-M-/.
(use-package dabbrev
  :defer 1
  :bind (("M-/" . dabbrev-completion)
         ("C-M-/" . dabbrev-expand))
  :config
  (add-to-list 'dabbrev-ignored-buffer-regexps "\\` ")
  (add-to-list 'dabbrev-ignored-buffer-modes 'doc-view-mode)
  (add-to-list 'dabbrev-ignored-buffer-modes 'pdf-view-mode)
  (add-to-list 'dabbrev-ignored-buffer-modes 'tags-table-mode))

;; ======================================================================
;; eglot (built in since Emacs 29)
;;
;; Not required at startup: eglot pulls in ert/backtrace/debug, compile/comint,
;; diff-mode and tree-widget (~100ms). Configuration lives in
;; `with-eval-after-load' so it applies when a code file first activates eglot.
(with-eval-after-load 'eglot
  (setq eglot-server-programs
        (append '(((c-mode c-ts-mode c++-mode c++-ts-mode c-or-c++-mode
                    c-or-c++-ts-mode)
                   . ("bash" "/home/whh/.emacs.d/bin/ccls.sh"))
                  ((python-mode python-ts-mode)
                   . ("bash" "/home/whh/.emacs.d/bin/ty.sh")))
                eglot-server-programs)
        eglot-send-changes-idle-time 0.5
        eglot-ignored-server-capabilities
        '(:documentOnTypeFormattingProvider
          :inlayHintProvider)))

(defun my/maybe-eglot-ensure ()
  "Start eglot in `prog-mode' buffers.
Skip Emacs Lisp derived modes (including *scratch*) and the minibuffer;
otherwise startup would launch an LSP for *scratch* and drag eglot's whole
dependency chain into the startup path."
  (unless (or (derived-mode-p 'emacs-lisp-mode)
              (minibufferp))
    (eglot-ensure)))

(add-hook 'prog-mode-hook #'my/maybe-eglot-ensure)

(use-package hideshow
  :hook (prog-mode . hs-minor-mode))

;; ============================================================
;; tree-sitter
;; ============================================================
;; Emacs 31 has everything `treesit-auto' used to provide, so the external
;; package is not needed:
;;   `treesit-enabled-modes'      remaps `c-mode' -> `c-ts-mode' etc. by
;;                                populating `major-mode-remap-alist'.
;;   `treesit-auto-install-grammar'  installs a missing grammar on demand
;;                                (was `treesit-auto-install').
;;   `treesit-major-mode-remap-alist' is the table of known ts modes.
;; `t' enables every tree-sitter mode Emacs ships. Grammar URLs come from
;; `treesit-language-source-alist', populated by each ts-mode module itself.
(setq treesit-enabled-modes t
      treesit-auto-install-grammar 'ask
      treesit-font-lock-level 4)

;; `treesit-enabled-modes' only takes effect through its :set function, so it
;; must be applied with `custom-set-variables' (or Custom) rather than `setq'.
;; Note: no-littering rewrites `treesit-auto-install-grammar' from `ask' to
;; `ask-dir' so grammars land in var/treesit rather than ~/.emacs.d/tree-sitter;
;; that is intentional, hence only `ask' is set here.
(custom-set-variables '(treesit-enabled-modes t))

;; `c-ts-mode-indent-offset' is obsolete since 31 (renamed to
;; `c-ts-indent-offset'); `c-ts-indent-offset' does not exist before 31.
;; `with-no-warnings' silences the obsolete-variable warning on 31+.
(with-eval-after-load 'c-ts-mode
  (setq c-ts-mode-indent-style 'linux)
  (with-no-warnings
    (if (boundp 'c-ts-indent-offset)
        (setq c-ts-indent-offset 4)
      (setq c-ts-mode-indent-offset 4))))

;; ============================================================
;; Formatting
;; ============================================================
;; Apheleia runs formatters asynchronously and preserves point, unlike the
;; synchronous `format-all'. Its `apheleia-mode-alist' already maps these modes
;; to a formatter; only the project-specific clang-format style and the
;; yapf/shfmt/astyle flags used here differ, so the custom entries are *prepended*
;; (never replacing Apheleia's 190+ built-in formatter definitions).
;;
;; Both variables live in `apheleia-formatters.el', not `apheleia.el', so the
;; setup must wait for that feature; `:custom' with `:defer' would run before the
;; variables exist and silently do nothing.
(with-eval-after-load 'apheleia-formatters
  (setq apheleia-formatters
        (append
         '((clang-format-project . ("clang-format"
                                    "--style=file:/home/whh/.emacs.d/configs/clang-format"))
           (yapf-google . ("yapf" "--style" "google"))
           (shfmt-4 . ("shfmt" "-i" "4" "-ci"))
           (astyle-java . ("astyle" "--mode=java")))
         apheleia-formatters)
        apheleia-mode-alist
        (append
         '((c-mode . clang-format-project)
           (c-ts-mode . clang-format-project)
           (c++-mode . clang-format-project)
           (c++-ts-mode . clang-format-project)
           (python-mode . yapf-google)
           (python-ts-mode . yapf-google)
           (sh-mode . shfmt-4)
           (bash-ts-mode . shfmt-4)
           (java-mode . astyle-java)
           (java-ts-mode . astyle-java))
         apheleia-mode-alist)))

(use-package apheleia
  :ensure t
  :defer t
  :hook (after-init . apheleia-global-mode))

(define-key prog-mode-map (kbd "C-M-\\") #'apheleia-format-buffer)

;; Jump to flymake diagnostics, bound in `prog-mode-map` only so M-n/M-p keep
;; their meaning in minibuffer history, occur/grep and eww. flymake.el does not
;; autoload these commands, so `autoload' is used instead of `require' (which
;; would pull in compile/comint/project, ~53ms, for most buffers that never
;; use flymake); the bindings stay usable because autoload registers itself.
(autoload 'flymake-goto-next-error "flymake" nil t)
(autoload 'flymake-goto-prev-error "flymake" nil t)
(define-key prog-mode-map (kbd "M-n") #'flymake-goto-next-error)
(define-key prog-mode-map (kbd "M-p") #'flymake-goto-prev-error)

(provide 'init_lsp)
;;; init_lsp.el ends here

;;; Local Variables:
;;; no-byte-compile: t
;;; End:
