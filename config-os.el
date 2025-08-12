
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
