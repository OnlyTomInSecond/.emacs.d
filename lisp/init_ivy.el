;; -*- lexical-binding: t -*-

;; 使用 vertico + orderless + consult

(use-package vertico
  :ensure t
  :hook (after-init . vertico-mode)
  :custom
  (vertico-cycle t)
  (vertico-count 8)        ;; 最多显示 10 个候选
  (vertico-resize t)        ;; 自动适应候选数量
  :config
  ;; 注意：新版 vertico 已经没有 `vertico-buffer-display-delay' 这个变量了
  ;; （缓冲区分发现在是 `vertico-buffer-display-action'），原来的 setq 是死代码。
  ;; minibuffer 最大高度不超过 frame 高度的 30%
  (setq max-mini-window-height 0.3))

(use-package savehist
  :ensure t
  :hook (after-init . savehist-mode)
  :custom
  (savehist-autosave-interval 300)
  (savehist-additional-variables '(kill-ring search-ring regexp-search-ring))
  )

(use-package orderless
  :ensure t
  :defer 0.5
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  ;; completion-category-overrides 在此集中维护；
  ;; buffer 类别不覆盖，默认走上面的 completion-styles (orderless basic)
  (completion-category-overrides '((file (styles partial-completion))))
  )

(use-package consult
  :ensure t
  :defer 1
  :bind (("C-x b" . consult-buffer))
  :hook (completion-list-mode . consult-preview-at-point-mode)
  :init
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)
  :config
  ;; xref 的这两个变量定义在 xref.el 里，等 consult（及其依赖）加载完再赋值，
  ;; 避免加载时 "assignment to free variable" 警告。
  (require 'xref)
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  ;; 原来的 (consult-customize :preview-key ...) 一个命令都没给，展开后什么也
  ;; 不设置（实测 consult-preview-key 仍是默认的 'any）。这里直接设全局值：
  ;; 输入停顿 0.4 秒后再预览，避免连续按键时反复开关 buffer。
  (setq consult-preview-key '(:debounce 0.4 any)))

(provide 'init_ivy)
