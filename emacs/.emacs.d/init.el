;;; -*- lexical-binding: t; -*-
;; 包源：early-init.el 中已设置；这里重复一份，兼容不加载 early-init 的
;; 场景（如 batch / daemon），保证任何启动方式下包源都正确。
(setq package-archives '(("gnu"   . "https://mirrors.tuna.tsinghua.edu.cn/elpa/gnu/")
                         ("melpa" . "https://mirrors.tuna.tsinghua.edu.cn/elpa/melpa/")))
;; 幂等调用：交互式启动时 Emacs 27+ 已自动初始化，这里重复调用无害。
(package-initialize)

;; 高亮当前行
(global-hl-line-mode t)

;; 备份文件：集中到 backups/，并保留多个历史版本
(setq backup-directory-alist
      `(("." . ,(expand-file-name "backups" user-emacs-directory))))
(setq version-control t        ; 开启版本号备份
      kept-new-versions 5
      kept-old-versions 2
      delete-old-versions t)

;; 自动保存文件：集中到 auto-saves/
;; 注意：Emacs 不会自动创建这个目录，必须显式 mkdir，
;;       否则自动保存会静默失败（我踩过这个坑）。
(setq auto-save-file-name-transforms
      `((".*" ,(expand-file-name "auto-saves/" user-emacs-directory) t)))
(make-directory (expand-file-name "auto-saves" user-emacs-directory) t)

;; ==========================================
;; 4. 字体
;; ==========================================
(set-frame-font "Iosevka Nerd Font 16" nil t)

;; 中文/日文/韩文用 Sarasa Gothic SC；扩展 B 生僻字回退到 HanaMinB
(dolist (script '(han cjk-misc kana hangul bopomofo))
  (set-fontset-font t script (font-spec :family "Sarasa Gothic SC")))
(set-fontset-font t 'han (font-spec :family "HanaMinB") nil 'append)

;; UTF-8 编码
(set-language-environment "UTF-8")
(setq-default buffer-file-coding-system 'utf-8)

;; ==========================================
;; 5. 编辑体验增强（Emacs 内置功能）
;; ==========================================
(show-paren-mode 1)              ; 括号高亮匹配
(delete-selection-mode 1)        ; 选中文字后输入直接替换
(global-auto-revert-mode 1)      ; 文件被外部改动时自动刷新
(save-place-mode 1)              ; 记住上次光标位置
(recentf-mode 1)                 ; 记住最近打开的文件
(column-number-mode 1)           ; 状态栏显示列号
(setq recentf-max-saved-items 50)
(global-set-key (kbd "C-,") 'duplicate-dwim)

;; M-x grep: 
(setq grepprg "rg --vimgrep --color never")
(setq grep-args "")


;; ==========================================
;; 窗口分割：始终上下分屏
;; ==========================================
;; Emacs 30 用这两个阈值控制 display-buffer 的分割方向：
;;   split-height-threshold = 0    → 高度允许就优先上下分
;;   split-width-threshold  = nil  → 永远不左右分
(setq split-height-threshold 0
      split-width-threshold nil)


(global-unset-key (kbd "C-\\"))
(setq default-input-method nil)

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file)

;; (use-package zenburn-theme
;;   :ensure t
;;   :config
;;   (load-theme 'zenburn t))

(use-package gruber-darker-theme
  :ensure t
  :config
  (load-theme 'gruber-darker t))


;; ---- smartparens：智能括号补全（替代 electric-pair-mode）----
;; 还能自动包裹选中文字：选中后敲 ( 自动变成 (选中内容)。
;; strict 设为 language：只在编程语言模式下补全，注释/字符串里不乱补。
(use-package smartparens
  :ensure t
  :config
  (smartparens-global-mode 1)
  (setq smartparens-strict-parens 'language
        smartparens-global-strict 'language))

;; ---- vertico：minibuffer 补全导航 ----
(use-package vertico
  :ensure t
  :config
  (require 'vertico-directory)
  (vertico-mode 1)
  (vertico-multiform-mode 1)
  ;; 按类别配置显示模式
  (setq vertico-multiform-categories
        '((buffer  flat)
          (file    flat (vertico-cycle . t) (:keymap . vertico-directory-map))
          (command reverse)
          (default  vertico)))
  )

;; ---- corfu：补全候选显示 ----
;; eglot 通过 completion-at-point-functions 提供补全，corfu 负责显示候选。
;; corfu-auto 设为 nil，只在手动 C-M-i 时弹出，不自动弹。
(use-package corfu
  :ensure t
  :hook (prog-mode . corfu-mode)
  :hook (corfu-mode . corfu-popupinfo-mode)
  :config
  (setq corfu-auto nil
        corfu-auto-prefix 1))

;; ---- orderless：补全匹配风格 ----
(use-package orderless
  :ensure t
  :config
  (setq completion-styles '(orderless basic)
        completion-category-overrides
        '((file (styles basic partial-completion)))))



;; ==========================================
;; eglot：轻量 LSP 客户端，只做补全/跳转，不开诊断
;; ==========================================
(use-package eglot
  :config
  ;; 关闭诊断（flymake），错误靠 compile/grep
  (setq eglot-stay-out-of '(flymake))

  ;; eglot 内置能识别 rust-analyzer / basedpyright-langserver / clangd
  ;;(add-hook 'rust-mode-hook          #'eglot-ensure)
  (add-hook 'rust-ts-mode-hook       #'eglot-ensure)
  (add-hook 'python-mode-hook        #'eglot-ensure)
  (add-hook 'python-ts-mode-hook     #'eglot-ensure)
  )

(use-package magit
  :ensure t)

(use-package move-text
  :ensure t
  :config
  (global-set-key (kbd "M-p") 'move-text-up)
  (global-set-key (kbd "M-n") 'move-text-down))

;; ---- Rust 编译错误跳转 ----
;; 仅加载 rust-compile（错误正则），编辑用 rust-ts-mode，不加载 rust-mode
(require 'rust-compile)

(use-package cargo-mode
  :ensure t
  :hook
  (rust-ts-mode . cargo-minor-mode)
  :config
  (setq compilation-scroll-output t))

;; ---- next-error（grep/compile 跳转）：复用窗口，避免越跳越多 ----
;; 从 *grep* / *compilation* 里按 RET 跳转时，compilation-goto-locus 会
;; 用 pop-to-buffer 把目标文件显示到“另一个窗口”。默认只有目标文件已经
;; 显示在某个窗口里时才复用它，否则就切分/新开窗口；于是每跳到一个还没
;; 显示的文件就会多一个窗口。这里改成：能复用就复用，否则替换一个已有窗口。
(defun my/next-error-reuse-window (orig &rest args)
  (let ((display-buffer-base-action
         '((display-buffer-reuse-window display-buffer-use-some-window))))
    (apply orig args)))
(advice-add 'compilation-goto-locus :around #'my/next-error-reuse-window)

(use-package treesit-auto
  :ensure t
  :config
  (setq treesit-auto-install 'prompt)
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))

;; multiple-cursors 
(require 'multiple-cursors)
;; 按行添加光标
(global-set-key (kbd "C-S-c C-S-c") 'mc/edit-lines)

(global-set-key (kbd "C->") 'mc/mark-next-like-this)
(global-set-key (kbd "C-<") 'mc/mark-previous-like-this)
(global-set-key (kbd "C-c C-<") 'mc/mark-all-like-this)

(add-hook 'magit-status-mode-hook   #'multiple-cursors-mode)
(add-hook 'compilation-mode-hook    #'multiple-cursors-mode)
(add-hook 'dired-mode-hook          #'multiple-cursors-mode)

