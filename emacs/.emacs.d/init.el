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

;; UTF-8 编码
(set-language-environment "UTF-8")
(setq-default buffer-file-coding-system 'utf-8)

;; ==========================================
;; 5. 编辑体验增强（Emacs 内置功能）
;; ==========================================
(show-paren-mode 1)              ; 括号高亮匹配
;; smartparens 接管括号补全（见下方包配置），此处不再启用 electric-pair-mode
(delete-selection-mode 1)        ; 选中文字后输入直接替换
(global-auto-revert-mode 1)      ; 文件被外部改动时自动刷新
(save-place-mode 1)              ; 记住上次光标位置
(recentf-mode 1)                 ; 记住最近打开的文件
(column-number-mode 1)           ; 状态栏显示列号
(setq recentf-max-saved-items 50)
(global-set-key (kbd "C-,") 'duplicate-dwim)

;; ==========================================
;; 窗口分割：始终上下分屏
;; ==========================================
;; Emacs 30 用这两个阈值控制 display-buffer 的分割方向：
;;   split-height-threshold = 0    → 高度允许就优先上下分
;;   split-width-threshold  = nil  → 永远不左右分
(setq split-height-threshold 0
      split-width-threshold nil)

;; C 缩进：4 空格，不用 Tab 字符
(setq c-default-style "linux"   ; linux 风格 = 4 空格（或用 "k&r"）
      c-basic-offset 4)
(add-hook 'c-mode-hook
          (lambda ()
            (setq indent-tabs-mode nil)   ; 用空格而不是 Tab 字符
            (setq tab-width 4)))          ; Tab 显示宽度也设 4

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
  (vertico-mode 1))

;; ---- corfu：补全候选显示 ----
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

;; (use-package eglot
;;  :hook ((c-mode . eglot-ensure)))
;;         (rust-ts-mode . eglot-ensure)))
(use-package magit
  :ensure t)

(use-package move-text
  :ensure t
  :config
  (global-set-key (kbd "M-p") 'move-text-up)
  (global-set-key (kbd "M-n") 'move-text-down))

;; 滚动行为由 custom.el 的 compilation-scroll-output 'first-error 控制：
;; 有错误时自动滚到第一个错误处，无错误则不滚动。无需额外 hook。

;; ---- Rust：原生 compile + workspace root 定位 ----
;; 加载 rust-mode 仅为借用其 rust-compile 错误正则，
;; 让原生 compile 能正确解析 rustc 的 --> file:line:col 输出，
;; .rs 文件编辑仍走 rust-ts-mode，不受此影响。
(use-package rust-mode
  :ensure t)

;; 原生 compile 在 Rust 项目里自动定位 workspace root，
;; 解决在子目录打开 .rs 文件时错误路径解析不到的问题，其他编译不受影响。
(defun my/rust-workspace-root ()
  "返回当前 Rust workspace 的根目录；不在 cargo 项目里时返回 nil。"
  (let ((output (string-trim
                 (shell-command-to-string
                  "cargo locate-project --workspace --message-format=plain 2>/dev/null"))))
    (unless (string-empty-p output)
      (directory-file-name (file-name-directory output)))))

(defun my/compile-rust-workspace (orig &rest args)
  "around advice：Rust 模式下跑 cargo 时，自动在 workspace root 下编译。"
  (let ((command (car-safe args)))
    (if (and (memq major-mode '(rust-mode rust-ts-mode))
             command
             (string-match-p "\\bcargo\\b" command))
        (let ((root (my/rust-workspace-root)))
          (if root
              (let ((default-directory root))
                (apply orig args))
            (apply orig args)))
      (apply orig args))))

(advice-add 'compile :around #'my/compile-rust-workspace)

(add-to-list 'auto-mode-alist '("\\.rs\\'" . rust-ts-mode))

(use-package treesit-auto
  :ensure t
  :config
  (setq treesit-auto-install 'prompt)
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))
