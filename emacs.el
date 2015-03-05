;; Set emacs include directory
;(defvar emacs-directory "~/Code/emacs/"
;	"The directory containing the emacs configuration files.")
;(pushnew (expand-file-name emacs-directory) load-path)
(add-to-list 'load-path "~/Code/emacs/")

;; Mac Specific options should go in the Aquamacs Preferences.el

;; Enable CUA mode (traditional copy-cut-select keyboard shortcuts)
(cua-mode t)

;; Matching paren highlighting
(show-paren-mode 1)
(column-number-mode 1)

;; Use spaces instead of tabs by default
(setq-default indent-tabs-mode nil)

;; Show info when matching paren is off screen
(defadvice show-paren-function
      (after show-matching-paren-offscreen activate)
      "If the matching paren is offscreen, show the matching line in the
        echo area. Has no effect if the character before point is not of
        the syntax class ')'."
      (interactive)
      (let* ((cb (char-before (point)))
             (matching-text (and cb
                                 (char-equal (char-syntax cb) ?\) )
                                 (blink-matching-open))))
        (when matching-text (message matching-text))))


;; Allow desktop-save to restore TRAMP-mode buffers
(setq desktop-files-not-to-save "^$")

;;;;;;;;;;;; Custom Commands and Aliases ;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Custom command to add a shortcut for Find-in-Files aka rgrep, untested
(global-set-key (kbd "M-s")  'rgrep)

;; Go to line
(global-set-key "\C-l" 'goto-line)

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

;; Tags: Go to previous location
(global-set-key (kbd "C-.") 'pop-tag-mark)

;;; PHP Mode
(require 'php-mode)

;; Non-copy delete word
(defun delete-word (arg)
  "Delete characters backward until encountering the beginning of a word.
With argument ARG, do this that many times."
  (interactive "p")
  (delete-region (point) (progn (backward-word arg) (point))))
(global-set-key (kbd "<C-backspace>") 'delete-word)

;; Diff Tools
(require 'ediff-trees)
(global-set-key (kbd "s-SPC") 'ediff-trees-examine-next)
(global-set-key (kbd "S-s-SPC") 'ediff-trees-examine-previous)

;;;;;;;;;;;;;; Preferences ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Auto Reload Tags files without prompt
(setq-default tags-revert-without-query t)

;; Show Current Function Name in Buffer
(which-function-mode t)

;; .mak files should use Makefile mode
(add-to-list 'auto-mode-alist '("\\.mak\\'" . makefile-mode))
(add-to-list 'auto-mode-alist '("\\.mk\\'" . makefile-mode))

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


;; Search all open buffers
(defun my-multi-occur-in-matching-buffers (regexp &optional allbufs)
  "Show all lines matching REGEXP in all buffers."
  (interactive (occur-read-primary-args))
  (multi-occur-in-matching-buffers ".*" regexp))
(global-set-key (kbd "s-s") 'my-multi-occur-in-matching-buffers)


;; Better unique buffer names (ie: Makefile:a instead of Makefile<2>
(require 'uniquify)
(setq uniquify-buffer-name-style 'post-forward )