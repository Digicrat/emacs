;; This file defines IDE-like extensions including syntax highlighting, compilation, etc.

;; Matching paren highlighting
(show-paren-mode 1)
(column-number-mode 1)

;; Show info when matching paren is off screen
;; See: https://emacs.stackexchange.com/questions/28525/error-running-timer-show-paren-function-when-displaying-matching-line-in-messa
;; (defadvice show-paren-function
;;       (after show-matching-paren-offscreen activate)
;;       "If the matching paren is offscreen, show the matching line in the
;;         echo area. Has no effect if the character before point is not of
;;         the syntax class ')'."
;;       (interactive)
;;       (let* ((cb (char-before (point)))
;;              (matching-text (and cb
;;                                  (char-equal (char-syntax cb) ?\) )
;;                                  (blink-matching-open))))
;;         ))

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


;; Auto Reload Tags files without prompt
(setq-default tags-revert-without-query t)

;; Show Current Function Name in Buffer
(which-function-mode t)

;; CTags Command
(defun create-tags (dir-name)
  "Create tags file."
  (interactive "Directory: ")
  (cd dir-name)
  (shell-command
   "find . -name \"*.[chCH]\" -print | etags -"
  )
)

;; Compilation Mode
(setq compilation-scroll-output "first-error") ; doesn't seem to work? Does cause us to scroll to end though.

; Jump to first error -- causes emacs to freeze in Tramp-mode (resolve by killing associated ssh)
;(setq compilation-auto-jump-to-first-error 1)
;(setq compilation-auto-jump-to-first-error nil)
;(setq compilation-skip-threshold 2)
