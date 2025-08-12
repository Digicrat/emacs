;; Utility functions/modes/commands

;; File encoding utility/aliases
(defun dos2unix()
    (interactive)
  (set-buffer-file-coding-system 'utf-8-unix)
  )
(defun unix2dos()
    (interactive)
  (set-buffer-file-coding-system 'dos)
  )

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


;; (setq x-select-enable-clipboard nil) ;; default nil in aquamcs, true in x11?
 (defun copy-current-kill-to-clipboard ()
   (interactive)
   (x-select-text (current-kill 0)))


;; Fron https://www.emacswiki.org/emacs/SortWords
(defun sort-words (reverse beg end)
  "Sort words in region alphabetically, in REVERSE if negative.
    Prefixed with negative \\[universal-argument], sorts in reverse.
  
    The variable `sort-fold-case' determines whether alphabetic case
    affects the sort order.
  
    See `sort-regexp-fields'."
  (interactive "*P\nr")
  (sort-regexp-fields reverse "\\w+" "\\&" beg end))
