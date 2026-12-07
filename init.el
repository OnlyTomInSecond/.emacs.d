;; -*- lexical-binding: t -*-

;; ============================================================
;; init.el — main configuration
;; ============================================================

;; Frame title
(setq frame-title-format '("%b - Emacs")
      icon-title-format frame-title-format)

;; ELPA mirrors (USTC)
(setq package-archives '(("gnu" . "https://mirrors.ustc.edu.cn/elpa/gnu/")
                         ("melpa" . "https://mirrors.ustc.edu.cn/elpa/melpa/")
                         ("nongnu" . "https://mirrors.ustc.edu.cn/elpa/nongnu/")))

;; ---- package-quickstart ---------------------------------------------
;; Replaces "scan every elpa/**/*-autoloads.el and parse three
;; archive-contents" with "load one precompiled cache file".
;;
;; The cache file must be set *before* `package-activate-all', otherwise
;; the default ~/.emacs.d/package-quickstart.el is used, which (having
;; been generated before no-littering moved it) only contains
;; no-littering's autoloads and leaves every other package unregistered.
;;
;; Only `package-activate-all' is called, never `package-initialize': the
;; latter also loads descriptors, archive contents and the compatibility
;; table (~30ms) plus package.el -> eieio -> auth-source -> url-parse,
;; none of which are needed just to activate an already-installed package.
(setq package-quickstart t
      package-quickstart-file (expand-file-name "var/package-quickstart.el"
                                                user-emacs-directory))
(make-directory (file-name-directory package-quickstart-file) t)
(package-activate-all)

;; Never let Customize write settings back into the config.
(setq custom-file nil)
(advice-add 'custom-save-all :override #'ignore)

;; use-package ships with Emacs; no :ensure is needed for it.
(require 'use-package)
(setq use-package-enable-imenu-support t)

;; Prefer a non-stale .el when a stray .elc is older. `:ensure' is not
;; recorded in byte-compiled output (use-package installs at compile time
;; instead), so loading a stale .elc silently disables package installation
;; and breaks startup. The init_*.el modules also set `no-byte-compile'.
(setq load-prefer-newer t)

;; Keep ~/.emacs.d/ clean: redirect backup/auto-save/state files to var/
;; and etc/. `:ensure' (not `require') so that a fresh machine installs it
;; instead of aborting startup with "Cannot open load file".
(use-package no-littering :ensure t)

(add-to-list 'load-path (expand-file-name "lisp/" user-emacs-directory))

;; ============================================================
;; Feature modules
;; ============================================================
(require 'init_base)
(require 'init_ui)
(require 'init_ivy)
(require 'init_tools)
(require 'init_text)
(require 'init_lsp)

;; ============================================================
;; Report startup time
;; ============================================================
(add-hook 'emacs-startup-hook
          (lambda ()
            (message "Emacs ready in %s with %d GCs"
                     (emacs-init-time) gcs-done)))

;;; Local Variables:
;;; no-byte-compile: t
;;; End:
