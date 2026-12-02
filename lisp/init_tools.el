;; -*- lexical-binding: t -*-

(use-package projectile
  :ensure t
  :defer t
  :bind-keymap ("C-c p" . projectile-command-map)
  :hook (after-init . projectile-mode)
  :custom
  ;; 新版 projectile 用 `completing-read'（配 vertico/consult）走 'default，
  ;; 'auto 这个取值已废弃（会触发 warning）。
  (projectile-completion-system 'default)
  ;; 旧版的 `projectile-mode-line' 变量早已移除；现在通过
  ;; `projectile-mode-line-function' 定制 mode-line 内容。
  (projectile-mode-line-function
   (lambda ()
     (let ((name (projectile-project-name)))
       (unless (string= name "-")
         (format " [%s]" name)))))
  ;; (projectile-project-search-path '("~/projects" "~/dev"))
  )

(use-package magit
  :ensure t
  :defer t
  :bind ("C-x g" . magit-status)
  :custom
  (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1)
  :config
  (setq magit-refresh-status-buffer nil
        magit-section-visibility-indicators nil))

(provide 'init_tools)
