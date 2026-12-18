;;; -*- lexical-binding: t; -*-
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file)

;; 包源：early-init.el 中已设置；这里重复一份，兼容不加载 early-init 的
;; 场景（如 batch / daemon），保证任何启动方式下包源都正确。
(setq package-archives '(("gnu"   . "https://mirrors.tuna.tsinghua.edu.cn/elpa/gnu/")
                         ("melpa" . "https://mirrors.tuna.tsinghua.edu.cn/elpa/melpa/")))
;; 幂等调用：交互式启动时 Emacs 27+ 已自动初始化，这里重复调用无害。
(package-initialize)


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
(global-hl-line-mode t)          ; 高亮当前行
(setq recentf-max-saved-items 50)
(global-set-key (kbd "C-,") 'duplicate-dwim)

;; M-x grep: 
(setq grepprg "rg --vimgrep --color never")
(setq grep-args "")

;; ---- 跳转/打开缓冲区时的窗口策略 ----
;; 覆盖编译跳转、man 页面点击链接等所有 display-buffer 场景：
;; 优先复用已显示目标缓冲区的窗口（控制窗口数量，避免越开越多）；
;; 需要开新窗口时，在选中窗口下方上下分屏（配合下方阈值，永不左右分）。
(setq display-buffer-base-action
      '((display-buffer-reuse-window
         display-buffer-below-selected)))

;; ==========================================
;; Emacs 30 用这两个阈值控制 display-buffer 的分割方向：
;;   split-height-threshold = 0    → 高度允许就优先上下分
;;   split-width-threshold  = nil  → 永远不左右分
(setq split-height-threshold 0
      split-width-threshold nil)

;; 不使用emacs的输入法
(global-unset-key (kbd "C-\\"))
(setq default-input-method nil)



;; (use-package zenburn-theme
;;   :ensure t
;;   :config
;;   (load-theme 'zenburn t))

;; use fork rexim/gruber-darker-theme
(add-to-list 'custom-theme-load-path (expand-file-name "~/src/gruber-darker-theme"))
(load-theme 'gruber-darker t)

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
  (setq vertico-multiform-categories
        '((buffer  flat)
          (file    flat (vertico-cycle . t) (:keymap . vertico-directory-map))
          (command reverse)
          (default  vertico)))
  )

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

;; ==========================================
;; eglot：轻量 LSP 客户端，只做补全/跳转，不开诊断
;; ==========================================
(use-package eglot
  :config
  ;; 关闭诊断（flymake），错误靠 compile/grep
  (setq eglot-stay-out-of '(flymake))

  ;; ---- 让 basedpyright 自动跟随项目根目录的 .venv ----
  ;; eglot 的 contact（启动命令）可以是函数，动态返回命令列表。
  ;; 这里把 Python 的 contact 替换为自定义函数：启动 basedpyright-langserver 时，
  ;; 自动注入 --pythonpath，指向当前项目根目录下的 .venv/bin/python，
  ;; 这样补全/跳转就基于项目自己的虚拟环境，而非系统 Python。
  (defun my/eglot-find-venv-python ()
    "从当前缓冲区文件位置向上查找，返回项目 .venv/bin/python 的绝对路径。

找不到（或不在文件缓冲区中）时返回 nil。"
    (when buffer-file-name
      (let ((dir (file-name-directory (buffer-file-name)))
            (venv-bin ".venv/bin/python"))
        (while (and dir (not (file-executable-p (expand-file-name venv-bin dir))))
          (setq dir (file-name-as-directory (file-name-directory dir))))
        (when (and dir (file-executable-p (expand-file-name venv-bin dir)))
          (expand-file-name venv-bin dir)))))

  (defun my/eglot-python-contact (_interactive)
    "构建 basedpyright-langserver 启动命令，自动附带项目 .venv 的 --pythonpath。

项目下没有 .venv 时退回默认（不传 pythonpath，由 basedpyright 自行探测）。"
    (let ((venv-python (my/eglot-find-venv-python)))
      (if venv-python
          (list "basedpyright-langserver" "--stdio"
                "--pythonpath" venv-python)
        (list "basedpyright-langserver" "--stdio"))))

  ;; 替换 eglot-server-programs 中 Python 条目的 contact 为上面的动态函数
  (dolist (entry eglot-server-programs)
    (when (and (consp (car entry))
               (cl-some (lambda (m) (eq m 'python-mode)) (car entry)))
      (setcdr entry #'my/eglot-python-contact)))

  :hook
  (rust-ts-mode . eglot-ensure)
  (python-mode . eglot-ensure)
  (python-ts-mode . eglot-ensure)
  )

(use-package magit
  :ensure t
  :commands (magit-status magit-log magit-diff
                         magit-stage magit-commit
                         magit-pull magit-push))

(use-package move-text
  :ensure t
  :bind
  ("M-p" . move-text-up)
  ("M-n" . move-text-down))

;; ---- Rust 编译错误跳转 ----
;; 仅加载 rust-compile（错误正则），编辑用 rust-ts-mode，不加载 rust-mode
(use-package rust-mode
  :ensure t
  :init
  (require 'rust-compile))

(use-package cargo-mode
  :ensure t
  :hook
  (rust-ts-mode . cargo-minor-mode)
  :config
  (setq compilation-scroll-output t))



(use-package treesit-auto
  :ensure t
  :config
  (setq treesit-auto-install 'prompt)
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))

;; multiple-cursors
(use-package multiple-cursors
  :ensure t
  :config
  ;; 按行添加光标
  (global-set-key (kbd "C-S-c C-S-c") 'mc/edit-lines)

  (global-set-key (kbd "C->") 'mc/mark-next-like-this)
  (global-set-key (kbd "C-<") 'mc/mark-previous-like-this)
  (global-set-key (kbd "C-c C-<") 'mc/mark-all-like-this)

  (add-hook 'magit-status-mode-hook   #'multiple-cursors-mode)
  (add-hook 'compilation-mode-hook    #'multiple-cursors-mode)
  (add-hook 'dired-mode-hook          #'multiple-cursors-mode)
  )

