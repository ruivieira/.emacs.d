;;; init.el --- Rui's init file  -*- lexical-binding: t; -*-

;;; Window chrome

;; Doom turns both off in its own startup rather than theming them, because
;; their frame-parameter juggling costs a redraw and a themed scroll bar still
;; does not match a treemacs frame.
(tool-bar-mode -1)
(scroll-bar-mode -1)

;;; Font

(defgroup rv nil
  "Rui's local settings."
  :group 'emacs)

(defcustom rv-font-family "JetBrainsMono Nerd Font Mono"
  "Family used for the default (text) face.
The desktop's font size is still used.  Falls back to the desktop's
interface font when this family is not installed."
  :type 'string
  :group 'rv)

(defcustom rv-font-scale 0.9
  "Factor applied to the desktop's font size for the default face.
JetBrains Mono is wide, so slightly under desktop size reads better."
  :type 'number
  :group 'rv)

(defun rv--system-font ()
  "Return the desktop interface font as a cons (FAMILY . POINTS).
Reads the GNOME settings, which is what the rest of the desktop uses,
including any text scaling factor.  Returns nil when those settings
are unavailable, so a non-GNOME session keeps the Emacs default."
  (when-let* ((gsettings (executable-find "gsettings"))
              (raw (ignore-errors
                     (string-trim
                      (shell-command-to-string
                       (concat gsettings
                               " get org.gnome.desktop.interface font-name; "
                               gsettings
                               " get org.gnome.desktop.interface text-scaling-factor")))))
              (lines (split-string raw "\n" t))
              ;; font-name is reported as 'Adwaita Sans 11'
              (font (car lines))
              (parsed (and (string-match
                            "\\`['\"]\\(.*\\) \\([0-9.]+\\)['\"]\\'" font)
                           (cons (match-string 1 font)
                                 (string-to-number (match-string 2 font)))))
              (family (car parsed))
              ;; text-scaling-factor is a bare decimal such as 1.25
              (scale (if (cdr lines)
                         (string-to-number (string-trim (cadr lines)))
                       1.0)))
    (when (and (find-font (font-spec :family family))
               (> scale 0))
      (cons family (* (cdr parsed) scale)))))

(defun rv--text-font ()
  "Return (FAMILY . POINTS) for the default face.
The size comes from the desktop; the family is `rv-font-family' when
it is installed, and the desktop's own interface font otherwise."
  (when-let* ((system (rv--system-font)))
    (cons (if (and (stringp rv-font-family)
                   (find-font (font-spec :family rv-font-family)))
              rv-font-family
            (car system))
          (if (and (numberp rv-font-scale) (> rv-font-scale 0))
              (* (cdr system) rv-font-scale)
            (cdr system)))))

(defun rv-apply-font ()
  "Set the default face to `rv-font-family' at the desktop's font size."
  (interactive)
  (when (display-graphic-p)
    (when-let* ((font (rv--text-font)))
      ;; FRAMES t also records the font for frames created later.
      (set-frame-font (font-spec :family (car font) :size (cdr font)) nil t))))

(rv-apply-font)

;;; Packages

(require 'package)

;; MELPA is not one of the default archives, and treemacs is published there.
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

;; Interactive startup activates installed packages before loading this file, but
;; --batch does not, so activate here too to keep `require' working in both.
(package-initialize)

(unless (package-installed-p 'treemacs)
  (unless package-archive-contents
    (package-refresh-contents))
  (package-install 'treemacs))

(dolist (package '(nerd-icons treemacs-nerd-icons))
  (unless (package-installed-p package)
    (unless package-archive-contents
      (package-refresh-contents))
    (package-install package)))

;;; Icons

(defcustom rv-icons-font-family "Symbols Nerd Font Mono"
  "Family nerd-icons draws its glyphs with.
That is the dedicated symbols font shipped with the Nerd Fonts release.
When it is not installed, the text font is used instead: the configured
family is a Nerd Fonts patch and carries the same glyphs."
  :type 'string
  :group 'rv)

;; Must be set before nerd-icons is loaded: each icon bakes the family in.
;; Defined by nerd-icons, which must not be loaded before this is set: every
;; icon bakes the family into its face spec at definition time.
(defvar nerd-icons-font-family)

(setq nerd-icons-font-family
      (if (find-font (font-spec :family rv-icons-font-family))
          rv-icons-font-family
        rv-font-family))

;;; Treemacs

(require 'treemacs)

(defcustom rv-treemacs-start t
  "Whether to open the treemacs sidebar at startup."
  :type 'boolean
  :group 'rv)

(defun rv-treemacs-startup ()
  "Open the treemacs sidebar for an interactive session.
On the very first run the workspace is empty, so treemacs asks for the
root of the first project and remembers it from then on."
  (interactive)
  (unless noninteractive
    (treemacs)))

;; nerd-icons gives every file type one coherent glyph set instead of a
;; mixture of treemacs' own images and text fallbacks. Doom configures
;; treemacs the same way, and these are its settings.
(require 'treemacs-nerd-icons)
(treemacs-load-theme "nerd-icons")

(setq treemacs-width 30
        treemacs-follow-after-init t
        treemacs-is-never-other-window t
        treemacs-sorting 'alphabetic-case-insensitive-asc
        treemacs-git-mode 'deferred  ; git status once the tree settles
        treemacs-collapse-dirs 3     ; "a/b/c" as one node, as Doom does
        treemacs-persist-file (expand-file-name ".cache/treemacs-persist"
                                                user-emacs-directory)
        treemacs-last-error-persist-file (expand-file-name
                                          ".cache/treemacs-last-error-persist"
                                          user-emacs-directory))

;; Following the cursor is jarring, which is why Doom switches it off too.
(treemacs-follow-mode -1)

(when rv-treemacs-start
  (add-hook 'emacs-startup-hook #'rv-treemacs-startup))

;;; Theme

;; The theme files require rv-themes, so their directory also goes on the
;; `load-path' and not only on the theme search path.
(let ((themes (expand-file-name "themes" user-emacs-directory)))
  (add-to-list 'custom-theme-load-path themes)
  (add-to-list 'load-path themes))

(defcustom rv-theme 'system
  "Theme to load at startup.
`system' follows the desktop's colour scheme, `dark' and `light' pick the
matching rv theme, and nil loads no theme."
  :type '(choice (const :tag "Follow the desktop" system)
                 (const :tag "Dark" dark)
                 (const :tag "Light" light)
                 (const :tag "None" nil))
  :group 'rv)

(defun rv--desktop-prefers-light-p ()
  "Return non-nil when the desktop asks for a light colour scheme."
  (when-let* ((gsettings (executable-find "gsettings")))
    (string-match-p
     "prefer-light"
     (ignore-errors
       (shell-command-to-string
        (concat gsettings " get org.gnome.desktop.interface color-scheme"))))))

(defun rv--theme-choice (choice)
  "Return the theme symbol CHOICE selects, resolving `system'."
  (pcase (if (eq choice 'system)
             (if (rv--desktop-prefers-light-p) 'light 'dark)
           choice)
    ('light 'rv-light)
    (_ 'rv-dark)))

(defun rv-load-theme ()
  "Load the rv theme `rv-theme' selects, replacing the other one."
  (interactive)
  (when rv-theme
    (let ((theme (rv--theme-choice rv-theme)))
      (dolist (other '(rv-dark rv-light))
        (when (and (not (eq other theme)) (custom-theme-enabled-p other))
          (disable-theme other)))
      (load-theme theme t))))

(defun rv-toggle-theme ()
  "Switch between the light and dark rv themes."
  (interactive)
  (setq rv-theme (if (custom-theme-enabled-p 'rv-dark) 'light 'dark))
  (rv-load-theme)
  (message "Loaded %s" rv-theme))

(rv-load-theme)

;;; Custom
; set the normal CUA mode
(cua-mode t)
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(inhibit-startup-screen t))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

;;; init.el ends here
