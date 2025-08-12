
;; Diff Tools
;(use-package ediff-trees)
;(global-set-key (kbd "s-SPC") 'ediff-trees-examine-next)
;(global-set-key (kbd "S-s-SPC") 'ediff-trees-examine-previous)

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
