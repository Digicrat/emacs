;; Set emacs include directory
;(defvar emacs-directory "~/emacs/"
;	"The directory containing the emacs configuration files.")
;(pushnew (expand-file-name emacs-directory) load-path)
(add-to-list 'load-path "~/emacs/")

;; Mac Specific options should go in the Aquamacs Preferences.el


;;;;;;;;;;;; Custom Commands and Aliases ;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Custom command to add a shortcut for Find-in-Files aka rgrep, untested
(global-set-key (kbd "M-s")  'rgrep)

;; Switch Buffers
(global-set-key (kbd "<C-tab>") 'other-window)
(global-set-key (kbd "<C-S-tab>") 'other-window)

;; Zoom Text ;; @TODO: Look into alternative zoom libraries, this one resizes windows in an annoying fashion
;(require 'zoom)

;; Bookmarks Feature
(require 'bm)

;; Boookmarks in margin
(global-set-key (kbd "<left-fringe> <mouse-5>") 'bm-next-mouse)
(global-set-key (kbd "<left-fringe> <mouse-4>") 'bm-previous-mouse)
(global-set-key (kbd "<left-fringe> <mouse-1>") 'bm-toggle-mouse)
(setq bm-marker 'bm-marker-right) ;; Do we want this?

;; Make the bookmarks persistent ;; @TODO: Check bm.el, additional hooks may be needed
(setq-default bm-buffer-persistence t)

;; Bookmarks (TextPad / M$ Visual Studio style) key setup.
(global-set-key (kbd "<C-f2>") 'bm-toggle)
(global-set-key (kbd "<f2>") 'bm-next)
(global-set-key (kbd "<S-f2>") 'bm-previous)
(global-set-key (kbd "<M-f2>") 'bm-bookmark-show-annotation) ;; Maybe change from Meta to Cmd?
(global-set-key (kbd "<M-S-f2>") 'bm-bookmark-annotate)


;;; Comment/Uncomment Region (note: may change to a different key later)
(global-set-key (kbd "<f3>") 'comment-region)
(global-set-key (kbd "<S-f3>") 'uncomment-region)

;;;;;;;;;;;;;; Preferences ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Auto Reload Tags files without prompt
(setq-default tags-revert-without-query t)

;; Show Current Function Name in Buffer
(which-function-mode t)

;; Use cperl-mode instead of the default perl-mode
(add-to-list 'auto-mode-alist '("\\.\\([pP][Llm]\\|al\\)\\'" . cperl-mode))
(add-to-list 'interpreter-mode-alist '("perl" . cperl-mode))
(add-to-list 'interpreter-mode-alist '("perl5" . cperl-mode))
(add-to-list 'interpreter-mode-alist '("miniperl" . cperl-mode))

(add-hook 'cperl-mode-hook 'n-cperl-mode-hook t)
(defun n-cperl-mode-hook ()
  (setq cperl-indent-level 4)
  (setq cperl-continued-statement-offset 0)
  (setq cperl-extra-newline-before-brace t)
  (set-face-background 'cperl-array-face "wheat")
  (set-face-background 'cperl-hash-face "wheat")
  )

;; Configure Global Indentation Styles
(custom-set-variables
  ;; custom-set-variables was added by Custom.
  ;; If you edit it by hand, you could mess it up, so be careful.
  ;; Your init file should contain only one such instance.
  ;; If there is more than one, they won't work right.
 '(c-basic-offset 3)
 '(c-default-style (quote ((c-mode . "stroustrup") (java-mode . "java") (c++-mode . "stroustrup") (other . "gnu"))))
 '(c-echo-syntactic-information-p t)
 '(c-font-lock-extra-types (quote ("\\sw+_type")))
 '(c-tab-always-indent t)
 '(indent-tabs-mode nil)
 '(inhibit-startup-screen t)
 '(ps-printer-name-option "-d")
 '(scroll-bar-mode (quote right))
 '(tab-width 4))
(custom-set-faces
  ;; custom-set-faces was added by Custom.
  ;; If you edit it by hand, you could mess it up, so be careful.
  ;; Your init file should contain only one such instance.
  ;; If there is more than one, they won't work right.
 )
