;; -*- lexical-binding: t -*-

;; 使用 vertico + orderless + consult

(use-package vertico
  :ensure t
  :hook (after-init . vertico-mode)
  :custom
  (vertico-cycle t)
  (vertico-count 8)
  (vertico-resize t)
  :config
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

;; `xref-show-xrefs-function' / `xref-show-definitions-function' 定义在
;; xref.el（eglot 会加载它），这里先声明，避免加载时 "assignment to free
;; variable" 警告。consult 在 :config 里自己会 require xref，所以用
;; with-eval-after-load 比 :init 里的 setq 更准确。
(defvar xref-show-xrefs-function)
(defvar xref-show-definitions-function)

(use-package consult
  :ensure t
  :defer 1
  :bind (("C-x b" . consult-buffer))
  :hook (completion-list-mode . consult-preview-at-point-mode)
  :init
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)
  :custom
  ;; 原来的 (consult-customize :preview-key ...) 不带任何命令，`consult-customize'
  ;; 展开后不会设置任何东西（实测 consult-preview-key 仍是默认值 'any）。
  ;; 这里直接设全局值：输入停顿 0.4 秒后才预览，避免连续按键时反复开关 buffer。
  (consult-preview-key '(:debounce 0.4 any))
  :config
  (require 'xref)
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref))

(provide 'init_ivy)
