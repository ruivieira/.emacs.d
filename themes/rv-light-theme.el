;;; rv-light-theme.el --- Light theme from the ruivieira.dev palette -*- lexical-binding: t; -*-

;;; Commentary:

;; The light palette of https://ruivieira.dev/: #fdfbf4 background, #17140f
;; text, #b34f04 accent.  The faces themselves live in rv-themes.el, which both
;; rv themes share.

;;; Code:

(require 'rv-themes)

(deftheme rv-light "Light theme built from the ruivieira.dev palette.")

(rv-themes--install 'rv-light 'light)

(provide-theme 'rv-light)

;;; rv-light-theme.el ends here
