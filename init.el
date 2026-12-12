;;; init.el --- Rui's init file  -*- lexical-binding: t; -*-

;;; Window chrome

(tool-bar-mode -1)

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

(setq treemacs-width 30
      treemacs-git-mode 'deferred)  ; git status once the tree settles

(when rv-treemacs-start
  (add-hook 'emacs-startup-hook #'rv-treemacs-startup))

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
