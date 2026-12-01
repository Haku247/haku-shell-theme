;;; init.el --- 文件树 + 亮色配色 + 带标签页的命令行 -*- lexical-binding: t; -*-

;;; ---------- 包管理 ----------
(require 'package)
(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://melpa.org/packages/")))
(package-initialize)

;; 首次启动（还没有包索引）时自动拉取
(unless package-archive-contents
  (package-refresh-contents))
;; Emacs 29 起自带 use-package；更老的版本从 ELPA 装一份
(unless (package-installed-p 'use-package)
  (package-install 'use-package))
(require 'use-package)
(setq use-package-always-ensure t)

;; M-x customize 产生的内容单独存放，不污染本文件
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))

(setq native-comp-async-report-warnings-errors 'silent)

;;; ---------- 编码：一律 UTF-8（SSH 没带 LANG 过来时中文也能正常显示） ----------
(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)

;;; ---------- 基础界面 ----------
(setq inhibit-startup-screen t
      ring-bell-function 'ignore
      make-backup-files nil
      auto-save-default nil
      create-lockfiles nil)
(menu-bar-mode -1)
(column-number-mode 1)
(global-display-line-numbers-mode 1)
(xterm-mouse-mode 1)                 ; 终端里可以用鼠标点文件树、滚动
(global-auto-revert-mode 1)          ; 文件在外部被改动时自动刷新
(savehist-mode 1)
(save-place-mode 1)
(fset 'yes-or-no-p 'y-or-n-p)

;;; ---------- 代码高亮 ----------
(global-font-lock-mode 1)
(setq font-lock-maximum-decoration t)
(show-paren-mode 1)                  ; 高亮匹配的括号
(global-hl-line-mode 1)              ; 高亮当前行
;; 内置深色主题（Emacs 28 起自带）；浅色可换成 modus-operandi
(when (memq 'modus-vivendi (custom-available-themes))
  (load-theme 'modus-vivendi t))

;;; ---------- 配色：深色背景，亮色前景 ----------
;; 底色用上面的 modus-vivendi（深色）。这里把标签栏、状态栏、行号、括号、文件树
;; 和代码里的各类符号换成亮色。想调颜色，改下面这张表里的色值就行；
;; 256 色终端会自动取最接近的颜色。
(defconst my/colors
  '((yellow  . "#ffd700") (cyan   . "#00ffff") (green . "#87ff5f")
    (magenta . "#ff5fff") (orange . "#ffaf5f") (red   . "#ff5f5f")
    (blue    . "#5fafff") (aqua   . "#5fffd7") (white . "#ffffff")
    (silver  . "#d0d0d0") (gray   . "#8a8a8a") (dim   . "#303030")
    (dark    . "#1c1c1c") (black  . "#000000"))
  "界面和代码用到的颜色。")

(defun my/c (name)
  "按名字取 `my/colors' 里的色值。"
  (cdr (assq name my/colors)))

(custom-set-faces
 ;; 终端标签栏：当前标签亮黄底黑字，其余深底亮青字
 `(tab-line                 ((t (:background ,(my/c 'dark) :foreground ,(my/c 'gray)
                                 :box nil :underline nil :overline nil))))
 `(tab-line-tab             ((t (:inherit tab-line :box nil))))
 `(tab-line-tab-inactive    ((t (:background ,(my/c 'dim) :foreground ,(my/c 'cyan) :box nil))))
 `(tab-line-tab-current     ((t (:background ,(my/c 'yellow) :foreground ,(my/c 'black)
                                 :weight bold :box nil))))
 `(tab-line-highlight       ((t (:background ,(my/c 'blue) :foreground ,(my/c 'black)))))
 `(tab-line-close-highlight ((t (:background ,(my/c 'red) :foreground ,(my/c 'white) :weight bold))))
 ;; 状态栏：光标所在窗口是亮的，其余是暗的
 `(mode-line           ((t (:background "#005f87" :foreground ,(my/c 'white) :weight bold :box nil))))
 `(mode-line-inactive  ((t (:background ,(my/c 'dim) :foreground ,(my/c 'gray) :box nil))))
 `(mode-line-buffer-id ((t (:foreground ,(my/c 'yellow) :weight bold))))
 ;; 行号、当前行、括号、分隔线、底部提示
 `(line-number              ((t (:foreground "#6c6c6c"))))
 `(line-number-current-line ((t (:foreground ,(my/c 'yellow) :weight bold))))
 `(hl-line                  ((t (:background "#262626"))))
 `(show-paren-match         ((t (:background ,(my/c 'magenta) :foreground ,(my/c 'black) :weight bold))))
 `(show-paren-mismatch      ((t (:background ,(my/c 'red) :foreground ,(my/c 'white) :weight bold))))
 `(vertical-border          ((t (:foreground ,(my/c 'blue)))))
 `(minibuffer-prompt        ((t (:foreground ,(my/c 'cyan) :weight bold))))
 ;; 代码
 `(font-lock-keyword-face       ((t (:foreground ,(my/c 'magenta) :weight bold))))
 `(font-lock-function-name-face ((t (:foreground ,(my/c 'blue) :weight bold))))
 `(font-lock-variable-name-face ((t (:foreground ,(my/c 'orange)))))
 `(font-lock-type-face          ((t (:foreground ,(my/c 'aqua)))))
 `(font-lock-string-face        ((t (:foreground ,(my/c 'green)))))
 `(font-lock-constant-face      ((t (:foreground ,(my/c 'yellow)))))
 `(font-lock-builtin-face       ((t (:foreground ,(my/c 'cyan)))))
 `(font-lock-preprocessor-face  ((t (:foreground ,(my/c 'red)))))
 `(font-lock-comment-face       ((t (:foreground ,(my/c 'gray) :slant normal))))
 `(font-lock-doc-face           ((t (:foreground "#afaf87" :slant normal))))
 ;; Emacs 29 起有些语言自己给符号分了类，这几类也用同样的亮色
 `(font-lock-operator-face      ((t (:foreground ,(my/c 'orange) :weight bold))))
 `(font-lock-bracket-face       ((t (:foreground ,(my/c 'cyan)))))
 `(font-lock-delimiter-face     ((t (:foreground ,(my/c 'silver)))))
 `(font-lock-number-face        ((t (:foreground ,(my/c 'yellow)))))
 ;; 文件树
 `(treemacs-root-face          ((t (:foreground ,(my/c 'yellow) :weight bold :height 1.0 :underline nil))))
 `(treemacs-directory-face     ((t (:foreground ,(my/c 'blue) :weight bold))))
 `(treemacs-file-face          ((t (:foreground ,(my/c 'silver)))))
 `(treemacs-git-modified-face  ((t (:foreground ,(my/c 'orange)))))
 `(treemacs-git-untracked-face ((t (:foreground ,(my/c 'green)))))
 `(treemacs-git-added-face     ((t (:foreground ,(my/c 'green)))))
 `(treemacs-git-ignored-face   ((t (:foreground "#6c6c6c")))))

;; 代码里的符号：括号亮青，运算符亮橙，数字亮黄。字符串和注释里的不受影响。
(defface my/bracket-face `((t (:foreground ,(my/c 'cyan))))
  "代码里的括号。")
(defface my/operator-face `((t (:foreground ,(my/c 'orange) :weight bold)))
  "代码里的运算符。")
(defface my/number-face `((t (:foreground ,(my/c 'yellow))))
  "代码里的数字。")
(defun my/bright-symbols ()
  "给当前缓冲区的括号、运算符和数字上色。"
  (font-lock-add-keywords
   nil
   '(("[][(){}]" 0 'my/bracket-face)
     ("[-+*/%=<>!&|^~?:]+" 0 'my/operator-face)
     ("\\_<[0-9]+\\(?:\\.[0-9]+\\)?\\_>" 0 'my/number-face))
   t))
(add-hook 'prog-mode-hook #'my/bright-symbols)

;; C 代码用内核风格（tab 缩进、8 列）
(setq c-default-style '((java-mode . "java") (awk-mode . "awk") (other . "linux")))

;; Emacs 自带 C/C++/Python/Shell/LaTeX/Makefile/diff 等模式，下面补上常用的其它语言
(use-package markdown-mode)
(use-package yaml-mode)
(use-package json-mode)
(use-package dockerfile-mode)
(use-package rust-mode)
(use-package go-mode)

;;; ---------- 文件树 (treemacs) ----------
(use-package treemacs
  :bind (("<f8>"    . treemacs)                 ; 开/关文件树
         ("C-x t t" . treemacs)
         ("M-0"     . treemacs-select-window))  ; 光标跳到文件树
  :hook (treemacs-mode . (lambda () (display-line-numbers-mode -1)))
  :config
  (setq treemacs-width 32
        treemacs-is-never-other-window t)
  (treemacs-follow-mode 1)       ; 文件树跟随当前打开的文件
  (treemacs-filewatch-mode 1)    ; 磁盘上有变动时自动刷新
  (treemacs-git-mode 'simple))   ; 按 git 状态给文件名上色

;;; ---------- 下半屏命令行 (eat)，带标签页 ----------
;; 每个标签页是一个独立的终端，可以同时开多个 AI agent 和普通 shell。
;;   F9               开/关下半屏（标签页都保留，会话不断）
;;   F10 或 C-x t n   新建标签页：选一个 agent，或输入任意名字开一个普通 shell
;;   M-1 … M-9        跳到第 N 个标签页（光标在哪个窗口都行）
;;   鼠标             点标签切换，点标签上的 x 关闭，点 + 新建
;;   在标签页里退出 shell（exit 或 C-d），这个标签页就关闭

(defvar my/term-agents
  '(("shell"       . nil)
    ("claude"      . "claude")
    ("codex"       . "codex")
    ("antigravity" . "agy")
    ("gemini"      . "gemini"))
  "标签页名字 -> 打开后自动运行的命令；nil 表示只开 shell。
要加别的 AI，在这里加一行即可，例如 (\"aider\" . \"aider\")。")

(defvar my/term-buffers nil
  "命令行标签页（eat 缓冲区），按创建顺序排列。")

;; eat 要到第一次用时才加载；先声明它的变量和函数，下面才能临时改名字
(defvar eat-buffer-name)
(declare-function eat "eat" (&optional program arg))

(defun my/term-list ()
  "还开着的标签页，按创建顺序。"
  (setq my/term-buffers (seq-filter #'buffer-live-p my/term-buffers)))

(defun my/term-window ()
  "当前显示着命令行的窗口；下半屏收起时为 nil。"
  (seq-find (lambda (w) (memq (window-buffer w) (my/term-list)))
            (window-list)))

(defun my/term-panel ()
  "返回下半屏窗口并把光标移进去；没开就在代码区（文件树右边）下半部分打开。"
  (let ((win (or (my/term-window)
                 ;; window-main-window = 除文件树这类侧边栏之外的整块区域，把它上下一分为二
                 (split-window (window-main-window) nil 'below))))
    (select-window win)
    win))

(defun my/term-show (buf)
  "在下半屏显示标签页 BUF。"
  (set-window-buffer (my/term-panel) buf))

(defun my/term-new (name)
  "新建一个名为 NAME 的命令行标签页。
NAME 在 `my/term-agents' 里时，打开后自动运行对应的命令；
agent 退出后回到 shell，标签页还在。"
  (interactive
   (list (completing-read "新标签页（选 agent，或输入名字开普通 shell）: "
                          (mapcar #'car my/term-agents) nil nil nil nil "shell")))
  (let* ((cmd (cdr (assoc name my/term-agents)))
         (eat-buffer-name (generate-new-buffer-name (format "*%s*" name)))
         (fresh (null (my/term-window)))   ; 下半屏是这次才打开的
         (win (my/term-panel))
         (buf (condition-case err
                  (eat)                    ; 在下半屏窗口里新开一个终端
                (error
                 ;; 终端没起来就别留下一个空的下半屏
                 (when (and fresh (window-live-p win) (not (one-window-p)))
                   (delete-window win))
                 (signal (car err) (cdr err))))))
    (setq my/term-buffers (append (my/term-list) (list buf)))
    (when cmd
      (process-send-string (get-buffer-process buf) (concat cmd "\n")))
    (force-mode-line-update t)
    buf))

(defun my/term-select (n)
  "跳到第 N 个标签页。"
  (interactive "p")
  (let ((buf (nth (1- n) (my/term-list))))
    (if buf
        (my/term-show buf)
      (user-error "没有第 %d 个标签页（现在共 %d 个；F10 新建）"
                  n (length (my/term-list))))))

(defun my/toggle-terminal ()
  "F9：开/关下半屏命令行。
没显示 -> 显示最近用过的标签页（一个都没有就开一个 shell）；
显示着但光标不在里面 -> 跳进去；光标在里面 -> 收起（会话都保留）。
不管光标当时在文件树、代码还是别的窗口里，按下去效果都一样。"
  (interactive)
  (when (minibufferp)
    (user-error "底部正在等你输入：先回车确认或按 C-g 取消，再按 F9"))
  (let ((win (my/term-window)))
    (cond
     ((and win (eq win (selected-window))) (delete-window win))
     (win (select-window win))
     ((my/term-list)
      ;; buffer-list 按最近使用排序，取其中第一个标签页
      (my/term-show (seq-find (lambda (b) (memq b my/term-buffers)) (buffer-list))))
     (t (my/term-new "shell")))))

(defun my/term-tab-name (buf &optional _buffers)
  "标签上显示的文字：序号加名字，例如“2 claude”。"
  (format " %d %s "
          (1+ (or (seq-position (my/term-list) buf) 0))
          (replace-regexp-in-string "\\*" "" (buffer-name buf))))

(defun my/term-on-kill ()
  "标签页关闭时：下半屏换到左边相邻的标签页；这是最后一个就把下半屏收起。"
  (let* ((buf (current-buffer))
         (pos (or (seq-position (my/term-list) buf) 0))
         (others (remq buf my/term-buffers))
         (win (get-buffer-window buf)))
    (setq my/term-buffers others)
    (when win
      (if others
          (set-window-buffer win (nth (max 0 (1- pos)) others))
        (unless (one-window-p) (delete-window win))))))

(defun my/term-setup ()
  "每个终端缓冲区里：关行号，顶上显示标签栏。"
  (display-line-numbers-mode -1)
  (setq-local global-hl-line-mode nil)
  (setq-local tab-line-tabs-function #'my/term-list
              tab-line-tab-name-function #'my/term-tab-name
              tab-line-close-tab-function 'kill-buffer
              tab-line-new-tab-choice (lambda () (call-interactively #'my/term-new))
              tab-line-new-button-show t
              tab-line-close-button-show t)
  (add-hook 'kill-buffer-hook #'my/term-on-kill nil t)
  (tab-line-mode 1))

;; 开了鼠标支持后，点一下最底下那行会弹出 *Messages* 日志并占掉命令行的窗口，
;; 很容易被当成命令行。这里关掉这个点击行为（要看日志用 C-h e）。
(define-key minibuffer-inactive-mode-map [mouse-1] #'ignore)

(global-set-key (kbd "<f10>")   #'my/term-new)
(global-set-key (kbd "C-x t n") #'my/term-new)
(dotimes (i 9)
  (let ((n (1+ i)))
    (global-set-key (kbd (format "M-%d" n))
                    (lambda () (interactive) (my/term-select n)))))

(use-package eat
  :bind (("<f9>" . my/toggle-terminal))
  :hook (eat-mode . my/term-setup)
  :config
  ;; 终端里默认会把按键都发给 shell，这几个留给 Emacs
  (define-key eat-semi-char-mode-map (kbd "<f9>")  #'my/toggle-terminal)
  (define-key eat-semi-char-mode-map (kbd "<f10>") #'my/term-new)
  (define-key eat-semi-char-mode-map (kbd "<f8>")  #'treemacs)
  (define-key eat-semi-char-mode-map (kbd "M-0")   #'treemacs-select-window)
  (dotimes (i 9)
    (let ((n (1+ i)))
      (define-key eat-semi-char-mode-map (kbd (format "M-%d" n))
                  (lambda () (interactive) (my/term-select n)))))
  ;; 在 shell 里 exit 后关掉这个标签页（窗口怎么处理见 my/term-on-kill）
  (add-hook 'eat-exit-hook
            (lambda (&rest _)
              (when (derived-mode-p 'eat-mode)
                (kill-buffer (current-buffer))))))

;;; init.el ends here
