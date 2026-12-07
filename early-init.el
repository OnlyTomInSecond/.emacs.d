;; -*- lexical-binding: t -*-

;; ============================================================
;; early-init.el — runs before GUI setup, so it is the place for
;; startup-only cost that must be paid before frame creation.
;; ============================================================

;; Raise the GC threshold for the duration of startup. `emacs-startup-hook'
;; restores sensible values once everything is loaded.
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

;; Required: startup.el would otherwise call `package-activate-all' before
;; init.el gets a chance to set `package-quickstart-file', which both pays the
;; slow activation path and leaves `package-activated-list' populated so that
;; init.el's quickstart load is skipped.
(setq package-enable-at-startup nil)

;; Disable native-comp async warnings; comp-run.el is not loaded yet and async
;; compilation only happens after startup.
(with-eval-after-load 'comp-run
  (setq native-comp-async-report-warnings-errors nil))

;; URL settings for the ELPA mirrors. Both variables live in the url package, so
;; defer instead of pulling url -> eieio -> auth-source into startup (~50ms).
(with-eval-after-load 'url-vars
  (setq url-gateway-method 'native))
(with-eval-after-load 'url-queue
  (setq url-queue-timeout 30))

;; Skip the splash/help screen, site-wide defaults and X resources.
;; (`inhibit-splash-screen' is an obsolete alias of `inhibit-startup-screen'.)
(setq inhibit-startup-screen t
      inhibit-default-init t
      inhibit-x-resources t)

;; Avoid an extra frame resize during startup.
(setq frame-inhibit-implied-resize t)

;; Hide menu/tool/scroll bars without calling the minor modes.
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;; Clear the file-name handlers while loading, and restore them once startup
;; is done (each handler costs a regexp match per file operation).
(defvar my--early-init-file-name-handler-alist file-name-handler-alist)
(setq file-name-handler-alist nil)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq file-name-handler-alist
                  my--early-init-file-name-handler-alist
                  gc-cons-threshold (* 64 1024 1024)
                  gc-cons-percentage 0.1)))

;; One full GC once startup has settled.
(run-with-idle-timer 5 nil #'garbage-collect)

(provide 'early-init)
;;; early-init.el ends here

;;; Local Variables:
;;; no-byte-compile: t
;;; End:
