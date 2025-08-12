;;;; Settings related to keyboard shortcuts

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

;; Installs keybindings to shift betwen windows
(global-set-key (kbd "C-c <left>")  'windmove-left)
(global-set-key (kbd "C-c <right>") 'windmove-right)
(global-set-key (kbd "C-c <up>")    'windmove-up)
(global-set-key (kbd "C-c <down>")  'windmove-down)

;; For xterm colors mode unsupported key bindings:
(global-set-key (kbd "<select>") 'end-of-line)

(global-set-key "\M-H" 'hlt-highlight-symbol)
