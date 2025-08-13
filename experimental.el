;; These are experimental code sections
;; Most of these are either untested, non-functional, or have been archived as part of main emals.el cleanup

;; Experimental
;;(use-package shackle-mode :ensure t :config
;;  
;;  (shackle-mode)
;;  )

;; ellama LLM Integration. Requires ollama to be installed and running (hence why this plugin is not set to 'ensure')
;; To use, first start ollama with "./ollama serve"
(use-package ellama
  :init
  (setq ellama-model "codellama:34b")
  )
