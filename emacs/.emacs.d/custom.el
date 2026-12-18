;;; -*- lexical-binding: t; -*-
;; ==========================================
;; custom.el —— 由 Emacs Custom 自动管理
;; 通过 M-x customize 修改设置并保存时，改动只会写入本文件，
;; 不会污染 init.el。请勿手动编辑本文件（会被覆盖）。
;; ==========================================

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(c-ts-mode-indent-offset 4)
 '(c-ts-mode-indent-style 'k&r)
 '(compilation-scroll-output t)
 '(display-line-numbers t)
 '(duplicate-line-final-position 1)
 '(duplicate-region-final-position 1)
 '(inhibit-startup-screen t)
 '(package-selected-packages
   '(cargo-mode corfu magit move-text multiple-cursors orderless
				rust-mode cargo-mode smartparens treesit-auto vertico))
 '(tab-width 4)
 '(warning-minimum-level :error))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )


