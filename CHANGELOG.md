# Changelog

All notable changes to this Emacs configuration are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- The treemacs file-tree sidebar, installed from MELPA on first start and
  opened at startup (`rv-treemacs-start`, `M-x rv-treemacs-startup`), 30 columns
  wide, with deferred git status. Treemacs asks for the root of the first
  project once and remembers it.
- MELPA to `package-archives`.
- File-local `lexical-binding` cookie in `init.el`; Emacs 31 warns at startup
  when an init file does not declare its Lisp dialect.
- `rv-font-family` option selecting the family for the default (text) face,
  defaulting to `JetBrainsMono Nerd Font Mono`. When that family is not
  installed, the desktop's own interface font is used instead.
- `rv-font-scale` option scaling the desktop font size for the default face,
  defaulting to `0.9` because JetBrains Mono is comparatively wide.
- `rv-apply-font` command re-reading the desktop font settings and applying them
  to the current session without a restart.

### Changed

- The default face takes its size from the GNOME interface font setting,
  including `text-scaling-factor`, so changing the desktop font size is
  reflected in Emacs rather than leaving the two out of step.
- The font is applied to existing and future frames, so a second frame opened
  with `make-frame` no longer falls back to the Emacs default font.
- Installed packages live in `elpa/` inside this repository, and the transient
  state Emacs and treemacs write to `.cache/`, both ignored by git.

### Removed

- The GUI tool bar.
