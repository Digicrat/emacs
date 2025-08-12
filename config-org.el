;; This config file contains all org-* specific settings. It should be loaded from init.el/emacs.el
;;
;;
;; For Emacs under WSL, if using notifications (ie: org-timer) a dbus error may occur.
;;   If this is the case, or if default notification mechanism is otherwise undesired, add to local init:
;;      (fmakunbound 'notifications-notify)
;;
;; Note: Recommend using orgmode package-archives, currently set in emacs.el with other package management setup

;;;; Org-mode customizations ;;;;

;; Require latest version of org-mode (built-in version is old)
(use-package org
;;  :mode "\\.org\\'"
  :ensure org-contrib
  :pin org
  :config

(use-package org-sidebar :ensure t)
  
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
;;(print org-image-actual-width)
;;(print system-configuration-features)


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
