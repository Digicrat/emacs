;; Workspace organization & Navigation (including eyebrowse, bookmarks, session management, and window re-arrangement

;; Tramp-mode - allow simpler syntax to navigate/open tramp buffers
(customize-set-variable 'tramp-syntax 'simplified)

;; Package to easily rearrange splits in a frame (ie: rotate a split)
(use-package transpose-frame :ensure t);


;; eyebrowse-mode
(use-package eyebrowse :ensure t
  :config
  (eyebrowse-mode t)
  )

;; Bookmarks Feature
(use-package bm :ensure t
  :config

  ;; Boookmarks in margin
  (global-set-key (kbd "<left-fringe> <mouse-5>") 'bm-next-mouse)
  (global-set-key (kbd "<left-fringe> <mouse-4>") 'bm-previous-mouse)
  (global-set-key (kbd "<left-fringe> <mouse-1>") 'bm-toggle-mouse)
  (setq bm-marker 'bm-marker-right) ;; Do we want this?

  ;; Bookmarks style configuration
  (setq bm-highlight-style 'bm-highlight-only-line)

  ;; Bookmarks (TextPad / M$ Visual Studio style) key setup.
  (global-set-key (kbd "<C-f2>") 'bm-toggle)
  (global-set-key (kbd "<f2>") 'bm-next)
  (global-set-key (kbd "<S-f2>") 'bm-previous)
  (global-set-key (kbd "<M-f2>") 'bm-bookmark-show-annotation) ;; Maybe change from Meta to Cmd?
  (global-set-key (kbd "<M-S-f2>") 'bm-bookmark-annotate)
  (global-set-key (kbd "<A-f2>") 'bm-show-all)

  ;; Bookmark bindings for cases where F-keys don't work reliably
  (global-set-key (kbd "M-O j") 'bm-toggle)  ; Mac Num * key
  (global-set-key (kbd "M-O k") 'bm-next) ; Mac Num +
  (global-set-key (kbd "M-O m") 'bm-previous); Mac Num -
  (global-set-key (kbd "M-O M") 'bm-bookmark-annotate); Mac Num Enter
  (global-set-key (kbd "M-O n") 'bm-bookmark-show-annotation); Mac Num -

  ;;; Setup bookmark persistence
  ;; save bookmarks
  (setq-default bm-buffer-persistence t)

  ;; Loading the repository from file when on start up.
  (add-hook 'after-init-hook 'bm-repository-load)

  ;; Saving bookmarks
  (add-hook 'kill-buffer-hook #'bm-buffer-save)

  ;; Saving the repository to file when on exit.
  ;; kill-buffer-hook is not called when Emacs is killed, so we
  ;; must save all bookmarks first.
  (add-hook 'kill-emacs-hook #'(lambda nil
                                 (bm-buffer-save-all)
                                 (bm-repository-save)))

  ;; The `after-save-hook' is not necessary to use to achieve persistence,
  ;; but it makes the bookmark data in repository more in sync with the file
  ;; state.
  (add-hook 'after-save-hook #'bm-buffer-save)

  ;; Restoring bookmarks
  (add-hook 'find-file-hooks   #'bm-buffer-restore)
  (add-hook 'after-revert-hook #'bm-buffer-restore)

  ;; The `after-revert-hook' is not necessary to use to achieve persistence,
  ;; but it makes the bookmark data in repository more in sync with the file
  ;; state. This hook might cause trouble when using packages
  ;; that automatically reverts the buffer (like vc after a check-in).
  ;; This can easily be avoided if the package provides a hook that is
  ;; called before the buffer is reverted (like `vc-before-checkin-hook').
  ;; Then new bookmarks can be saved before the buffer is reverted.
  ;; Make sure bookmarks is saved before check-in (and revert-buffer)
  (add-hook 'vc-before-checkin-hook #'bm-buffer-save)
)

;; Allow desktop-save to restore TRAMP-mode buffers
(setq desktop-files-not-to-save "^$")

;; And set buffers (after the first 10) to be restored in the background to speed things up
(setq desktop-restore-eager 10)
