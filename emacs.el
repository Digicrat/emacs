;; MELPA Settings for AquaMacs
;; Melpa
(require 'package)
(add-to-list 'package-archives
                          '("melpa-stable" . "https://stable.melpa.org/packages/") t)
(package-initialize)

;; To resolve SSL error, RE: https://github.com/davidswelt/aquamacs-emacs/issues/133
(setenv "PATH" (concat "~/bin.sh:/usr/local/bin:" (getenv "PATH")))`
(require 'tls)
(with-eval-after-load 'tls
                                        ;  (push "/usr/local/etc/libressl/cert.pem" gnutls-trustfiles))
    (push "~/JHUAPL-MS-Root-CA-05-21-2038-B64-text.cer" gnutls-trustfiles))
(setq tls-checktrust 'ask)


;; Set emacs include directory
;(defvar emacs-directory "~/Code/emacs/"
;	"The directory containing the emacs configuration files.")
;(pushnew (expand-file-name emacs-directory) load-path)
; NOTE: This may be deprecated with usage of MELPA, though some legacy packages may need to be updated
(add-to-list 'load-path "~/Code/emacs/")

;; OSX Specific Bindings
; TODO: Guard this for Aquamacs only
(define-key osx-key-mode-map [home] 'beginning-of-line)
(define-key osx-key-mode-map [end] 'end-of-line)
;; End OSX

;; Num Pad Navigation Mode (test) - DEBUG IN PROGRESS< keybindings not working
(define-minor-mode numpad-nav "Toggle Numpad navigation of frames"
   ;; The initial value.
      :init-value nil
      ;; The indicator for the mode line.
      :lighter " KpNav"
      ;; Make it a global mode
      :global
      ;; The minor mode bindings.
      :keymap
      
      '(([kp-4] . windmove-left)
        ([kp-6] . windmove-right)
        ([kp-8] . windmove-up)
        ([kp-2] . windmove-down)
        )   
      :group 'nav)

;(global-set-key (kbd "<kp-4>") 'windmove-left)
;(global-set-key (kbd "<kp-6>") 'windmove-right)
;(global-set-key (kbd "<kp-8>") 'windmove-up)
;(global-set-key (kbd "<kp-2>") 'windmove-down)

;; My Melpa-Installed Packages:
; icicles

;; Melpa Package Manager (requires Emacs >= 24.1)
;; Originally pointed to http://melpa.milkbox.net/packages/
(if (and (>= emacs-major-version 24)
         (>= emacs-minor-version 1))
  (progn
    (require 'package)
    (add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
  )
  )
(when (< emacs-major-version 24)
  ;; For important compatibility libraries like cl-lib
  (add-to-list 'package-archives '("gnu" . "https://elpa.gnu.org/packages/")))
(package-initialize)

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

;; Bookmarks style configuration
(setq bm-highlight-style 'bm-highlight-only-line)

;; Bookmarks (TextPad / M$ Visual Studio style) key setup.
(global-set-key (kbd "<C-f2>") 'bm-toggle)
(global-set-key (kbd "<f2>") 'bm-next)
(global-set-key (kbd "<S-f2>") 'bm-previous)
(global-set-key (kbd "<M-f2>") 'bm-bookmark-show-annotation) ;; Maybe change from Meta to Cmd?
(global-set-key (kbd "<M-S-f2>") 'bm-bookmark-annotate)

; Bookmark bindings for cases where F-keys don't work reliably
(global-set-key (kbd "M-O j") 'bm-toggle)  ; Mac Num * key
(global-set-key (kbd "M-O k") 'bm-next) ; Mac Num +
(global-set-key (kbd "M-O m") 'bm-previous); Mac Num -
(global-set-key (kbd "M-O M") 'bm-bookmark-annotate); Mac Num Enter
(global-set-key (kbd "M-O n") 'bm-bookmark-show-annotation); Mac Num -

;;; Comment/Uncomment Region (note: may change to a different key later)
(global-set-key (kbd "<f3>") 'comment-region)
(global-set-key (kbd "<S-f3>") 'uncomment-region)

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
 '(c-default-style
   (quote
    ((c-mode . "stroustrup")
     (java-mode . "java")
     (c++-mode . "stroustrup")
     (other . "gnu"))))
 '(c-echo-syntactic-information-p t)
 '(c-font-lock-extra-types (quote ("\\sw+_type")))
 '(c-tab-always-indent t)
 '(custom-enabled-themes (quote (tango-dark)))
 '(ecb-source-path (quote ("~/Code/SPP/dev")))
 '(indent-tabs-mode nil)
 '(inhibit-startup-screen t)
 '(package-selected-packages
   (quote
    (cmake-mode realgud yaml-mode rtags magit logview icicles highlight helm-gtags eyebrowse ecb dumb-jump doremi-frm doremi-cmd csv-mode csv cov)))
 '(ps-printer-name-option "-d")
 '(scroll-bar-mode (quote right))
 '(tab-width 4))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(bm-fringe-persistent-face ((t (:background "brown" :foreground "White"))))
 '(bm-persistent-face ((t (:background "red" :foreground "White")))))


;; Search all open buffers
(defun my-multi-occur-in-matching-buffers (regexp &optional allbufs)
  "Show all lines matching REGEXP in all buffers."
  (interactive (occur-read-primary-args))
  (multi-occur-in-matching-buffers ".*" regexp))
(global-set-key (kbd "s-s") 'my-multi-occur-in-matching-buffers)


;; Better unique buffer names (ie: Makefile:a instead of Makefile<2>
(require 'uniquify)
(setq uniquify-buffer-name-style 'post-forward )

;; Magit Configuration
; Fix Diff Highlight Colors
(eval-after-load 'magit
  '(progn
     (set-face-foreground 'magit-diff-add "green3")
     (set-face-foreground 'magit-diff-del "red3")
     (unless window-system
       (set-face-background 'magit-item-highlight "black"))))


;; (require 'doremi)
;; (require 'doremi-cmd)
;; (require 'doremi-frm)
;; (autoload 'define-doremi "doremi-mac"
;;   "Define a Do Re Mi command." nil 'macro)

;;   (defalias 'doremi-prefix (make-sparse-keymap))
;;   (defvar doremi-map (symbol-function 'doremi-prefix)
;;     "Keymap for Do Re Mi commands.")
;;   (define-key global-map "\C-xt" 'doremi-prefix)
;;   (define-key doremi-map "a" 'doremi-all-faces-fg+)    ; "All"
;;   (define-key doremi-map "c" 'doremi-bg+)              ; "Color"
;;   (define-key doremi-map "f" 'doremi-face-fg+)         ; Face"
;;   (define-key doremi-map "h" 'doremi-frame-height+)
;;   (define-key doremi-map "t" 'doremi-font+)            ; "Typeface"
;;   (define-key doremi-map "u" 'doremi-frame-configs+)   ; "Undo"
;;   (define-key doremi-map "x" 'doremi-frame-horizontally+)
;;   (define-key doremi-map "y" 'doremi-frame-vertically+)
;;   (define-key doremi-map "z" 'doremi-font-size+)      ; "Zoom"



;; Installs keybindings to shift betwen windows
(global-set-key (kbd "C-c <left>")  'windmove-left)
(global-set-key (kbd "C-c <right>") 'windmove-right)
(global-set-key (kbd "C-c <up>")    'windmove-up)
(global-set-key (kbd "C-c <down>")  'windmove-down)

;; CTags Command
(defun create-tags (dir-name)
  "Create tags file."
  (interactive "DDirectory: ")
  (cd dir-name)
  (shell-command
   "find . -name \"*.[chCH]\" -print | etags -"
  )
)

;; ANSI Color Mode
(autoload 'ansi-color-for-comint-mode-on "ansi-color" nil t)
(defun display-ansi-colors ()
  (interactive)
  (ansi-color-apply-on-region (point-min) (point-max)))

;; Column highlighting
(require 'column-marker)

;; L3 Event Log Mode
(define-minor-mode l3-reh-mode
  "Toggle L3 Event History Log Mode"
  ;; initial value
;  nil
  ;; Mode line text
  :lighter " L3 Event History"
  ;; Settings
  (column-marker-1 54)
  (column-marker-2 30)
  (column-marker-3 95)
  )

; And auto-apply to *.reh files
(add-hook 'find-file-hook
          (lambda ()
            (when (string= (file-name-extension buffer-file-name) "reh")
              (l3-reh-mode 1))))
(add-hook 'find-file-hook
          (lambda ()
            (when (string= (file-name-extension buffer-file-name) "deh")
              (l3-reh-mode 1))))

(define-minor-mode l3-rch-mode
  "Toggle L3 Cmd History Log Mode"
  ;; initial value
;  nil
  ;; Mode line text
  :lighter " L3 Cmdt History"
  ;; Settings
  (column-marker-2 30)
  )

; And auto-apply to *.reh files
(add-hook 'find-file-hook
          (lambda ()
            (when (string= (file-name-extension buffer-file-name) "rch")
              (l3-rch-mode 1))))
(add-hook 'find-file-hook
          (lambda ()
            (when (string= (file-name-extension buffer-file-name) "dch")
              (l3-rch-mode 1))))

; Automatic (subtle) current line highlighting
(global-hl-line-mode 1)
(set-face-background hl-line-face "gray11")
(set-face-foreground 'highlight nil)

;; For xterm colors mode unsupported key bindings:
(global-set-key (kbd "<select>") 'end-of-line)


(global-set-key "\M-H" 'hlt-highlight-symbol)

;; Compilation Mode
(setq compilation-scroll-output "first-error") ; doesn't seem to work? Does cause us to scroll to end though.

; Jump to first error
;(setq compilation-auto-jump-to-first-error 1)
;(setq compilation-auto-jump-to-first-error nil)
;(setq compilation-skip-threshold 2)

; Always follow symlinks (equivalent to always pressing yes)
(setq vc-follow-symlinks t)
(put 'downcase-region 'disabled nil)

;; Tags: Go to previous location
;(global-set-key (kbd "M-*") 'pop-tag-mark)

;; Helm GTAGS (alternate to tradiitonal tags)
    ;; Enable helm-gtags-mode
    (add-hook 'c-mode-hook 'helm-gtags-mode)
    (add-hook 'c++-mode-hook 'helm-gtags-mode)
    (add-hook 'asm-mode-hook 'helm-gtags-mode)

    ;; Set key bindings
    (eval-after-load "helm-gtags"
      '(progn
         (define-key helm-gtags-mode-map (kbd "M-t") 'helm-gtags-find-tag)
         (define-key helm-gtags-mode-map (kbd "M-r") 'helm-gtags-find-rtag)
         (define-key helm-gtags-mode-map (kbd "M-.") 'helm-gtags-find-tag)  ; symbol
         (define-key helm-gtags-mode-map (kbd "M-g M-p") 'helm-gtags-parse-file)
         (define-key helm-gtags-mode-map (kbd "C-c <") 'helm-gtags-previous-history)
         (define-key helm-gtags-mode-map (kbd "C-c >") 'helm-gtags-next-history)
         (define-key helm-gtags-mode-map (kbd "M-,") 'helm-gtags-pop-stack))
      )

;; NOTE: Use dtrt-indent for auto-detection of indent mode to deal with existing code
;; TODO: Ensure that this file cooperates with it and doesn't overwrite . . .
;; NOTE: Run manually with dtrt-indent-adapt, install package via MELPA


;; TODO: Cleanup package management with package:  use-package
;; SEE https://github.com/jwiegley/use-package
