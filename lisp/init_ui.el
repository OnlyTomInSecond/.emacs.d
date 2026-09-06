;; -*- lexical-binding: t -*-

(use-package dracula-theme
  :ensure t
  :config
  ;; 注意：不要在此处写 :defer。若 :config 延迟执行，use-package 会把配置注册到
  ;; after-load，而 (load-theme 'dracula t) 会再次 load dracula-theme.el 这个文件，
  ;; 于是每次加载都重新触发 :config，形成无限递归 (max-lisp-eval-depth)。
  ;; 即时加载也是标准用法，且避免启动时默认主题闪烁。
  (load-theme 'dracula t))

(provide 'init_ui)
;;; init_ui.el ends here
