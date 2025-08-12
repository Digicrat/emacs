;; Use spaces instead of tabs by default
(setq-default indent-tabs-mode nil)

;; Indentation Style (a recent Emacs version has apparently changed the defualts here)
(setq c-default-style "linux"
      c-basic-offset 4)

; Automatic (subtle) current line highlighting
(global-hl-line-mode 1)
;(set-face-background hl-line-face "gray11")
;(set-face-foreground 'highlight nil)

