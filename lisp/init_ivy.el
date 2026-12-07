;; -*- lexical-binding: t -*-

;;; init_ivy --- Minibuffer completion (vertico + orderless + consult).

(use-package vertico
  :ensure t
  :hook (after-init . vertico-mode)
  :custom
  (vertico-cycle t)
  (vertico-count 8)
  (vertico-resize t)
  ;; Keep the minibuffer below 30% of the frame height.
  (max-mini-window-height 0.3))

(use-package savehist
  :hook (after-init . savehist-mode)
  :custom
  (savehist-autosave-interval 300)
  (savehist-additional-variables '(kill-ring search-ring regexp-search-ring)))

(use-package orderless
  :ensure t
  :defer 0.5
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  ;; `completion-category-overrides' lives here only; buffer completion is
  ;; left to `completion-styles' above.
  (completion-category-overrides '((file (styles partial-completion)))))

(use-package consult
  :ensure t
  :defer 1
  :bind (("C-x b" . consult-buffer))
  :hook (completion-list-mode . consult-preview-at-point-mode)
  :init
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)
  :custom
  ;; Preview only after 0.4s of idle time; the default previews on any key.
  (consult-preview-key '(:debounce 0.4 any))
  :config
  (require 'xref)
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref))

(provide 'init_ivy)
;;; init_ivy.el ends here

;;; Local Variables:
;;; no-byte-compile: t
;;; End:
