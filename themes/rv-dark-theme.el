;;; rv-dark-theme.el --- Dark theme from the ruivieira.dev palette -*- lexical-binding: t; -*-

;;; Commentary:

;; The dark palette of https://ruivieira.dev/: #1b1815 background, #ebdbb2
;; text, #fe8019 accent.  The faces themselves live in rv-themes.el, which both
;; rv themes share.

;;; Code:

(require 'rv-themes)

(deftheme rv-dark "Dark theme built from the ruivieira.dev palette.")

(rv-themes--install 'rv-dark 'dark)

(provide-theme 'rv-dark)

;;; rv-dark-theme.el ends here
