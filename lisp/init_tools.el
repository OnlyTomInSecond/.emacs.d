;; -*- lexical-binding: t -*-

;;; init_tools --- Projects and Git.

;; Project support is built into Emacs (`project.el', `C-x p'), so the
;; external `projectile' package is not needed. The only thing taken from it
;; is the `C-c p' prefix, kept as an alias so the existing muscle memory works.
(use-package project
  :custom
  ;; Show the project name in the mode line (part of the default mode line
  ;; since Emacs 30).
  (project-mode-line t)
  :config
  (keymap-set global-map "C-c p" project-prefix-map))

(use-package magit
  :ensure t
  :bind ("C-x g" . magit-status)
  :custom
  (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1)
  :config
  (setq magit-refresh-status-buffer nil
        magit-section-visibility-indicators nil))

(provide 'init_tools)
;;; init_tools.el ends here

;;; Local Variables:
;;; no-byte-compile: t
;;; End: