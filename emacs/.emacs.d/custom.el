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
 '(compilation-auto-jump-to-first-error 'first-known)
 '(compilation-scroll-output t)
 '(custom-safe-themes
   '("71ff2f817f051ea43c04d2d0f209c2445d06355243fe94d7e00007539fbc471b"
     "01a9797244146bbae39b18ef37e6f2ca5bebded90d9fe3a2f342a9e863aaa4fd"
     default))
 '(display-line-numbers 'relative)
 '(duplicate-line-final-position 1)
 '(duplicate-region-final-position 1)
 '(inhibit-startup-screen t)
 '(package-selected-packages
   '(cargo-mode corfu gruber-darker-theme magit markdown-ts-mode
		move-text mowedline orderless rust-mode smartparens
		treesit-auto vertico))
 '(split-window-preferred-direction 'vertical)
 '(warning-minimum-level :error))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )


