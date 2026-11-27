;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(setopt user-full-name "Pasha Fistanto"
        user-mail-address "pasha@fstn.top")

(when (string-equal (system-name) "johndoe")
  (setopt user-mail-address "fistanto@ibr.cs.tu-bs.de"))

;; Email
(setopt +notmuch-sync-backend 'mbsync
        mail-user-agent 'notmuch-user-agent)
(with-eval-after-load 'notmuch
  (set-popup-rule! "^\*notmuch-hello" :ignore t)
  (setopt notmuch-fcc-dirs '((".*" . "ibr-tubs/Sent"))))

;; Some bug with notmuch address completion due to having notmuch-address-expand-name
;; in the message--old-style-completion-functions variable.
;; (defun +private/pop-from-message-completion()
;;   (pop message--old-style-completion-functions))

;; (defun my-message-insert-citation-line ()
;;   "Insert a simple citation line."
;;   (when message-reply-headers
;;     (insert (mail-header-from message-reply-headers) " wrote:")
;;     (newline)
;;     (newline)))

(setopt message-citation-line-function #'message-insert-formatted-citation-line
        message-citation-line-format "[%Y-%m-%d] %f wrote:")

;; (advice-add 'message-completion-function :after #'+private/pop-from-message-completion)

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
(setopt doom-font (font-spec :family "SauceCodePro NFM" :size 16)
        ;; (setq doom-font (font-spec :family "Iosevka NF" :size 16)
        doom-variable-pitch-font (font-spec :family "SauceCodePro NFP" :size 16)
        doom-symbol-font doom-font
        doom-emoji-fallback-font-families nil
        doom-symbol-fallback-font-families nil)

;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setopt doom-theme 'catppuccin)
(setopt catppuccin-flavor 'macchiato)

;; Custom face
(custom-theme-set-faces! 'catppuccin
  `(org-roam-dailies-calendar-note :foreground ,(catppuccin-color 'green))
  `(majutsu-bookmark-local :inherit font-lock-string-face))

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setopt display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setopt org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (with-eval-after-load PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `with-eval-after-load' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

(setenv "GPG_AGENT_INFO" nil)
(setopt auto-save-default nil)

;; (add-hook 'visual-line-mode-hook #'visual-fill-column-for-vline)

;; Shell
(setopt shell-file-name "fish")
(setopt ghostel-shell "fish")

(defun +private/read-file-to-string (file)
  (format "%s" (doom-file-read file :by 'read)))

;; Better Jumper
(with-eval-after-load 'better-jumper
  (advice-add #'push-button :around #'doom-set-jump-a))

;; IRC
(with-eval-after-load 'circe
  (set-irc-server! "irc.libera.chat"
    `(:tls t
      :port 6697
      :nick "sisyph0s"
      :sasl-username "sisyph0s"
      :sasl-password ,(+private/read-file-to-string "~/.config/sops-nix/secrets/irc/libera")
      :channels ("#emacs"))))

;; LLM
(with-eval-after-load 'gptel
  (let* ((gemini-api (+private/read-file-to-string "~/.config/sops-nix/secrets/llm/gemini"))
         (gemini-backend (gptel-make-gemini "Gemini" :key gemini-api :stream t)))
    (setq
     gptel-model 'gemini-3.5-flash
     gptel-backend gemini-backend)))

;; LLM - Agent shell
(require 'acp)
(require 'agent-shell)

(use-package! agent-shell
  :commands (agent-shell-anthropic-start-claude-code)
  :config
  ;; Fail loudly if the variable ever disappears: otherwise agent-shell would
  ;; silently launch the adapter on the host instead of in the VM.
  (unless (boundp 'agent-shell-anthropic-claude-acp-command)
    (error "agent-shell-anthropic-claude-acp-command is gone: the agent would run on the host"))

  (setq
   ;; Run the agent inside the VM (Home Manager wrapper; refuses outside ~/agent).
   agent-shell-anthropic-claude-acp-command '("agent-vm-acp")

   agent-shell-anthropic-default-model-id "sonnet"

   ;; The wrapper needs HOME, PATH and possibly SSH_AUTH_SOCK, and the default
   ;; environment for the agent process is minimal.
   agent-shell-anthropic-claude-environment
   (agent-shell-make-environment-variables :inherit-env t)

   ;; Don't let the agent read/write host files through Emacs over ACP. It edits
   ;; the project itself, inside the VM.
   agent-shell-text-file-capabilities nil

   agent-shell-anthropic-authentication
   (agent-shell-anthropic-make-authentication :login t))

  ;; Evil state-specific RET behavior: insert mode = newline, normal mode = send
  (evil-define-key 'insert agent-shell-mode-map (kbd "RET") #'newline)
  (evil-define-key 'normal agent-shell-mode-map (kbd "RET") #'comint-send-input)
  ;; Configure *agent-shell-diff* buffers to start in Emacs state
  (add-hook 'diff-mode-hook
            (lambda ()
              (when (string-match-p "\\*agent-shell-diff\\*" (buffer-name))
                (evil-emacs-state)))))

(map! :leader
      (:prefix "o"
       :desc "Clanker (VM)" "c" #'agent-shell-anthropic-start-claude-code))

;; The agent can write anything inside ~/agent, including .git/config. Stop Emacs
;; (vc-git, diff-hl) from running git on the host inside those repos.
(with-eval-after-load 'vc
  (setq vc-ignore-dir-regexp
        (format "%s\\|%s" vc-ignore-dir-regexp
                (regexp-quote (expand-file-name "~/agent/")))))

;; Which Key
(with-eval-after-load 'which-key
  (setopt which-key-idle-delay 0.2)
  (setopt which-key-prefix-prefix "+"))

(setopt fill-column 80
        message-fill-column 80)

;; Org
(with-eval-after-load 'org-modern
  (setopt org-modern-tag nil
          org-modern-todo nil
          org-modern-priority nil))


(with-eval-after-load 'org
  (add-hook 'org-mode-hook #'visual-line-mode)

  ;; Org crypt
  (setopt org-crypt-key user-mail-address)

  ;; Org Modern
  (setopt org-modern-star 'replace)
  (setopt org-modern-replace-stars "◉○")

  ;; Org appear
  (setopt org-appear-autolinks t)

  ;; Org Agenda
  (setopt org-todo-keywords '((sequence "TODO(t)" "REPEAT(s)" "WAIT(w)" "HOLD(h)" "IDEA(i)"
                               "|" "DONE(d)")
                              (sequence "[ ](T)" "[-](S)" "[?](W)" "|" "[X](D)")
                              (sequence "|" "OKAY(o)" "YES(y)" "NO(n)")))

  (setopt org-log-done 'time
          org-hide-emphasis-markers t
          org-agenda-start-with-log-mode t
          org-agenda-clockreport-parameter-plist '(:maxlevel 2 :block today :step day)
          org-agenda-files '("~/org" "~/org/roam/private.org" "~/org/roam/doctoral.org"))


  (setopt org-agenda-tags-todo-honor-ignore-options t
          org-agenda-span 7
          org-agenda-todo-ignore-scheduled 'all
          org-agenda-todo-ignore-deadlines 28)

  (setopt org-capture-templates '(("t" "Personal todo" entry
                                   (file +org-capture-todo-file)
                                   "* TODO %?\n%i\n%a" :prepend t)))

  ;; Org Roam
  (setopt org-roam-capture-templates
          '(("d" "default" plain
             "%?"
             :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org" "#+title: ${title}\n") :unnarrowed t)
            ("f" "fleeting note" plain
             "%?"
             :target (file+head "fleeting/%<%Y%m%d%H%M%S>-${slug}.org" "#+title: ${title}\n") :unnarrowed t)
            ("b" "book notes" plain
             "* Source\n\nAuthor: %^{Author}\nTitle: ${title}\nYear: %^{Year}\n\n* Summary\n\n%?"
             :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org" "#+title: ${title}\n")
             :unnarrowed t))

          org-roam-dailies-capture-templates
          `(("d" "default" plain ""
             :target (file+head "%<%Y-%m-%d>.org"
                                ,(with-temp-buffer
                                   (insert-file-contents
                                    (expand-file-name "templates/roam-daily.org" doom-user-dir))
                                   (buffer-string)))
             :unnarrowed t)))

  (setopt citar-bibliography '("~/org/references.bib" "~/org/parperos.bib")))

(with-eval-after-load 'org-download
  (setopt org-download-screenshot-method "grim -g $(slurp -d) %s"))

(use-package! websocket
  :after org-roam)

(use-package! org-roam-ui
  :after org-roam ;; or :after org
  ;;         normally we'd recommend hooking orui after org-roam, but since org-roam does not have
  ;;         a hookable mode anymore, you're advised to pick something yourself
  ;;         if you don't care about startup time, use
  ;;  :hook (after-init . org-roam-ui-mode)
  :config
  (setopt org-roam-ui-sync-theme t
          org-roam-ui-follow t
          org-roam-ui-update-on-save t
          org-roam-ui-open-on-start t))

;; Rust
(with-eval-after-load 'rustic
  (setopt rustic-indent-where-clause t)

  ;; Patch rustfmt config
  (set-formatter! 'rustfmt '("rustfmt" "--edition" "2024" "--quiet" "--emit" "stdout")))

;; To enable features, enable in .dir-locals.el: lsp-rust-features [ "all" ]

;; Nix
(with-eval-after-load 'nix-ts-mode
  (set-formatter! 'alejandra '("alejandra" "--quiet") :modes '(nix-mode nix-ts-mode))
  (let ((nix-rules (assoc 'nix nix-ts-mode-indent-rules)))
    (when nix-rules
      (setf (cdr nix-rules)
            (append '(((parent-is "function_expression") parent-bol 0))
                    (cdr nix-rules))))))

;; C/C++
(setopt c-ts-mode-indent-offset 4)

(defun my/consult-lsp-file-symbols ()
  "Consult LSP File Symbols with Category"
  (interactive)
  (consult-lsp-file-symbols t))

(setopt projectile-auto-discover t
        projectile-project-search-path '(("~/src" . 2)
                                         ("~/src/work/" . 2)
                                         ("~/tmp/" . 1)))

(use-package! lsp-mode)
(with-eval-after-load 'lsp-mode
  (setopt lsp-headerline-breadcrumb-enable t
          lsp-enable-snippet nil
          lsp-signature-doc-lines 8)
  (add-to-list 'lsp-language-id-configuration '(typst-ts-mode . "typst"))
  (lsp-register-client (make-lsp-client
                        :new-connection (lsp-stdio-connection "tinymist")
                        :activation-fn  (lsp-activate-on "typst")
                        :server-id 'tinymist))

  (add-hook 'typst-ts-mode-local-vars-hook #'lsp! 'append)
  (map! :leader
        (:prefix "c"
         "j" nil
         "J" nil
         :desc "Jump to symbol in current file" "j" #'my/consult-lsp-file-symbols
         :desc "Jump to symbol in current workspace" "J" #'consult-lsp-symbols)))

(use-package! typst-ts-mode
  :config
  (setopt typst-ts-indent-offset 2))

;; Hledger
(setopt ledger-binary-path "hledger.sh"
        ledger-default-date-format "%Y-%m-%d"
        ledger-mode-should-check-version nil
        ledger-report-auto-width nil
        ledger-report-links-in-register nil
        ledger-report-native-highlighting-arguments '("--color=always")
        ledger-reports '(("bal" "%(binary) -f %(ledger-file) bal -t")
                         ("reg" "%(binary) -f %(ledger-file) reg")
                         ("payee" "%(binary) -f %(ledger-file) reg payee:%(payee)")
                         ("account" "%(binary) -f %(ledger-file) reg %(account)")))
(add-to-list 'auto-mode-alist '("\\.journal\\'" . ledger-mode))

;; Just mode
;; (add-hook 'just-mode-hook (lambda () (dtrt-indent-mode 0)))

;; Keymaps
(define-key input-decode-map "\C-i" [C-i])

;; Indent bars
(setopt indent-bars-no-descend-lists t
        indent-bars-treesit-support t
        indent-bars-treesit-wrap '((rust arguments parameters))
        indent-bars-treesit-scope '((rust trait_item impl_item
                                     macro_definition macro_invocation
                                     struct_item enum_item mod_item
                                     const_item let_declaration
                                     function_item for_expression
                                     if_expression loop_expression
                                     while_expression match_expression
                                     match_arm call_expression
                                     token_tree token_tree_pattern
                                     token_repetition)))

;; Beancount Indent
(with-eval-after-load 'beancount
  (setopt beancount-transaction-indent 4))
