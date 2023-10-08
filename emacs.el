;; This configuration has the following dependencies:
;; sudo apt install global silversearcher-ag  # gtags, used for helm-gtags
;; M-x package-install use-package   # Allows emacs to auto-install other deps
;;
;; Note: This file should be loaded from ~/.emacs
;;
;;   (add-to-list 'load-path "~/path/to/emacs/dir")
;;   (load "emacs.el")
;;
;;
;; For Emacs under WSL, if using notifications (ie: org-timer) a dbus error may occur.
;;   If this is the case, or if default notification mechanism is otherwise undesired, add to local init:
;;      (fmakunbound 'notifications-notify)
;;
;;
;; For Windows-Native installations, define C:/Users/$user/AppData/Roaming/.emacs as follows to redirect to custom file location
;; - Based on https://emacs.stackexchange.com/questions/12881/how-do-i-set-a-different-location-for-the-dot-emacs-emacs-file-on-windows-7/12886#12886
;; - Upate paths below as needed.
;;
;; (setq default-directory "c:/Users/$user/Documents")
;; (setenv "HOME" "c:/Users/$user/Documents")
;; (add-to-list 'load-path "c:/Users/$user/path")
;; (load "emacs.el")

;; Make ensure the default (allowing simplification of file)
(require 'use-package-ensure)
(setq use-package-always-ensure t)

;; Make startup faster by reducing the frequency of garbage
;; collection.  The default is 800 kilobytes.  Measured in bytes.
(setq gc-cons-threshold (* 50 1000 1000))

;; MELPA Settings for AquaMacs
;; (requires Emacs >= 24.1)
(if (and (>= emacs-major-version 24)
         (>= emacs-minor-version 1))
  (progn
    (require 'package)
    (add-to-list 'package-archives
                 '("melpa-stable" . "https://stable.melpa.org/packages/") t)
    (add-to-list 'package-archives
                 '("melpa" . "https://melpa.org/packages/") t)
    )
  )
(when (< emacs-major-version 24)
  ;; For important compatibility libraries like cl-lib
  (add-to-list 'package-archives '("gnu" . "https://elpa.gnu.org/packages/")))

;; For latest org-mode version
(add-to-list 'package-archives '("org" . "https://orgmode.org/elpa/") t)

;; Initialize package system
;; Profiling shows this line accounts for a significant portion of load process, but is needed
;; Note: May not be needed for emacs 27+
(package-initialize)

(setq inhibit-splash-screen t)         ; hide welcome screen

;; Force Help menus to be displayed in same window
(add-to-list 'display-buffer-alist
             '("*Help*" display-buffer-same-window)
             )
(add-to-list 'display-buffer-alist
             '("*shell*" display-buffer-same-window)
             )
;;(add-to-list 'display-buffer-alist
;;             '("*info*" display-buffer-same-window)
;;             ) ;; doesn't work for info, which is a wildcard-buffer. Same for *Man*

(add-to-list 'display-buffer-alist '("*grep" (display-buffer-reuse-window
                                               display-buffer-same-window)))
(setq-default Man-notify-method 'pushy)

;; And *grep* should open in same window as well
;; FIXME: But should reuse a buffer if visible in current frame
;;(add-to-list 'display-buffer-alist
;;             '("*grep*" display-buffer-same-window))

;; Experimental
;;(use-package shackle-mode :ensure t :config
;;  
;;  (shackle-mode)
;;  )

;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; OS Specific Settings ;
;;;;;;;;;;;;;;;;;;;;;;;;;;

;; OSX Specific Bindings
(when (string-equal system-type "darwin") ; Mac OS X

  ;; Force option key as meta. Somehow this is no longer happening as default
  (setq mac-option-modifier 'meta)

  ;; Guard for AquaMacs vs standard Emacs
  (if (boundp 'aquamacs-version) (progn
    (define-key osx-key-mode-map [home] 'beginning-of-line)
    (define-key osx-key-mode-map [end] 'end-of-line)
    (define-key osx-key-mode-map (kbd "C-<left>") 'backward-word)
    (define-key osx-key-mode-map (kbd "C-<right>") 'forward-word)
    
    ;; BetterTouchTool Integration
    ;; This will work with standard Emacs in GUI mode, but not commandline.
    ;;  So to keep things simple, we'll only enable it for Aquamacs which can always use it.
    (load "btt/btt.el")
    
    )
    (progn ;; else
      (global-set-key (kbd "<home>") 'move-beginning-of-line)
      (global-set-key (kbd "<end>") 'move-end-of-line)
      )
    )

  ;; Ensure exec-path matches system PATH
  (defun set-exec-path-from-shell-PATH ()
    "Set up Emacs' `exec-path' and PATH environment variable to match
that used by the user's shell.

This is particularly useful under Mac OS X and macOS, where GUI
apps are not started from a shell."
    (interactive)
    (let ((path-from-shell (replace-regexp-in-string
                            "[ \t\n]*$" "" (shell-command-to-string
                                            "$SHELL --login -c 'echo $PATH'"
                                            ))))
      (setenv "PATH" path-from-shell)
      (setq exec-path (split-string path-from-shell path-separator))))

  (set-exec-path-from-shell-PATH)

) ;; End OSX/Aquamcs

;; Native-Windows-Specific Settings
(when (string-equal system-type "windows-nt")
  (message "Loading Windows-specific Settings")

  ;; Force UNIX-style line endings by default
  (setq-default buffer-file-coding-system 'utf-8-unix)
  
  ;; Bash
  (setq wsl-bash-path "C:/Windows/System32/bash.exe")
  (when (file-exists-p wsl-bash-path)
    (message "Configuring shell for WSL Bash")

    ;; Use WSL Bash as default shell.  NOTE: Colors do not always show
    ;;  up correctly and/or require explicitly enabling for program
    ;;  (ie: ls --color=always)
    (setq explicit-shell-file-name wsl-bash-path)

    ;; Disable Echo
    (setq comint-process-echoes t)
    )
  )

;; Linux Specific Settings
(when (string-equal system-type "gnu/linux")
  (message "Loading Linux-specific Settings")
  
  ;; WSL Specific Settings
  (when (string-match "Linux.*Microsoft.*Linux" 
                      (shell-command-to-string "uname -a"))
    (message "Loading WSL Specific Settings")

    (setq
     cmdExeBin"/mnt/c/Windows/System32/cmd.exe"
     cmdExeArgs '("/c" "start" "") )
    (setq
     browse-url-generic-program  cmdExeBin
     browse-url-generic-args     cmdExeArgs
     browse-url-browser-function 'browse-url-generic
    )
  )
)

;; Num Pad Navigation Mode (test) - DEBUG IN PROGRESS< keybindings not working
(define-minor-mode numpad-nav-mode
  "Toggle Numpad navigation of frames"
  nil  ;; Initial value
  :lighter " NvOn"  ;; Or maybe KpNav?  (This is the modeline)
  :global t ;; Make it a global minor-mode
  :keymap (let ((map (make-sparse-keymap)))
            ;; 'Arrow' keys
            (define-key map (kbd "<kp-4>") 'windmove-left)
            (define-key map (kbd "<kp-6>") 'windmove-right)
            (define-key map (kbd "<kp-8>") 'windmove-up)
            (define-key map (kbd "<kp-2>") 'windmove-down)

            ;; Eyebrowse
            (define-key map (kbd "<kp-1>") 'eyebrowse-prev-window-config)
            (define-key map (kbd "<kp-3>") 'eyebrowse-next-window-config)
            map))
;; OSX Specific Bindings
(if (string-equal system-type "darwin")
    (global-set-key (kbd "<clear>") 'numpad-nav-mode) ; Mac OS X
  (global-set-key (kbd "<pause>") 'numpad-nav-mode) ; Use 'Pause' key for everyone else
  )

;; Enable CUA mode (traditional copy-cut-select keyboard shortcuts)
(cua-mode t)

;; Matching paren highlighting
(show-paren-mode 1)
(column-number-mode 1)

;; Use spaces instead of tabs by default
(setq-default indent-tabs-mode nil)

;; Indentation Style (a recent Emacs version has apparently changed the defualts here)
(setq c-default-style "linux"
      c-basic-offset 4)

;; Show info when matching paren is off screen
;; See: https://emacs.stackexchange.com/questions/28525/error-running-timer-show-paren-function-when-displaying-matching-line-in-messa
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
        ))


;; Allow desktop-save to restore TRAMP-mode buffers
(setq desktop-files-not-to-save "^$")

;; And set buffers (after the first 10) to be restored in the background to speed things up
(setq desktop-restore-eager 10)

;;;;;;;;;;;; Custom Commands and Aliases ;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Custom command to add a shortcut for Find-in-Files aka rgrep, untested
(global-set-key (kbd "M-s")  'rgrep)

;; Go to line
(global-set-key "\C-l" 'goto-line)
(global-set-key (kbd "<Scroll_Lock>") 'goto-line) ;; Quick-button, for keyboards that have it
(if (string-equal system-type "darwin")
    (global-set-key (kbd "C-<clear>") 'goto-line) ;; This was a default binding to <clear>, which we'll move to a modifier
    )
;; Switch Buffers
(global-set-key (kbd "<C-tab>") 'other-window)
(global-set-key (kbd "<C-S-tab>") 'other-window)

;; Comment/Uncomment Region (note: may change to a different key later)
(global-set-key (kbd "<f3>") 'comment-region)
(global-set-key (kbd "<S-f3>") 'uncomment-region)

;;; Map indent-new-comment-line to match org-mode list mapping M-RET
;; For c/c++ modes
(eval-after-load "cc-mode"
  '(progn
     (define-key c-mode-map (kbd "<M-RET>") 'c-indent-new-comment-line)
     (define-key c++-mode-map (kbd "<M-RET>") 'c++-indent-new-comment-line)

     ;; Map help key to man, which works for c function references
     (define-key c-mode-map (kbd "C-h f") 'man)

     )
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

;; Non-copy delete word
(defun delete-word (arg)
  "Delete characters backward until encountering the beginning of a word.
With argument ARG, do this that many times."
  (interactive "p")
  (delete-region (point) (progn (backward-word arg) (point))))
(global-set-key (kbd "<C-backspace>") 'delete-word)

;; Diff Tools
;(use-package ediff-trees)
;(global-set-key (kbd "s-SPC") 'ediff-trees-examine-next)
;(global-set-key (kbd "S-s-SPC") 'ediff-trees-examine-previous)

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
  (setq cperl-indent-level 4
        cperl-indent-parens-as-block t
        cperl-continued-statement-offset 0
        cperl-extra-newline-before-brace t
    )
  ;;  (set-face-background 'cperl-array-face "wheat")
  ;;  (set-face-background 'cperl-hash-face "wheat")
  )

;; cperl help shortcut (requires installation of perl-doc package)
(eval-after-load "cperl-mode"
  '(progn
     (define-key cperl-mode-map (kbd "C-h f") 'cperl-perldoc)
     ))

;; Search all open buffers                                    
(defun my-multi-occur-in-matching-buffers (regexp &optional allbufs)
  "Show all lines matching REGEXP in all buffers."
  (interactive (occur-read-primary-args))
  (multi-occur-in-matching-buffers ".*" regexp))
(global-set-key (kbd "s-s") 'my-multi-occur-in-matching-buffers)


;; Magit Configuration
(use-package magit
  :bind (("C-x g" . magit-status)
         ("C-x C-g" . magit-status))
  )
;; ; Fix Diff Highlight Colors -- This appears to be deprecated/harmful in latest versions
;; (eval-after-load 'magit
;;   '(progn
;;      (set-face-foreground 'magit-diff-add "green3")
;;      (set-face-foreground 'magit-diff-del "red3")
;;      (unless window-system
;;        (set-face-background 'magit-item-highlight "black"))))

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
  :lighter " L3 Cmd History"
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
;(set-face-background hl-line-face "gray11")
;(set-face-foreground 'highlight nil)

;; For xterm colors mode unsupported key bindings:
(global-set-key (kbd "<select>") 'end-of-line)


(global-set-key "\M-H" 'hlt-highlight-symbol)

;; Compilation Mode
(setq compilation-scroll-output "first-error") ; doesn't seem to work? Does cause us to scroll to end though.

; Jump to first error -- causes emacs to freeze in Tramp-mode (resolve by killing associated ssh)
;(setq compilation-auto-jump-to-first-error 1)
;(setq compilation-auto-jump-to-first-error nil)
;(setq compilation-skip-threshold 2)

; Always follow symlinks (equivalent to always pressing yes)
(setq vc-follow-symlinks t)
(put 'downcase-region 'disabled nil)

;; Helm GTAGS (alternate to tradiitonal tags).  Requires Emacs 24.4+
(when (or (> emacs-major-version 24) (and (= emacs-major-version 24) (>= emacs-minor-version 4)))
(use-package helm :ensure t)
(use-package helm-ag :ensure t
  :config
  ;; Prefix with C-u to specify dir
  (global-set-key (kbd "M-S")  `helm-ag)
)
(use-package helm-gtags :ensure t
  :config

    ;; Enable helm-gtags-mode
    (add-hook 'c-mode-hook 'helm-gtags-mode)
    (add-hook 'c++-mode-hook 'helm-gtags-mode)
    (add-hook 'asm-mode-hook 'helm-gtags-mode)

    ;; Set key bindings
    (define-key helm-gtags-mode-map (kbd "M-t") 'helm-gtags-find-tag)
    (define-key helm-gtags-mode-map (kbd "M-r") 'helm-gtags-find-rtag)
    (define-key helm-gtags-mode-map (kbd "M-.") 'helm-gtags-find-tag)  ; symbol
    (define-key helm-gtags-mode-map (kbd "M-g M-p") 'helm-gtags-parse-file)
    (define-key helm-gtags-mode-map (kbd "C-c <") 'helm-gtags-previous-history)
    (define-key helm-gtags-mode-map (kbd "C-c >") 'helm-gtags-next-history)
    (define-key helm-gtags-mode-map (kbd "M-,") 'helm-gtags-pop-stack)
)
)

;; Use dtrt-indent for auto-detection of indent mode to deal with existing code
;; NOTE: Run manually with dtrt-indent-adapt
(use-package dtrt-indent :ensure t)
;; Set automatically for C and Perl modes
(add-hook 'c-mode-common-hook (lambda() (require 'dtrt-indent) (dtrt-indent-mode t)))
(add-hook 'perl-mode-common-hook (lambda() (require 'dtrt-indent) (dtrt-indent-mode t)))



(defun top-join-line ()
  "Join the current line with the line beneath it."
  (interactive)
  (delete-indentation 1))
(global-set-key (kbd "C-^") 'top-join-line)

;;;; Org-mode customizations ;;;;

;; Require latest version of org-mode (built-in version is old)
(use-package org
;;  :mode "\\.org\\'"
  :ensure org-contrib
  :pin org
  :config

;; Disable auto-fill mode.
;;  auto-fill mode is Emacs automatically inserting line breaks at a certain column
;;  Can be toggled per-buffer with toggle-auto-fill (any mode). Use M-Q to format current paragraph only. 
(add-hook 'org-mode-hook 'turn-off-auto-fill)

;; org-mode global bindings
(global-set-key (kbd "C-c l") 'org-store-link)
(global-set-key (kbd "C-c C-l") 'org-insert-link)
(define-key global-map "\C-ca" 'org-agenda)

;; Local bindings
(define-key org-mode-map (kbd "C-c r") 'org-refile) ;; Default binding is overridden by eyebrowse
(define-key org-mode-map (kbd "C-c d") 'org-decrypt-entry) ;; Decrypt current entry
(define-key org-mode-map (kbd "C-c x") 'org-decrypt-entries);; Decrypt all entries (TODO: C-c S-D not working)
(define-key org-mode-map (kbd "M-,") 'org-mark-ring-goto) ;; org-mode version of tags push/pop

;; Refile across files
(setq org-refile-targets '((nil :maxlevel . 3) (org-agenda-files :maxlevel . 3)))

;; Automatically insert timestamp when a TODO is toggled to the CLOSED state
;;   NOTE: Disabled for now ... this is likely going to be useful only in selected files.
;; (setq org-log-done t)

;; Return to follow link
(setq org-return-follows-link t)

;; Follow link in same window instead of the default (other-window)
(setq org-link-frame-setup '((file . find-file)))

;; Don't fold headings by default on startup
(setq org-startup-folded nil)

;; Truncate lines at start (none of these are working; at least for Aquamacs)
;;(setq org-startup-truncated nil)
;;(set-default 'truncate-lines nil)
;;(global-visual-line-mode)

;; Customize formatting appearance
;; FIXME: This is an Aquamacs-specific issue.  On other machines, bold font shows normally
;;(add-to-list 'org-emphasis-alist
 ;;            '("*" (bold ); :foreground "#FEFFC8") ; With default font bold alone is barely noticeable
  ;;             ))

;; Open Agenda in same window
(setq org-agenda-window-setup 'current-window)

;; Agenda customization
(setq org-agenda-custom-commands
      '(
        ;; Projects viewItems containing PROJECT but are not MAYBE and not DONE
        ("p" tags "PROJECT-MAYBE-DONE" nil)

        ;; 'MAYBE' Projects View - Tagged PROJECT and MAYBE
        ;; Not currently using it, and it interfere swith built-in 'match' pattern
        ;; ("m" tags "PROJECT&MAYBE" nil)
        
        ("a" "My agenda"                            ;; (1)
         ((org-agenda-list)                         ;; (2)
          (tags "PROJECT-MAYBE-DONE")))             ;; (3)
        ;; ... put your other custom commands here
       ))

;; Exclude selected tags from automatic inheritance
(setq org-tags-exclude-from-inheritance '("PROJECT"))

;; Define custom org-todo keywords list
(setq org-todo-keywords
      '(( sequence "TODO" "NEXT" "IN-PROGRESS" "VERIFY" "|" "DONE" "CANCELLED" "DEFERRED"
         ))
      )
(setq org-todo-keyword-faces
      '(
        ("NEXT", (:weight bold))
        ("IN-PROGRESS" . "yellow")
        ("VERIFY", (:foreground "yellow" :weight bold))
        ("CANCELED" . (:foreground "blue" :weight bold))
        ))

;; Prevent 'smart' insertion of newlines for new headlines/list entires
(setf org-blank-before-new-entry '((heading . nil) (plain-list-item . nil)))

;; Dim tasks blocked by others (when dependencies defined)
;; TODO: This doesn't seem to be working
(setq org-agenda-dim-blocked-tasks t)

;; And enforce dependencies
;; TODO: Untested
(setq org-enforce-todo-dependencies t)

;; active Babel languages
(org-babel-do-load-languages
 'org-babel-load-languages
 '(
   (perl . t)
   ;; (c . t)   ;; Requires ob-c?
   (plantuml . t)
   (js . t)
   (shell . t)
   ;;(R . t) ;; enable R support
   ;;(emacs-lisp . nil) ;; Disable list support
   )
 )

;; Add language templates to C-c C-, menu for org-structure-template-alist
(add-to-list 'org-structure-template-alist '("p" . "src perl"))
(add-to-list 'org-structure-template-alist '("u" . "src plantuml"))
(add-to-list 'org-structure-template-alist '("g" . "src c")) ;; g for gcc, to avoid conflict with center/Comment

;; Enable additional org-mode exporters (these packages are included with org-mode but not loaded by default)
;;(require 'ox-md) ;; Markdown - Loads slowly and doesn't export useful Markdown in most cases

;;; org-crypt
(require 'org-crypt)
(org-crypt-use-before-save-magic)
(setq org-tags-exclude-from-inheritance (quote ("crypt")))
;; GPG key to use for encryption
;; Either the Key ID or set to nil to use symmetric encryption.
(setq org-crypt-key nil)
(setq org-crypt-disable-auto-save t) ;; Disable auto-save automatically for any buffer with crypt tag

;; Cache passphrase in session (GPG1 only. For GPG2 use gpg-agent)
;;   See https://www.gnu.org/software/emacs/manual/html_node/epa/Caching-Passphrases.html
;; TODO: Update this to detect GPG version if needed
;; NOTE: This only applies to .gpg files, NOT individual sections in org-mode

;; For GPG 1.4
;;(setq epa-file-cache-passphrase-for-symmetric-encryption t)

;; For GPG 2.1.5+
;;(epa-file-enable) ;; doesn't seem to do anything - attempt at fixing gui issue

(setq epa-pinentry-mode 'loopback)
;;(setq epa-pinentry-mode nil)
;;(setenv "INSIDE_EMACS" (format "%s,comint" emacs-version))
;;(pinentry-start) ;; Dropped from Emacs 26

;; Force org-babel to use y-or-n prompt for execution
(eval-when-compile
  (require 'cl-lib))

(defun org+-substitute-yes-or-no-p (fun &rest args)
  "Run FUN with ARGS and `yes-or-no-p' locally substituted by `y-or-n-p'."
  (cl-letf (((symbol-function 'yes-or-no-p) #'y-or-n-p))
    (apply fun args)))

(advice-add 'org-babel-confirm-evaluate :around #'org+-substitute-yes-or-no-p)


;; Define custom notifier for org timers that will flash the background color (all windows)
(setq org-show-notification-handler
      '(lambda (notification)
         ;; Step 1: Simple Notification
         (message notification)

         ;; Step 2: Temporarily toggle background color of current buffer
         (let ((origBg (face-attribute 'default :background)))
           (dotimes (number 3)
             (set-face-background 'default "red")
             (sit-for 0.5)
             (set-face-background 'default origBg)
             (sit-for 0.5)
             )
           )
         ))

(setq org-table-tab-jumps-over-hlines nil)

) ;;;; End Org-mode customizations

;; The following packages require emacs 25+
(when (>= emacs-major-version 25) 

;; JSON Parsing/Highlighting
;; https://github.com/json-emacs/json-mode
(use-package json-mode :ensure t :mode "\\.json\\'")
  
;;; PHP Mode
(use-package php-mode :ensure t :mode "\\.php\\'")

;; Python Mode (enhanced)
;;(use-package elpy :ensure t :mode "\\.py\\'"
  ;; Python VirtualEnv required for full functionality.  To install:
  ;;  pip3 install virtualenv jedi
  
  ;; Configure for Python3.  Usage of Jupyter is recommended instead if using interactive python (TODO: Experiment with this)
;;  (setq python-shell-interpreter "python3" python-shell-interpreter-args "-1")
;;  )

;; Better unique buffer names (ie: Makefile:a instead of Makefile<2>
(use-package uniquify-files :ensure t
  :defer 2  ;; Defer loading to optimize startup
  :config
  (setq uniquify-buffer-name-style 'post-forward )
  )

;; PlantUML
(use-package plantuml-mode :ensure t
  ;; NOTE: Not filtered by mode as it can be invoked inside a variety of other document types
  :config

  ;; Use default and copy jar file there. If alt location, use the following in .emacs
  ;;(setq plantuml-jar-path "/path/to/plantuml.jar")
  (setq org-plantuml-jar-path plantuml-jar-path)

  ;; Attempt to Download if not existing
  (if (not (file-exists-p plantuml-jar-path))
      ;; Auto-download disabled due to prompt hanging emacs on startup
      ;;(plantuml-download-jar)

      (message "Run plantuml-download-jar to finish setup of plantuml or manually download to %s"
               plantuml-jar-path
               )

    ;; Else set to jar-mode
    (setq plantuml-default-exec-mode 'jar)
    )

  ;; Use PNG output type for consistency with dark themes
  (setq plantuml-output-type "png")

  ;; Open in same window
  (add-to-list 'display-buffer-alist
               '("*PLANTUML Preview*" display-buffer-same-window)
               )

  ;; Enable automatic inline preview for org-babel
  (add-hook 'org-babel-after-execute-hook
            (lambda ()
              (when org-inline-image-overlays
                (org-redisplay-inline-images)
                )))


  ;; Workaround for bug in plantuml-preview-current-block
  (defun my-plantuml-preview-current-block ()
    (interactive)
    (setq initPt (point))
    (call-interactively 'plantuml-preview-current-block)
    (goto-char initPt)
  )
  
  ;; Enable plantuml-mode for PlantUML + .uml files
  (add-to-list 'auto-mode-alist '("\\.plantuml\\'" . plantuml-mode))
  (add-to-list 'auto-mode-alist '("\\.uml\\'" . plantuml-mode))
)
)

;; Package to easily rearrange splits in a frame (ie: rotate a split)
(use-package transpose-frame :ensure t);


;; eyebrowse-mode
(use-package eyebrowse :ensure t
  :config
  (eyebrowse-mode t)
  )

;; Code Folding
;; WARNING: May bind M-arrow keys for structure editing.
;;   It doesn't seem to on initial test though.
;; DISABLED - In latest version, it interferes with org-mode section folding
;; (use-package outline-magic :ensure t :config
;;   (add-hook 'outline-mode-hook 
;;             (lambda () 
;;               (require 'outline-magic)))
  
;;   (add-hook 'outline-minor-mode-hook 
;;             (lambda () 
;;               (require 'outline-magic)
;;               (define-key outline-minor-mode-map  (kbd "<S-tab>") 'outline-cycle)))
;;   )

;; Optionally make it automatic for selected modes
;;  Not enabling globally yet pending more experimentation
;;(add-hook 'perl-mode-hook
;;          (lambda ()
;;            (outline-minor-mode)
;;))

;; EAF
;; TODO: Experiment with this.  Currently Linux only /w Python deps, so guard appropriately
;; https://github.com/manateelazycat/emacs-application-framework


;; Convert Perl-style Regex to Emacs-style
;;  DISABLED - Not using and haven't configured in a convenient way yet
;; (use-package pcre2el :ensure t :config
;;   ;; And enable pcre-mode globally to do automatic conversion
;;   (pcre-mode t)
;;   ;; NOTE: Disabled global mode as it adversely affects rgrep.  Try re-enabling after replacing M-s binding with silver-searcher
;;   )

;; Force a persistent scratch (only Aquamacs seems to do this by default)
(use-package persistent-scratch :ensure t
  :config
  (persistent-scratch-setup-default)
  )

;;;; Helper functions for changing font (ie: monospace)

 ;; Use monospaced font faces in current buffer
 (defun my-buffer-face-mode-fixed ()
   "Sets a fixed width (monospace) font in current buffer"
   (interactive)
   (setq buffer-face-mode-face '(:family "Courier"))
   (buffer-face-mode))

 ;; Use variable width font faces in current buffer
 (defun my-buffer-face-mode-variable ()
   "Set font to a variable width (proportional) fonts in current buffer"
   (interactive)
   (setq buffer-face-mode-face '(:family "DejaVu Sans" :width semi-condensed))
   (buffer-face-mode))


(use-package markdown-mode
  :ensure t
  :mode "\\.md\\'"
  :config
  (define-key markdown-mode-map (kbd "C-c c") 'my-plantuml-preview-current-block)
  )

(use-package yaml-mode :ensure t :mode "\\.yaml\\'")

(use-package dockerfile-mode
  :ensure t :defer t
  )

;; File encoding utility/aliases
(defun dos2unix()
    (interactive)
  (set-buffer-file-coding-system 'utf-8-unix)
  )
(defun unix2dos()
    (interactive)
  (set-buffer-file-coding-system 'dos)
  )

(message "emacs.el has completed")

;; Make gc pauses faster by decreasing the threshold.
(setq gc-cons-threshold (* 2 1000 1000))

;; Toggle a dedicated window
(defun toggle-window-dedicated ()
  "Control whether or not Emacs is allowed to display another buffer in current window."
  (interactive)
  (message
   (if (let (window (get-buffer-window (current-buffer)))
         (set-window-dedicated-p window (not (window-dedicated-p window))))
         "%s: Can't touch this!"
         "%s is up for grabs.")
       (current-buffer))
  )
(global-set-key (kbd "C-c t") 'toggle-window-dedicated)


;; Table Copy/Paste Experiment (TODO: Move up to org-tables section)
;; Based on https://emacs.stackexchange.com/questions/64177/how-do-i-copy-the-content-of-a-cell-in-org-mode-table
(defun org-table-yank-cell ()
  (interactive)
  (when (org-at-table-p)
    (kill-new
     (string-trim
      (substring-no-properties(org-table-get-field)))))
  )

;; TODO: If this works, map to S-M C
;; TODO: Write to minibuf message: "Copied $x"
;; (defun org-table-copy-cell ()
;;   (interactive)
;;   (when (org-at-table-p)
;;     (let tmp-cell (string-trim
;;        (substring-no-properties(org-table-get-field))
;;            )
;;     (org-table-yank-cell)
;;     (with-temp-buffer
;;       (insert (current-kill 1) )
;;       (clipboard-kill-region (point-min) (point-max))
;;       )
;;      )
;;     )
;;   )

;; (defun org-table-copy-cell ()
;;   (interactive)
;;     (org-table-yank-cell)
;;     (with-temp-buffer
;;       ;;(insert (current-kill 1) )
;;       (yank)
;;       (clipboard-kill-region (point-min) (point-max))
;;       )
;; ;;     )
;;     )
;; (setq x-select-enable-clipboard nil) ;; default nil in aquamcs, true in x11?
 (defun copy-current-kill-to-clipboard ()
   (interactive)
   (x-select-text (current-kill 0)))


(use-package raku-mode :ensure t)


;; TODO: Add here impactient-mode for HTML + Markdown previews
;; TODO: Look at skewer-mode -- interactive browser/JS editing

;; emacs-livedown - another approach for live-preview of files - https://github.com/shime/emacs-livedown
(load "emacs-livedown/livedown.el")
;; livedown-preview ... doesn't seem to be working.  Probably because it won't work for tramp-mode files

;; Function to create/insert screnshots in org-mode.  Should work for OSX+Linux. Windows TOOD
;; Courtesy of https://stackoverflow.com/a/31868530/1949430
(defun screenshot-my-org ()
  "Take a screenshot into a time stamped unique-named file in the
same directory as the org-buffer and insert a link to this file."
  (interactive)
  (org-display-inline-images)
  (setq filename
        (concat
         (make-temp-name
          (concat (file-name-nondirectory (buffer-file-name))
                  "_imgs/"
                  (format-time-string "%Y%m%d_%H%M%S_")) ) ".png"))
  (unless (file-exists-p (file-name-directory filename))
    (make-directory (file-name-directory filename)))
  ; take screenshot
  (if (eq system-type 'darwin)
      (call-process "screencapture" nil nil nil "-i" filename))
  (if (eq system-type 'gnu/linux)
      (call-process "import" nil nil nil filename))
  ; insert into file if correctly taken
  (if (file-exists-p filename)
    (insert (concat "[[file:" filename "]]"))))

(setq org-image-actual-width t)
(setq org-image-actual-width '(300))
(setq org-image-actual-width (/ (display-pixel-width) 3))
(print org-image-actual-width)
(print system-configuration-features)

;; Markdown Preview + HTTP Server
(setq server-port 9080)


(defun compile-in-dir (dir command)
  (interactive "DCompile in directory: \nsCommand: ")
  (let ((default-directory dir))
    (compile command)))

;; Don't save anything before compiling
(setq compilation-save-buffers-predicate 'ignore)

;; ;; Typescript Tide Mode
;; (use-package tide :ensure t
;;   :config
;;   :after (typescript-mode company flycheck)
;;   :hook ((typescript-mode . tide-setup)
;;          (typescript-mode . tide-hl-identifier-mode)
;;          (before-save . tide-format-before-save)))
;;   (defun setup-tide-mode ()
;;     (interactive)
;;     (tide-setup)
;;     (flycheck-mode +1)
;;     (setq flycheck-check-syntax-automatically '(save mode-enabled))
;;     (eldoc-mode +1)
;;     (tide-hl-identifier-mode +1)
;;     ;; company is an optional dependency. You have to
;;     ;; install it separately via package-install
;;     ;; `M-x package-install [ret] company`
;;     (company-mode +1))

;;   ;; aligns annotation to the right hand side
;;   (setq company-tooltip-align-annotations t)

;;   ;; formats the buffer before saving
;;   (add-hook 'before-save-hook 'tide-format-before-save)

;;   (add-hook 'typescript-mode-hook #'setup-tide-mode)

;;   (setq exec-path (append exec-path '("/sw/bin")))
;; )

;;; Flycheck and Language Server Mode Configurations: https://emacs-lsp.github.io/lsp-mode/page/installation/
;; TODO: Cleanup these notes
;; Language Server configurations (can these be installed automatically?). Install with M-x lsp-install-server RET $name RET
;; - json-ls

;; TODO: Or enable this only for selected modes, ie: js tide mode
;; flycheck seems to be working neatly (if inconsistently) for python, but not JS
(use-package flycheck
  :ensure t
  :init (global-flycheck-mode))

;;;; LSP Mode - Language Server
(use-package lsp-mode
  :init
  ;; set prefix for lsp-command-keymap (few alternatives - "C-l", "C-c l")
  (setq lsp-keymap-prefix "C-c l")
  :hook (;; replace XXX-mode with concrete major-mode(e. g. python-mode)
        ; (XXX-mode . lsp-deferred)
         ;; if you want which-key integration
         (lsp-mode . lsp-enable-which-key-integration))
  :commands lsp)

;; optionally
(use-package lsp-ui :commands lsp-ui-mode)
;; if you are helm user
(use-package helm-lsp :commands helm-lsp-workspace-symbol)

; (use-package lsp-treemacs :commands lsp-treemacs-errors-list)

;; optionally if you want to use debugger
; (use-package dap-mode)
;; (use-package dap-LANGUAGE) to load the dap adapter for your language

;; optional if you want which-key integration -- TODO/doesn't work
(use-package which-key
  :ensure t
    :config
    (which-key-mode))

;; Emacs 27 Bugfix
(add-hook 'js-mode-hook
          (function (lambda ()
                      (setq indent-tabs-mode nil
                            ))))


;; Insert image from clipboard into org document
;; https://zzamboni.org/post/how-to-insert-screenshots-in-org-documents-on-macos/
;; Mac: Grab screenshot (ie: Cmd-Shift-5 or Cmd-Shift-4) followed by C-M-y (ctrl-opt-Y)
(use-package org-download
  :ensure t
    :after org
    :defer nil
    :custom
    (org-download-method 'directory)
    (org-download-image-dir "images")
    (org-download-heading-lvl nil)
    (org-download-timestamp "%Y%m%d-%H%M%S_")
    (org-image-actual-width 300)
    (org-download-screenshot-method "/usr/local/bin/pngpaste %s")
    :bind
    ("C-M-y" . org-download-screenshot)
    :config
    (require 'org-download))

;; org-mode automatic image sizing (by command or window resize)
(defun org-image-resize (frame)
  (when (derived-mode-p 'org-mode)
      (setq org-image-actual-width (window-pixel-width))
      (org-redisplay-inline-images)))
(add-hook 'window-size-change-functions 'org-image-resize)

;; org-refile with paths to all open files (run org-refile-targets-all-files to update listing)
(setq org-refile-use-outline-path 'file)
(setq org-outline-path-complete-in-steps t)
;; TODO: See https://lists.gnu.org/archive/html/emacs-orgmode/2019-12/msg00386.html for more ... couldn't get working


;; Show search count in mini-buffer on search
(setq isearch-lazy-count t)

;; Mermaid (PlantUML alternative)
;; TODO

(use-package cmake-mode :ensure t
  )

;; Fron https://www.emacswiki.org/emacs/SortWords
(defun sort-words (reverse beg end)
  "Sort words in region alphabetically, in REVERSE if negative.
    Prefixed with negative \\[universal-argument], sorts in reverse.
  
    The variable `sort-fold-case' determines whether alphabetic case
    affects the sort order.
  
    See `sort-regexp-fields'."
  (interactive "*P\nr")
  (sort-regexp-fields reverse "\\w+" "\\&" beg end))
