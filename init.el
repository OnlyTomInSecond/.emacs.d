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

;; ---- 启用 package-quickstart ----------------------------------------
;; quickstart 把"扫描 elpa/ 下每个包的 -pkg.el + -autoloads.el、再解析三个
;; archive-contents（约 800 条）"换成"加载一个预编译的缓存文件"，实测
;; package-initialize 144ms -> 25ms。装/删包时 Emacs 会自动刷新缓存。
;;
;; 两个必须踩准的点：
;;
;; 1. 缓存文件必须在 package-activate-all 之前指定。Emacs 29+ 的默认值是
;;    ~/.emacs.d/package-quickstart.el（`locate-user-emacs-file'），而
;;    no-littering 直到 init.el 里才加载、它给出的 var/package-quickstart.el
;;    重定向对本次启动已经太晚。根目录下那份过期缓存只包含 no-littering 的
;;    autoload，于是其余包全部没有注册：dracula 找不到主题文件、
;;    global-corfu-mode 未定义、vertico-mode 未定义……
;;
;; 2. 只调 `package-activate-all'，不要调 `package-initialize'。后者会额外做
;;    package-load-all-descriptors（4.5ms）、package-read-all-archive-contents
;;    （8.5ms）和 package--build-compatibility-table（18ms），并连带 require
;;    package.el -> eieio -> auth-source -> url-parse（约 80ms）。这些数据只在
;;    安装/升级包时才需要，交给 package.el 的 autoload 按需加载即可。
(setq package-quickstart t
      package-quickstart-file (expand-file-name "var/package-quickstart.el"
                                                user-emacs-directory))
(package-activate-all)

;; Keep ~/.emacs.d/ clean。尽快加载：把 backup / auto-save / 各类 state 文件
;; 重定向到 var/ 与 etc/。
(require 'no-littering)

;; 禁用 custom-file，避免 Customize 接口意外覆盖配置
(setq custom-file nil)
;; 完全阻止 Emacs 写入任何 custom 设置
(advice-add 'custom-save-all :override #'ignore)

;; use-package 编译时设置
(eval-when-compile
  (require 'use-package))

(setq use-package-enable-imenu-support t)
;; 所有 `:ensure t' 退化为"已安装就当它存在"的空操作：配置启动时不该去
;; require package.el 判断/安装包（那是 M-x package-install 的事）。
(setq use-package-ensure-function #'ignore)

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
