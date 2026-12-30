;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(setq user-full-name "Sacha Muszlak"
      user-mail-address "sacha@muszlak.com")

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
(setq doom-font (font-spec :family "IosevkaTerm NF" :size 16 :weight 'regular)
      doom-variable-pitch-font (font-spec :family "IosevkaTerm NFP" :size 16)
      doom-big-font (font-spec :family "IosevkaTerm NF" :size 18))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)
;; Specify both a dark and light theme, like so and Doom will choose which one
;; to load based on your system light/dark setting:
;;
;;   (setq doom-theme '(doom-one   . doom-one-light))   ; (DARK . LIGHT)
;;
;; If you want more pro-active theme switching based on OS light/dark mode, look
;; up the `auto-dark' package.

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")

;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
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


(setq ispell-program-name "hunspell")
(setq ispell-dictionary "fr_FR") ;; Use "fr_CA" or "fr_BE" for other variants if installed

;; Remember that the website version of this manual shows the latest
;; developments, which may not be available in the package you are
;; using.  Instead of copying from the web site, refer to the version
;; of the documentation that comes with your package.  Evaluate:
;;
;;     (info "(denote) Sample configuration")
(use-package denote
  :ensure t
  :hook (dired-mode . denote-dired-mode)
  :bind
  (("C-c n n" . denote)
   ("C-c n r" . denote-rename-file)
   ("C-c n l" . denote-link)
   ("C-c n b" . denote-backlinks)
   ("C-c n d" . denote-dired)
   ("C-c n g" . denote-grep))
  :config
  (setq denote-directory (expand-file-name "~/Documents/notes/"))

  ;; Automatically rename Denote buffers when opening them so that
  ;; instead of their long file name they have, for example, a literal
  ;; "[D]" followed by the file's title.  Read the docstring of
  ;; `denote-rename-buffer-format' for how to modify this.
  (denote-rename-buffer-mode 1))

;; Formatting

;;#+BEGIN_SRC emacs-lisp
(setq-default
 fill-column 80                  ; set line-wrapping column to 100
 word-wrap t                     ; enable word wrap so lines are wrapped at nearest space
 ;; TODO: Investigate these further
 ;;truncate-lines t
 ;;truncate-partial-width-windows 50
 )


;; Just and Justfile support
;; TODO testing and validation
(use-package! justl
  :config
  (map! :n "e" 'justl-exec-recipe))



(after! org-incoming
  (setq org-incoming-directory "~/org/inbox")
  (map! :leader
        :prefix "m n"
        :desc "Incoming" "i" #'org-incoming))

(after! org-mode
  ;; To save the clock history across Emacs sessions, use:
  (setq org-clock-persist 'history)
  (org-clock-persistence-insinuate)
  ;; org refile setup from
  ;; https://sachachua.com/blog/2015/02/learn-take-notes-efficiently-org-mode/
  (setq org-refile-targets '((org-agenda-files . (:maxlevel . 6))))
  )

;; ;; Org-catpure fine tunning
;; ;;Use this as command and not the org-capture sh script
;; ;; /usr/bin/emacsclient -c -e '(org-capture)'
;; ;; I've mapped it to F9
;; ;; may be try C-S-c  or C-M-c ?
;; ;;
;; ;;This hook to get emacs org-capture put the emacs frame (in Emacs parlance) on top of the others
;; (add-hook 'server-switch-hook #'select-frame-set-input-focus)

;; ;; catpure template adapted for Ubuntu Wayland and Gnome
;; ;; samusz Added <2026-09-20 Sun>

;; (defvar my/capture-context "" "Window title at capture time.")

;; (defun my/capture-with-context (context)
;;   "Start org-capture with CONTEXT as the source window."
;;   (setq my/capture-context context)
;;   (org-capture nil "c"))

;; (defun my/capture-template ()
;;   (format "- %?  \n  :PROPERTIES:\n  :from: %s \n  :END:" my/capture-context))

;;                                         (setq org-capture-templates
;;                                               (append org-capture-templates
;;                                                       '(("c" "Contextual note"
;;                                                          item
;;                                                          (file+headline "~/org/inbox.org" "Inbox")
;;                                                          (function my/capture-template)))))

;;                                         (defvar my/capture-context "" "Window title at capture time.")

;;                                         (defun my/capture-with-context (context)
;;                                           "Start org-capture with CONTEXT as the source window."
;;                                           (setq my/capture-context context)
;;                                           (org-capture nil "c"))

;;                                         (defun my/capture-template ()
;;                                           (format "- %?  \n  :PROPERTIES:\n  :from: %s \n  :END:" my/capture-context))

;;                                         (setq org-capture-templates
;;                                               (append org-capture-templates
;;                                                       '(("c" "Contextual note"
;;                                                          item
;;                                                          (file+headline "~/org/inbox.org" "Inbox")
;;                                                          (function my/capture-template)))))


;; Org alert
;; from System Crafter
;;
(use-package! org-alert
  :ensure t
  :custom (alert-default-style 'notifications)
  :config
  (setq org-alert-interval 2000
        org-alert-notification-title "Org-Alert Reminder!")
  (org-alert-enable))

;; org bock capf completion at point with < 

(use-package! org-block-capf
  :ensure t
  :config
  (add-hook 'org-mode-hook #'org-block-capf-add-to-completion-at-point-functions))

;; Org contacts
(use-package! org-contacts
  :after org
  :ensure t
  :config
  ;; Files with contacts
  (setq org-contacts-files '("~/org/contacts.org"))

  ;; Add a capture model for contacts
  (setq org-capture-templates
        (append org-capture-templates
                '(("c" "Contact" entry (file+headline "~/org/contacts.org" "Contacts")
                   "* %(org-contacts-template-name)\n:PROPERTIES:\n:EMAIL: %^{Email}\n:\n:TAGS: %^{tags}\nLocation: %^{address}\n:END:"
                   :empty-lines 1)))))

(after! citar
  (setq! citar-bibliography '("~/org/references/references.bib")
         citar-library-paths '("~/org/references/library/files/")
         citar-notes-paths '("~/org/references/notes/")))

;; Pour les notes de lecture, il suffit de :
;; Placer des fichiers .org dans citar-notes-paths
(setq org-capture-templates
      (append
       '(("r" "Référence" plain
          (file+head "~/org/references/notes/${citekey}.org"
                     "#+TITLE: ${title}\n#+CITEKEY: ${citekey}\n\n* Résumé\n\n* Notes\n"))
         )
       org-capture-templates))

;; adjust the font size transiently (e.g., for screen sharing)
;; while ensuring the minibuffer and which-key popups scale as well,
;; use the following custom function which applies to the entire frame:
(setq default-font-size-pt 16)

(defun modi/font-size-adj (&optional arg)
  "Adjust frame font size globally, including minibuffer and which-key."
  (interactive "p")
  (if (= arg 0)
      (setq font-size-pt default-font-size-pt)
    (setq font-size-pt (+ font-size-pt arg)))
  (set-face-attribute 'default nil :height (* font-size-pt 10)))

(defun modi/font-size-incr () (interactive) (modi/font-size-adj +1))
(defun modi/font-size-decr () (interactive) (modi/font-size-adj -1))
(defun modi/font-size-reset () (interactive) (modi/font-size-adj 0))


;; Load Polymode before loading the mixed TLA+/PlusCal mode.
(use-package polymode
  :ensure t)

(use-package tla-pcal-mode
  :ensure t
  :init
  (require 'polymode)
  :mode ("\\.tla\\'" . tla-pcal-mode))

(use-package tla-tools
  :ensure t
  :config
  (tla-tools-error-regexp-add))

;; Interactive — prompts for a value 0–100
(map! "C-c t" #'doom/set-frame-opacity)

;; Or with a prefix for quick presets
(map! "C-c t i" #'doom/set-frame-opacity)  ;; interactive (prompt)
(map! "C-c t m" (lambda () (interactive) (doom/set-frame-opacity 90)))
(map! "C-c t f" (lambda () (interactive) (doom/set-frame-opacity 100)))



;; org +dragndrop
;; to drag and drop images from browser in org mode files
(after! org-download
  (setq org-download-method 'directory          ;; 'attach or 'directory
        org-download-image-dir "images"          ;; subdirectory relative to the org file
        org-download-heading-lvl nil             ;; nil = flat dir; 2 = under heading level 2
        org-download-timestamp "%Y%m%d-%H%M%S_"  ;; prefix filenames with a timestamp
        org-image-actual-width 600))             ;; max display width in pixels

;; org +noter
;; Notes are stored as Org headings with a :NOTER_PAGE: property,
;; so they're plain text you can search, link, export, and roam.
(after! org-noter
  (setq org-noter-notes-search-path '("~/org/notes/")
        org-noter-always-create-frame nil
        org-noter-hide-other nil
        org-noter-separate-notes-from-heading t))
;; Workflow
;; 1. Open a PDF in Emacs (C-x C-f paper.pdf)
;; 2. Run M-x org-noter
;;    it finds (or creates) the associated .org notes file and splits the window
;; 3. Insert a note — press i in the PDF window:
;;    org-noter-insert-note — new heading with page reference
;;    org-noter-insert-precise-note — also captures the exact text position (y-offset on the page)
;; 4. Navigate — M-p / M-n jump to previous/next note; scrolling the PDF auto-syncs the notes pane
;; 5. Create a skeleton — M-x org-noter-create-skeleton
;; imports the PDF's outline/TOC (and existing highlights) as a pre-structured notes file
;; Hook to add skeleton if empty
(after! org-noter
  (defun my/org-noter-auto-skeleton ()
    "Create a skeleton automatically if the notes buffer is empty."
    (when (and (eq major-mode 'org-mode)
               (org-noter--session)
               (null (org-noter--session-notes-buffer (org-noter--session))))
      (org-noter-create-skeleton))
    ;; Fallback: buffer exists but has no headings yet
    (when (and (eq major-mode 'org-mode)
               (org-noter--session)
               (let ((nb (org-noter--session-notes-buffer (org-noter--session))))
                 (when nb
                   (with-current-buffer nb
                     (save-excursion
                       (goto-char (point-min))
                       (not (search-forward "\n* " (point-max) t))))))
               (org-noter-create-skeleton)))
    (add-hook 'org-noter-mode-hook #'my/org-noter-auto-skeleton))
  )

;; Presentation and Org Addons
(use-package! org-tree-slide
  :config
  (setq org-tree-slide-skip-outline-level 4
        org-tree-slide-skip-done nil))
(map! :map org-mode-map
      :n "<f8>" #'org-tree-slide-mode
      :n "S-<f8>" #'org-tree-slide-skip-done-toggle)
