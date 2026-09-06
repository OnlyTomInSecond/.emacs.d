;; -*- lexical-binding: t -*-

;; ============================================================
;; 全局长行折行设置
;;   - visual-line-mode: 长行自动折行显示
;;   - word-wrap-by-category nil: 允许在 CJK 字符间折行（英文仍在单词边界折行）
;; ============================================================
(global-visual-line-mode 1)
(setq word-wrap-by-category nil)

;; Pixel alignment for org/markdown tables
(use-package valign
  :ensure t
  :defer 1
  :hook ((markdown-mode org-mode) . valign-mode))

;; The markdown mode
(use-package markdown-mode
  :ensure t
  :defer 1
  :mode ("README\\(?:\\.md\\)?\\'" . gfm-mode)
  :hook (markdown-mode . visual-line-mode)
  :custom
  (markdown-fontify-code-blocks-natively t)
  (markdown-command '("pandoc" "--from=markdown" "--to=html5"))
  ;; 不缩放标题字体大小，仅用颜色区分
  (markdown-header-scaling nil)
  )

;; 长行优化：对于超长行的文件自动启用 so-long-mode
(use-package so-long
  :ensure nil  ;; built-in since Emacs 27
  :defer t
  :hook (after-init . global-so-long-mode)
  :custom
  (so-long-target-modes '(prog-mode org-mode markdown-mode text-mode))
  (so-long-threshold 500)
  (so-long-max-lines 100))

(provide 'init_text)
