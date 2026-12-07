;; -*- lexical-binding: t -*-

;;; init_text --- Visual line wrapping and Markdown.

;; Wrap long lines; `word-wrap-by-category' nil still breaks English text at
;; word boundaries while allowing breaks between CJK characters.
(global-visual-line-mode 1)

;; Pixel-align org/markdown tables.
(use-package valign
  :ensure t
  :defer 1
  :hook ((markdown-mode org-mode) . valign-mode))

(use-package markdown-mode
  :ensure t
  :defer 1
  :mode ("README\\(?:\\.md\\)?\\'" . gfm-mode)
  :hook (markdown-mode . visual-line-mode)
  :custom
  (markdown-fontify-code-blocks-natively t)
  (markdown-command '("pandoc" "--from=markdown" "--to=html5"))
  ;; Distinguish headings by colour only, not by size.
  (markdown-header-scaling nil))

;; Switch to `so-long-mode' for pathologically long lines. The :custom values
;; apply through `eval-after-load', i.e. when so-long is finally loaded.
(use-package so-long
  :hook (after-init . global-so-long-mode)
  :custom
  (so-long-target-modes '(prog-mode org-mode markdown-mode text-mode))
  (so-long-threshold 500)
  (so-long-max-lines 100))

(provide 'init_text)
;;; init_text.el ends here

;;; Local Variables:
;;; no-byte-compile: t
;;; End:
