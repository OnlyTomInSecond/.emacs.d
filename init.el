;; -*- lexical-binding: t -*-

;; ============================================================
;; init.el — Emacs 主配置文件
;; ============================================================

;; A simple frame title
(setq frame-title-format '("%b - Emacs")
      icon-title-format frame-title-format)

;; ELPA 镜像配置 (中科大镜像)
(setq package-archives '(("gnu" . "https://mirrors.ustc.edu.cn/elpa/gnu/")
                         ("melpa" . "https://mirrors.ustc.edu.cn/elpa/melpa/")
                         ("nongnu" . "https://mirrors.ustc.edu.cn/elpa/nongnu/")))
;; 启用 package-quickstart：已安装包元数据会被缓存，package-initialize 从
;; "全量扫描 elpa/ + 解析 808 条 archive-contents"变成"加载一个缓存文件"。
;; 装/删包时 Emacs 会自动刷新缓存。
;;
;; 必须在 package-initialize 之前显式指定缓存文件：Emacs 29+ 的默认值是
;; ~/.emacs.d/package-quickstart.el（`locate-user-emacs-file'），而
;; no-littering（它把默认值重定向到 var/package-quickstart.el）要等到下面的
;; (require 'no-littering) 才加载，那时 package-initialize 早已执行完。
;; 结果就是读到了根目录下那份过期缓存——里面只有 no-littering 的 autoload，
;; 于是其余包全都没注册：dracula 找不到主题文件、global-corfu-mode 未定义。
(setq package-quickstart t
      package-quickstart-file (expand-file-name "var/package-quickstart.el"
                                                user-emacs-directory))
(package-initialize)

;; use-package 编译时设置
(eval-when-compile
  (require 'use-package))

;; use-package 默认值已足够：本配置各包均显式写明 :defer
(setq use-package-enable-imenu-support t)

;; Keep ~/.emacs.d/ clean.
(use-package no-littering
  :ensure t)
(require 'no-littering)

;; 禁用 custom-file，避免 Customize 接口意外覆盖配置
(setq custom-file nil)
;; 完全阻止 Emacs 写入任何 custom 设置
(advice-add 'custom-save-all :override #'ignore)
(add-to-list 'load-path (expand-file-name "lisp/" user-emacs-directory))

;; ============================================================
;; 加载各个功能模块
;; ============================================================
(require 'init_base)
(require 'init_ui)
(require 'init_ivy)
(require 'init_tools)
(require 'init_text)
(require 'init_lsp)

;; ============================================================
;; 启动后报告启动耗时
;; ============================================================
(add-hook 'emacs-startup-hook
          (lambda ()
            (message "Emacs ready in %s with %d GCs"
                     (emacs-init-time) gcs-done)))
