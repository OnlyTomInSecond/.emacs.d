;; -*- lexical-binding: t -*-

(use-package corfu
  :ensure t
  :defer 1
  :bind
  (:map corfu-map
        ("TAB" . corfu-next)          ;; TAB 循环下一个候选项
        ("S-TAB" . corfu-previous)    ;; S-TAB 循环上一个
        ("s-SPC" . corfu-insert-separator))
  :custom
  (corfu-cycle t)                 ;; Enable cycling for `corfu-next/previous'
  (corfu-quit-at-boundary nil)    ;; Never quit at completion boundary
  (corfu-quit-no-match 'separator);; Never quit, even if there is no match
  (corfu-preview-current nil)     ;; Disable current candidate preview
  (corfu-preselect 'insert)       ;; Preselect the prompt
  (corfu-on-exact-match nil)      ;; Configure handling of exact matches
  ;; `global-corfu-mode' 是 autoload 的，必须在 :config 里调用：
  ;; 放到 :init 会在 corfu 还没加载时执行，直接 void-function。
  :config
  (global-corfu-mode 1))

;; Use Dabbrev with Corfu!
(use-package dabbrev
  ;; Swap M-/ and C-M-/
  :defer 1
  :bind (("M-/" . dabbrev-completion)
         ("C-M-/" . dabbrev-expand))
  :config
  (add-to-list 'dabbrev-ignored-buffer-regexps "\\` ")
  ;; Since 29.1, use `dabbrev-ignored-buffer-regexps' on older.
  (add-to-list 'dabbrev-ignored-buffer-modes 'doc-view-mode)
  (add-to-list 'dabbrev-ignored-buffer-modes 'pdf-view-mode)
  (add-to-list 'dabbrev-ignored-buffer-modes 'tags-table-mode))

;; ======================================================================
;; eglot
;; Language Server (eglot - builtin since v29)
;;
;; 不要让 eglot 在启动时被 require：实测 eglot 会拉进 ert/backtrace/debug、
;; compile/comint、diff-mode、tree-widget 等，约 100ms。这里把 hook 和
;; `eglot-server-programs' 的修改全部放进 `with-eval-after-load'，
;; 真正打开代码文件、eglot 自动加载时才生效。
;;; byte-compile 需要的变量声明（运行时由对应的包提供）
(defvar eglot-server-programs)
(defvar eglot-send-changes-idle-time)
(defvar eglot-ignored-server-capabilities)

(with-eval-after-load 'eglot
  (setq eglot-server-programs
        (append '(
                  ((c-mode c-ts-mode c++-mode c++-ts-mode c-or-c++-mode c-or-c++-ts-mode)
                   . ("bash" "/home/whh/.emacs.d/bin/ccls.sh"))
                  ((python-mode python-ts-mode) . ("bash" "/home/whh/.emacs.d/bin/ty.sh"))
                  )
                eglot-server-programs))
  ;; Eglot 性能优化
  (setq eglot-send-changes-idle-time 0.5        ;; 减少高频变更发送
        eglot-ignored-server-capabilities
        '(:documentOnTypeFormattingProvider     ;; 关闭输入时格式化
          :inlayHintProvider                    ;; 关闭 inline hints 提升渲染性能
          )))

(defun my/maybe-eglot-ensure ()
  "在 prog-mode 里启动 eglot。
跳过 emacs-lisp 派生模式（包括 `lisp-interaction-mode' 的 *scratch*）与 minibuffer，
否则启动时就会为 *scratch* 启一个 LSP，把 eglot 整条依赖链拉进启动路径。"
  (unless (or (derived-mode-p 'emacs-lisp-mode)
              (minibufferp))
    (eglot-ensure)))

(add-hook 'prog-mode-hook #'my/maybe-eglot-ensure)

;; Enable Code Folding
(use-package hideshow
  :ensure nil  ;; built-in
  :defer t
  :hook (prog-mode . hs-minor-mode)
  )


;; ============================================================
;; tree-sitter
;; ============================================================
;; `treesit' 只在支持 tree-sitter 的 Emacs 上才提供
(when (fboundp 'treesit-available-p)
  (require 'treesit nil t)
  (when (treesit-available-p)
    (setq treesit-language-source-alist
          '((bash       . ("https://github.com/tree-sitter/tree-sitter-bash"))
            (c          . ("https://github.com/tree-sitter/tree-sitter-c"))
            (cpp        . ("https://github.com/tree-sitter/tree-sitter-cpp"))
            (cmake      . ("https://github.com/uyha/tree-sitter-cmake"))
            (elisp      . ("https://github.com/Wilfred/tree-sitter-elisp"))
            (java       . ("https://github.com/tree-sitter/tree-sitter-java.git"))
            (make       . ("https://github.com/alemuller/tree-sitter-make"))
            (markdown   . ("https://github.com/MDeiml/tree-sitter-markdown" nil "tree-sitter-markdown/src"))
            (org        . ("https://github.com/milisims/tree-sitter-org"))
            (python     . ("https://github.com/tree-sitter/tree-sitter-python"))
            (rust       . ("https://github.com/tree-sitter/tree-sitter-rust"))
            ))))

;; treesit-auto：延迟到第一次打开真正的代码文件时才启用
(defun my/enable-treesit-auto-once ()
  (when (and (derived-mode-p 'prog-mode)
             buffer-file-name)
    (remove-hook 'prog-mode-hook #'my/enable-treesit-auto-once)
    (require 'treesit-auto)
    (setq treesit-auto-langs '(c cpp cmake python elisp java rust)
          treesit-font-lock-level 4)
    (treesit-auto-add-to-auto-mode-alist 'all)
    (global-treesit-auto-mode 1)))

(add-hook 'prog-mode-hook #'my/enable-treesit-auto-once)

;; Emacs 31 起 `c-ts-mode-indent-offset' 被重命名为 `c-ts-indent-offset'；
;; 两者都在 c-ts-mode.el 里定义，所以必须等它加载后再 setq。
(defvar c-ts-mode-indent-style)
(defvar c-ts-indent-offset)
(defvar c-ts-mode-indent-offset)
(with-eval-after-load 'c-ts-mode
  (setq c-ts-mode-indent-style 'linux)
  (if (boundp 'c-ts-indent-offset)
      (setq c-ts-indent-offset 4)
    (setq c-ts-mode-indent-offset 4)))

(use-package treesit-auto
  :ensure t
  :defer t
  :custom
  (treesit-auto-install 'prompt))


;; ============================================================
;; Code format
;; ============================================================
;; `format-all-formatters' 是 defvar-local，只在 format-all 里定义；
;; 放到 :config（即 format-all 加载之后）才会生效——原来写在 :config 里是
;; 对的，但 `:ensure t' + `:defer t' 让它只在首次格式化时才生效，
;; 这里显式声明并保持 :config，避免加载时的 free variable 警告。
(use-package format-all
  :ensure t
  :defer t
  :config
  (setq-default format-all-formatters
                '(
                  ("C" (clang-format "--style=file:/home/whh/.emacs.d/configs/clang-format"))
                  ("C++" (clang-format "--style=file:/home/whh/.emacs.d/configs/clang-format"))
                  ("Python" (yapf "--style" "google"))
                  ("Shell" (shfmt "-i" "4" "-ci"))
                  ("Java" (astyle "--mode=java"))
                  ("CMake" (cmake-format))
                  ))
  :bind (
         ("C-M-\\" . format-all-region)
         ))

;; flymake 错误跳转：只绑定到 prog-mode-map（而非全局），
;; 避免劫持 M-n/M-p 在 minibuffer 历史、occur/grep、eww 等上下文里的原有用途。
;; 用 `autoload' 而不是 `require'：flymake 会连带加载 compile/comint/project
;; （实测 53ms），而大多数 buffer 并不会用到它，按 M-n 时再加载就行。
(autoload 'flymake-goto-next-error "flymake" nil t)
(autoload 'flymake-goto-prev-error "flymake" nil t)
(define-key prog-mode-map (kbd "M-n") #'flymake-goto-next-error)
(define-key prog-mode-map (kbd "M-p") #'flymake-goto-prev-error)

(provide 'init_lsp)
