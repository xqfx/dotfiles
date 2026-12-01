;;; -*- lexical-binding: t; -*-
;; ==========================================
;; early-init.el —— 在包管理与界面初始化之前加载
;; ==========================================

;; 1. 包源（放在这里，确保 package-initialize 时已经生效）
;;    Emacs 27+ 会在加载 init.el 之前自动调用 package-initialize；
;;    init.el 里也保留了一次幂等调用，以兼容 batch / daemon 场景。
;;    使用清华 TUNA 镜像，国内访问远快于官方源。
(require 'package)
(setq package-archives '(("gnu"   . "https://mirrors.tuna.tsinghua.edu.cn/elpa/gnu/")
                         ("melpa" . "https://mirrors.tuna.tsinghua.edu.cn/elpa/melpa/")))

;; 2. 启动期间临时提高 GC 阈值以加快启动，启动完成后恢复为 16MB
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)
(add-hook 'after-init-hook
          (lambda ()
            (setq gc-cons-threshold 16777216
                  gc-cons-percentage 0.1)))

;; 3. 尽早隐藏工具栏/滚动条，避免启动时闪一下
(tool-bar-mode -1)
(scroll-bar-mode -1)
(menu-bar-mode -1)
