;; -*- lexical-binding: t -*-

;;; init_base --- editing defaults and minibuffer behaviour.

(setq use-dialog-box nil
      use-file-dialog nil)

;; Relative line numbers: enabled on idle so startup doesn't pay for
;; font-lock + line-number rendering of the initial buffers.
(run-with-idle-timer 0.5 nil #'global-display-line-numbers-mode)

;; No tooltips; show help in the minibuffer instead.
(tooltip-mode -1)

;; No backup / auto-save / lock files.
(setq make-backup-files nil
      auto-save-default nil
      create-lockfiles nil)

;; Auto-save less often (defaults are 300 / 30).
(setq auto-save-interval 500
      auto-save-timeout 30)

;; ============================================================
;; Performance
;; ============================================================
;; Larger pipe buffer speeds up LSP traffic.
(setq read-process-output-max (* 4 1024 1024))

;; Skip redisplay-time fontification while typing.
(setq redisplay-skip-fontification-on-input t)

;; Cheaper scrolling for large buffers.
(setq fast-but-imprecise-scrolling t
      mouse-wheel-progressive-speed nil)

;; Don't compact font caches on GC (costly, and rarely worth it interactively).
(setq inhibit-compacting-font-caches t)

;; Long-line handling (built in since Emacs 29).
(setq long-line-threshold 500
      large-hscroll-threshold 2000)

;; 50MB before warning about large files.
(setq large-file-warning-threshold (* 50 1024 1024))

;; Trim history to keep memory use low.
(setq history-length 200
      history-delete-duplicates t
      message-log-max 200)

(use-package emacs
  :custom
  (tab-width 4)
  ;; TAB cycles completions (see `completion-cycle-threshold' below).
  (tab-always-indent 'complete)
  ;; Emacs 30+: use `cape-dict' instead of ispell in `completion-at-point'.
  (text-mode-ispell-word-completion nil)
  ;; No blinking cursor.
  (blink-cursor-mode nil)
  ;; Disable automatic vertical scrolling for tall lines.
  (auto-window-vscroll nil)
  ;; Paste at point rather than at the mouse cursor.
  (mouse-yank-at-point t)
  ;; No bell.
  (ring-bell-function 'ignore)
  ;; Auto-pair brackets.
  (electric-pair-mode 1)
  ;; Hide commands in M-x that don't apply to the current mode.
  (read-extended-command-predicate #'command-completion-default-include-p))

;; y/n instead of yes/no.
(setq use-short-answers t)

;; GUI-only: a font spec is meaningless (and errors) in batch/terminal.
(when (display-graphic-p)
  (set-frame-font (font-spec :family "Monospace" :size 16)))

;; Alt+Up/Down to move lines/regions around.
(use-package move-dup
  :ensure t
  :hook (after-init . global-move-dup-mode))

(use-package minibuffer
  :custom
  (completion-auto-help t)
  (completion-show-help nil)
  (minibuffer-depth-indicate-mode t)
  (minibuffer-electric-default-mode t)
  (minibuffer-follows-selected-frame nil)
  (completion-ignore-case t)
  (read-buffer-completion-ignore-case t)
  (read-file-name-completion-ignore-case t))

;; UTF-8 everywhere.
(set-language-environment "UTF-8")
(set-default-coding-systems 'utf-8)

(provide 'init_base)
;;; init_base.el ends here

;;; Local Variables:
;;; no-byte-compile: t
;;; End:
