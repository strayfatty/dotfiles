;; The default is 800 kilobytes. Measured in bytes.
(setq gc-cons-threshold (* 500 1024 1024)) ;; 500mb

;;Increase the amount of data which Emacs reads from the process
(setq read-process-output-max (* 5 1024 1024)) ;; 5mb

;; Profile emacs startup
(add-hook 'emacs-startup-hook
          (lambda ()
            (message "*** Emacs loaded in %s with %d garbage collections"
                     (format "%.2f seconds"
                             (float-time
                              (time-subtract after-init-time before-init-time)))
                     gcs-done)))

(setq completion-ignore-case t)

(setq doom-theme 'doom-one)
;; (setq catppuccin-flavor 'mocha)
;; (setq doom-theme 'catppuccin)

(setq doom-font (font-spec :family "Hack Nerd Font Mono" :size 18))
;; (setq doom-font (font-spec :family "HackGen Console NF" :size 18))

(add-hook! 'after-setting-font-hook
  (dolist (charset '(han kana cjk-misc))
    (set-fontset-font t charset (font-spec :family "HackGen Console NF"))))
(setq face-font-rescale-alist '(("HackGen Console NF" . 1.2)))

;; Kanji/kana from Noto CJK, enlarged to exactly 2 Hack columns
;; (add-hook! 'after-setting-font-hook
;;   (dolist (charset '(han kana cjk-misc))
;;     (set-fontset-font t charset (font-spec :family "Noto Sans Mono CJK JP"))))
;; (setq face-font-rescale-alist '(("Noto Sans Mono CJK JP" . 1.24)))

(setq-default frame-title-format
              '((:eval (projectile-project-name)) " - %b"))

(setq display-line-numbers-type 'visual)

(when-let (dims (doom-store-get 'last-frame-size))
  (cl-destructuring-bind ((left . top) width height fullscreen) dims
    (setq initial-frame-alist
          (append initial-frame-alist
                  `((left . ,left)
                    (top . ,top)
                    (width . ,width)
                    (height . ,height)
                    (fullscreen . ,fullscreen))))))

(defun save-frame-dimensions ()
  (doom-store-put 'last-frame-size
                  (list (frame-position)
                        (frame-width)
                        (frame-height)
                        (frame-parameter nil 'fullscreen))))

(add-hook 'kill-emacs-hook #'save-frame-dimensions)

(setq prescient-history-length 0)
(setq prescient-filter-method '(anchored))
(setq ivy-prescient-enable-filtering t)
(setq ivy-prescient-enable-sorting t)

(setq org-directory "~/org/")
(setq org-archive-location "~/org/archive")

(after! org (setq org-capture-templates
      '(("t" "Todo" entry
         (file+headline "~/org/refile.org" "Inbox")
         "* TODO %^{Task}
:PROPERTIES:
:CREATED: %U
:END:
%?")

        ("e" "Event" entry
         (file+headline "~/org/calendar.org" "Events")
         "* %^{Event}\n%^{SCHEDULED}T\n:PROPERTIES:\n:CREATED: %U\n:CAPTURED: %a\n:CONTACT: %(org-capture-ref-link \"~/org/contacts.org\")\n:END:\n%?")

        ("c" "Contact" entry
         (file "~/org/contacts.org")
         "* %^{Name}
:PROPERTIES:
:CREATED: %U
:EMAIL: %^{Email}
:PHONE: %^{Phone}
:END:
\\ *** Communications
\\ *** Notes
%?"))))

;; Helper function to select and link a contact
(defun org-capture-ref-link (file)
  "Create a link to a contact in contacts.org"
  (let* ((headlines (org-map-entries
                     (lambda ()
                       (cons (org-get-heading t t t t)
                             (org-id-get-create)))
                     t
                     (list file)))
         (contact (completing-read "Contact: "
                                   (mapcar #'car headlines)))
         (id (cdr (assoc contact headlines))))
    (format "[[id:%s][%s]]" id contact)))

(setq org-log-done 'time)

(setq org-duration-format (quote h:mm))

(defun tm-open-with-mpv (path _prefix)
  (let ((file (expand-file-name path)))
    (make-process
     :name "mpv"
     :command (list "mpv" file))))

(after! org
  (org-link-set-parameters "mpv" :follow #'tm-open-with-mpv))

(map! :leader
      (:prefix ("r" . "ripgrep")
       :desc "Project" "r" #'rg-project))

(map! :leader
      :desc "Lazygit" "l" #'tm:lazygit)

(setq lsp-auto-execute-action nil)
(setq lsp-signature-auto-activate nil)

(setq lsp-javascript-preferences-import-module-specifier "non-relative")
(setq lsp-typescript-preferences-import-module-specifier "non-relative")

(when (require 'treesit nil t)
  (add-to-list 'treesit-language-source-alist
               '(qmljs "https://github.com/yuja/tree-sitter-qmljs")))
  ;; (add-to-list 'treesit-load-name-override-list
  ;;              '(qmljs "libtree-sitter-qml" "tree_sitter_qmljs")))

(use-package! qml-ts-mode
  :mode "\\.qml\\'"
  :config
  (add-to-list 'major-mode-remap-alist '(qml-mode . qml-ts-mode)))

(after! lsp-mode
  (add-to-list 'lsp-language-id-configuration '(qml-ts-mode . "qml-ts"))
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection '("qmlls6"))
    :activation-fn (lsp-activate-on "qml-ts")
    :server-id 'qmls)))

(add-hook! 'qml-ts-mode-hook
           (setq-local electric-indent-chars
                       '(?\n ?\( ?\) ?{ ?} ?\[ ?\] ?\; ?,))
           (lsp-deferred))

(use-package! odin-ts-mode
  :mode "\\.odin\\'")

(after! treesit
  (add-to-list 'treesit-language-source-alist
               '(odin "https://github.com/tree-sitter-grammars/tree-sitter-odin")))

(after! lsp-mode
  (add-to-list 'lsp-language-id-configuration '(odin-ts-mode . "odin"))
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection '("ols"))
    :activation-fn (lsp-activate-on "odin")
    :server-id 'ols)))

(add-hook! 'odin-ts-mode-hook
  (lsp-deferred))

(after! lsp-lua
  (setq lsp-lua-workspace-library
        (vconcat (or lsp-lua-workspace-library [])
                 ["/usr/share/hypr/stubs"])))

(setq ibuffer-expert t)
(setq ibuffer-display-summary nil)
(setq ibuffer-use-other-window nil)
(setq ibuffer-show-empty-filter-groups nil)
(setq ibuffer-default-sorting-mode 'filename/process)
(setq ibuffer-title-face 'font-lock-doc-face)
(setq ibuffer-use-header-line t)
(setq ibuffer-default-shrink-to-minimum-size nil)

(setq ibuffer-saved-filter-groups
      '(("Main"
         ("Directories" (mode . dired-mode))
         ("Org" (mode . org-mode))
         ("Emacs" (or
                     (mode . emacs-lisp-mode)
                     (name . "^\\*Help\\*$")
                     (name . "^\\*Custom.*")
                     (name . "^\\*Org Agenda\\*$")
                     (name . "^\\*info\\*$")
                     (name . "^\\*scratch\\*$")
                     (name . "^\\*Backtrace\\*$")
                     (name . "^\\*doom\\*$")
                     (name . "^\\*compilation\\*")
                     (name . "^\\*Async-native-compile-log\\*$")
                     (name . "^\\*Native-compile-log\\*$")
                     (name . "^\\*Messages\\*$"))))))

(add-hook 'ibuffer-mode-hook (lambda () (ibuffer-switch-to-saved-filter-groups "Main")))

;; (vertico-posframe-mode 1)

(defun tm:open-eshell-at (path &optional name)
  "Open eshell at specified path"
  (interactive)
  (eshell '(4))
  (eshell-return-to-prompt)
  (insert (concat "cd " path))
  (eshell-send-input)
  (if name (rename-buffer name)))

(defun tm:load-config (file)
  "Load config file"
  (interactive)
  (setq path (expand-file-name file "~/.config/doom/"))
  (cond
   ((file-exists-p path)
    (load-file path))
   (t (message "Loading %s... not found" path))))

(defun tm:org-copy-cell-content ()
  "Copy cell content from org table"
  (interactive)
  (when (org-at-table-p)
    (kill-new
     (string-trim
      (substring-no-properties(org-table-get-field))))))

(defun tm:prettier-content ()
  "Format file content using prettier from current project"
  (interactive)
  (shell-command-on-region
   ;; beginning and end of buffer
   (point-min)
   (point-max)
   ;; command and parameters
   "npx prettier --stdin-filepath temp.ts"
   ;; output buffer
   (current-buffer)
   ;; replace
   t
   "*prettier error buffer"
   ;; show error buffer
   t)
  (save-buffer))

(defun tm:lazygit ()
  "Open lazygit (in alacritty) for the current project root"
  (interactive)
  (start-process
   "run lazygit"
   nil
   "alacritty"
   "-t"
   "lazygit-floating"
   "-e"
   "lazygit"
   "-p"
   (or (doom-project-root) default-directory)))

(setq company-idle-delay 0.01)
(setq company-minimum-prefix-length 1)

(after! company
  ;;; Prevent suggestions from being triggered automatically. In particular,
  ;;; this makes it so that:
  ;;; - TAB will always complete the current selection.
  ;;; - RET will only complete the current selection if the user has explicitly
  ;;;   interacted with Company.
  ;;; - SPC will never complete the current selection.
  ;;;
  ;;; Based on:
  ;;; - https://github.com/company-mode/company-mode/issues/530#issuecomment-226566961
  ;;; - https://emacs.stackexchange.com/a/13290/12534
  ;;; - http://stackoverflow.com/a/22863701/3538165
  ;;;
  ;;; See also:
  ;;; - https://emacs.stackexchange.com/a/24800/12534
  ;;; - https://emacs.stackexchange.com/q/27459/12534

  ;; <return> is for windowed Emacs; RET is for terminal Emacs
  (dolist (key '("<return>" "RET"))
    ;; Here we are using an advanced feature of define-key that lets
    ;; us pass an "extended menu item" instead of an interactive
    ;; function. Doing this allows RET to regain its usual
    ;; functionality when the user has not explicitly interacted with
    ;; Company.
    (define-key company-active-map (kbd key)
      `(menu-item nil company-complete
                  :filter ,(lambda (cmd)
                             (when (company-explicit-action-p)
                              cmd)))))
  ;; (define-key company-active-map (kbd "TAB") #'company-complete-selection)
  (map! :map company-active-map "TAB" #'company-complete-selection)
  (map! :map company-active-map "<tab>" #'company-complete-selection)
  (define-key company-active-map (kbd "SPC") nil)

  ;; Company appears to override the above keymap based on company-auto-complete-chars.
  ;; Turning it off ensures we have full control.
  (setq company-auto-commit-chars nil)
  )

(map! :leader
      (:prefix ("c")
       :desc "prettier" "p" (cmd! (tm:prettier-content))))

(tm:load-config "config_private.el")
