;; -*- lexical-binding: t -*-

;;; init_ui --- Theme.

;; No :defer here. Deferring :config would register it on after-load while
;; `load-theme' loads dracula-theme.el itself, so every load re-triggered
;; :config and recursed until `max-lisp-eval-depth'. Loading eagerly also
;; avoids a flash of the default theme.
(use-package dracula-theme
  :ensure t
  :config
  (load-theme 'dracula t))

(provide 'init_ui)
;;; init_ui.el ends here

;;; Local Variables:
;;; no-byte-compile: t
;;; End:
