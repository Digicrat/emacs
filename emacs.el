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

;;;;;;;;;;;; Custom Commands and Aliases ;;;;;;;;;;;;;;;;;;;;;;;;;;;;


;;;;;;;;;;;;;; Preferences ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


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




; Always follow symlinks (equivalent to always pressing yes)
(setq vc-follow-symlinks t)
(put 'downcase-region 'disabled nil)

;; Helm GTAGS (alternate to tradiitonal tags).  Requires Emacs 24.4+
;; REVISIT: Disabled because 'helm-ag is unavailable'. May require insalling ag? haven't used this in a while.
;; (when (or (> emacs-major-version 24) (and (= emacs-major-version 24) (>= emacs-minor-version 4)))
;; (use-package helm :ensure t)
;; (use-package helm-ag :ensure t
;;   :config
;;   ;; Prefix with C-u to specify dir
;;   (global-set-key (kbd "M-S")  `helm-ag)
;; )
;; (use-package helm-gtags :ensure t
;;   :config

;;     ;; Enable helm-gtags-mode
;;     (add-hook 'c-mode-hook 'helm-gtags-mode)
;;     (add-hook 'c++-mode-hook 'helm-gtags-mode)
;;     (add-hook 'asm-mode-hook 'helm-gtags-mode)

;;     ;; Set key bindings
;;     (define-key helm-gtags-mode-map (kbd "M-t") 'helm-gtags-find-tag)
;;     (define-key helm-gtags-mode-map (kbd "M-r") 'helm-gtags-find-rtag)
;;     (define-key helm-gtags-mode-map (kbd "M-.") 'helm-gtags-find-tag)  ; symbol
;;     (define-key helm-gtags-mode-map (kbd "M-g M-p") 'helm-gtags-parse-file)
;;     (define-key helm-gtags-mode-map (kbd "C-c <") 'helm-gtags-previous-history)
;;     (define-key helm-gtags-mode-map (kbd "C-c >") 'helm-gtags-next-history)
;;     (define-key helm-gtags-mode-map (kbd "M-,") 'helm-gtags-pop-stack)
;; )
;; )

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



;; The following packages require emacs 25+
(when (>= emacs-major-version 25) ;; VERIFY If this is still needed?

;; JSON Parsing/Highlighting
;; https://github.com/json-emacs/json-mode
(use-package json-mode :ensure t :mode "\\.json\\'")
  
;;; PHP Mode
(use-package php-mode :ensure t :mode "\\.php\\'")

;;; JS Mode
(add-to-list 'auto-mode-alist '("\\.[m]?js\\'" . js-mode))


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

;; Code Folding
;; WARNING: May bind M-arrow keys for structure editing.
;;   It doesn't seem to on initial test though.
;; DISABLED - In latest version, it interferes with org-mode section folding
;; NOTICE: TRY origiami-mode instead.  Usage gives deprecation warnings ... keep looking for better solution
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

  ;; TODO: Can we define this in a platform-independent manner?
  (custom-set-variables '(markdown-command "/usr/local/bin/pandoc"))
  )

(use-package yaml-mode :ensure t :mode "\\.yaml\\'")

(use-package dockerfile-mode
  :ensure t :defer t
  )


;; Make gc pauses faster by decreasing the threshold.
(setq gc-cons-threshold (* 2 1000 1000))

(use-package raku-mode
  :ensure t
  :defer t)


;; TODO: Add here impactient-mode for HTML + Markdown previews
;; TODO: Look at skewer-mode -- interactive browser/JS editing

;; emacs-livedown - another approach for live-preview of files - https://github.com/shime/emacs-livedown
;; (load "emacs-livedown/livedown.el")  ;; requires iniitalization of submodule and dependency. Revisit when needed.
;; livedown-preview ... doesn't seem to be working.  Probably because it won't work for tramp-mode files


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

;; Emacs 27 Bugfix - TODO: Is this still needed?
(add-hook 'js-mode-hook
          (function (lambda ()
                      (setq indent-tabs-mode nil
                            ))))




;; Show search count in mini-buffer on search
(setq isearch-lazy-count t)

;; Mermaid (PlantUML alternative)
;; TODO

(use-package cmake-mode :ensure t )

;;;; Load Additional settings from grouped files
;; OS-Specific settings
(load "config-os.el")

;; Keyboard shortcuts and related
(load "config-keyboard.el")

;; Code formatting/styling
(load "config-style.el")

;; Workspace organization & Navigation (including eyebrowse, bookmarks, session-management and window re-arrangement
(load "config-nav.el")

;; Utiltiy and reference functions
(load "utils.el")

;; Load org-mode related settings
(load "config-org.el")

;; IDE-type setup
(load "config-ide.el")

;; Git and file comparison tool configuration
(load "config-versioning.el")

(message "emacs.el has completed")
