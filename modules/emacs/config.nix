{
  config,
  pkgs,
  lib,
  inputs,
  ...
}: let
  machine = config.machine;
in
  lib.mkIf (lib.elem machine ["desktop" "framework" "wsl"]) {
    overlays = [inputs.emacs-overlay.overlay];
    hm = {
      systemd.user.services.emacs = {
        Unit = {
          Description = "Emacs text editor";
          After = ["graphical-session.target"];
        };
        Install = {
          WantedBy = ["default.target"];
        };
        Service = {
          Type = "forking";
          ExecStart = "${pkgs.bash}/bin/bash -c 'source ${config.system.build.setEnvironment}; exec emacs --daemon'";
          ExecStop = "${pkgs.emacs}/bin/emacsclient --eval \"(kill-emacs)\"";
          Restart = "always";
        };
      };

      programs.emacs = {
        enable = true;

        package = pkgs.emacs-pgtk;

        config = {
          config,
          epkgs,
          ...
        }: {
          package = {
            corfu = {
              enable = true;
              custom = {
                corfu-auto = true;
                corfu-quit-no-match = true;
                corfu-auto-delay = 0;
                corfu-auto-prefix = 3;
                corfu-preselect = "'directory";
                completion-styles = "'(basic)";
              };
              bind.corfu-map."RET" = "nil";
              init = ''
                (global-corfu-mode)
              '';
            };

            "c++-mode" = {
              enable = true;
              package = [];
              external-packages = [pkgs.clang-tools];
              hook = "(c++-mode . eglot-ensure)";
            };

            cape = {
              enable = true;
              init = ''
                (add-to-list 'completion-at-point-functions #'cape-file)
                (add-to-list 'completion-at-point-functions #'cape-keyword)
                (add-to-list 'completion-at-point-functions #'cape-dabbrev)
              '';
              custom.cape-dict-case-fold = false;
            };

            xah-fly-keys = {
              enable = true;
              config = ''
                (xah-fly-keys-set-layout "dvorak")
                (xah-fly-keys 1)
              '';
              bind = {
                "<end>" = "xah-fly-command-mode-activate";
                "<menu>" = "xah-fly-command-mode-activate";
                "<VoidSymbol>" = "xah-fly-command-mode-activate";
                "C-g" = "crux-keyboard-quit-dwim";
                "xah-fly-leader-key-map" = {
                  "u" = "consult-buffer";
                  "h" = "eglot-code-actions";
                  "." = "major-mode-bind";
                  "r" = "eglot-rename";
                  "g" = "magit-status-here";
                  "y" = "jinx-correct";
                  "w" = "delete-other-windows";
                  "s" = "save-buffer";
                  "i" = "eca";
                  "v" = "agent-shell-mistral-start-vibe";
                  "e" = "pp-eval-expression";
                };
                "xah-fly-command-map" = {
                  "#" = "xah-comment-dwim";
                  ";" = "self-insert-command";
                  "a" = "execute-extended-command";
                  "m" = "xref-find-definitions";
                  "v" = "xref-go-back";
                  "-" = "universal-argument";
                  "b" = "consult-line";
                  "'" = "eglot-format";
                  "l" = "major-mode-bind";
                  "y" = "set-mark-command";
                };
              };
              custom = {
                xah-fly-command-mode-cursor-color = null;
                xah-fly-insert-mode-cursor-color = null;
              };
            };

            ein.enable = true;

            envrc = {
              enable = true;
              hook = "(after-init . envrc-global-mode)";
            };

            doom-themes = {
              enable = true;
              config = "(load-theme 'doom-dracula t)";
            };

            doom-modeline = {
              enable = true;
              custom = {
                doom-modeline-icon = true;
                doom-themes-enable-bold = true;
              };
              config = ''
                (doom-modeline-mode 1)
              '';
            };

            nerd-icons = {
              enable = true;
              custom.nerd-icons-font-family = ''"SauceCodePro Nerd Font Mono"'';
            };

            nix-mode = {
              enable = true;
              external-packages = [pkgs.nil];
              hook = "(nix-mode . eglot-ensure)";
              custom.nix-indent-function = "'nix-indent-line";
            };

            python = {
              enable = true;
              external-packages = [pkgs.basedpyright];
              hook = "(python-mode . eglot-ensure)";
            };

            savehist = {
              enable = true;
              package = [];
              init = "(savehist-mode)";
            };

            rainbow-mode = {
              enable = true;
              hook = "prog-mode";
            };

            rainbow-delimiters = {
              enable = true;
              hook = "(prog-mode . rainbow-delimiters-mode)";
            };

            treesit-fold = {
              enable = true;
              hook = "(json-ts-mode . treesit-fold-mode)";
            };

            json-ts-mode = {
              enable = true;
              package = [];
              mode = ''"\\.json\\'"'';
              bind.json-ts-mode-map = {
                "<tab>" = "treesit-fold-toggle";
              };
            };

            vertico = {
              enable = true;
              demand = true;
              init = "(vertico-mode)";
              custom.vertico-cycle = true;
            };

            vertico-directory = {
              enable = config.package.vertico.enable;
              after = ["vertico"];
              demand = true;
              package = [];
              bind.vertico-map = {
                "RET" = "vertico-directory-enter";
                "DEL" = "vertico-directory-delete-char";
              };
            };

            vertico-multiform = {
              enable = config.package.vertico.enable;
              after = ["vertico"];
              demand = true;
              package = [];
              config = lib.mkIf config.package.jinx.enable ''
                (add-to-list 'vertico-multiform-categories
                             '(jinx grid (vertico-grid-annotate . 20)))
                (vertico-multiform-mode 1)
              '';
            };

            orderless = {
              enable = true;
              custom = {
                completion-styles = "'(orderless basic)";
                completion-category-overrides = "'((file (styles basic partial-completion)))";
              };
            };

            marginalia = {
              enable = true;
              init = "(marginalia-mode)";
            };

            consult.enable = true;

            embark.enable = true;

            embark-consult.enable = true;

            amx = {
              enable = true;
              init = "(amx-mode)";
            };

            magit = {
              enable = true;
              custom.magit-diff-visit-prefer-worktree = true;
            };

            agent-shell = lib.mkIf (lib.elem machine ["desktop" "framework"]) {
              enable = true;
              bind.agent-shell-mode-map."<tab>" = "agent-shell-cycle-session-mode";
              # Bound to "v" in the xah-fly-keys leader map below. That
              # declaration makes use-package autoload the bound commands from
              # *its* file, so the autoload must already exist here (this entry
              # sorts before xah-fly-keys) or pressing the key tries to load
              # xah-fly-keys for a function it does not define.
              commands = ["agent-shell-mistral-start-vibe"];
              custom = {
                agent-shell-mistral-acp-command = '''("vibe-acp-wrapper")'';
                # agent-shell requires a key of its own (it exports
                # MISTRAL_API_KEY to the agent process), so hand it a function
                # that reads the host key file when a session starts: nothing
                # secret reaches the store. Same value as
                # `agent-shell-mistral-make-authentication', which cannot be
                # called here because `:custom' runs before the package loads.
                agent-shell-mistral-authentication = ''
                  (list (cons :api-key
                              (lambda ()
                                (string-trim
                                 (with-temp-buffer
                                   (insert-file-contents (expand-file-name "~/.vibe-key"))
                                   (buffer-string))))))
                '';
                agent-shell-chat-mode-enabled = false;
                agent-shell-show-welcome-message = false;
                agent-shell-header-style = "'text";
              };
              external-packages = [
                (pkgs.writeShellScriptBin "vibe-acp-wrapper" (builtins.readFile ./bin/vibe-acp-wrapper))
              ];
            };

            eca = lib.mkIf (lib.elem machine ["desktop" "framework"]) {
              enable = true;
              custom = {
                eca-custom-command = '''("eca-server-wrapper")'';
                eca-send-process-id = false;
                eca-chat-window-side = false;
                eca-chat-auto-revert-changed-files = true;
                eca-chat-hide-markdown-markup = true;
              };
              external-packages = [
                (pkgs.writeShellScriptBin "eca-server-wrapper" (builtins.readFile ./bin/eca-server-wrapper))
              ];
            };

            crux.enable = true;

            auctex-latexmk = {
              enable = true;
              commands = ["auctex-latexmk-setup"];
              custom.auctex-latexmk-inherit-TeX-PDF-mode = true;
            };

            typst-ts-mode = {
              enable = true;
              mode = ''"\\.typ\\'"'';
              hook = "(typst-ts-mode . eglot-ensure)";
              custom = {
                typst-ts-mode-indent-offset = 2;
              };
            };

            eglot = {
              enable = true;
              package = [];
              config = ''
                (add-to-list 'eglot-server-programs
                '((LaTeX-mode tex-mode context-mode texinfo-mode bibtex-mode) . ("texlab" :initializationOptions (:texlab (:chktex (:onOpenAndSave nil :onEdit nil))))))
                (add-to-list 'eglot-server-programs
                  '(typst-ts-mode . ("tinymist")))
                (add-to-list 'eglot-server-programs
                  '(mlir-mode . ("${pkgs.llvmPackages_22.mlir}/bin/mlir-lsp-server")))
                (add-to-list 'eglot-server-programs
                  '(tablegen-mode . ("${pkgs.llvmPackages_22.mlir}/bin/tblgen-lsp-server")))
                (setq-default eglot-workspace-configuration
                  '(:exportPdf "onSave"))
              '';
            };

            smartparens = {
              enable = true;
              package = epkgs.smartparens;
              hook = "(prog-mode text-mode)";
              config = ''
                (require 'smartparens-config)
                (require 'smartparens-latex)
                (sp-local-pair '(tex-mode plain-tex-mode latex-mode LaTeX-mode) "`" "'" :actions :rem)
                ;; (sp-local-pair '(tex-mode plain-tex-mode latex-mode LaTeX-mode) "``" "'''" :actions :rem)
                (smartparens-global-mode 1)
              '';
            };

            tex = {
              enable = true;
              package = epkgs.elpaPackages.auctex;
              external-packages = [pkgs.texlab];
              init = ''
                (add-hook 'LaTeX-mode-hook 'LaTeX-math-mode)
                (add-hook 'LaTeX-mode-hook 'TeX-source-correlate-mode)
                (add-hook 'LaTeX-mode-hook 'TeX-PDF-mode)
                (add-hook 'LaTeX-mode-hook 'eglot-ensure)
                (add-hook 'LaTeX-mode-hook 'outline-minor-mode)
                (add-hook 'LaTeX-mode-hook 'reftex-mode)
                (add-hook 'LaTeX-mode-hook 'visual-line-mode)
                (add-hook 'TeX-after-compilation-finished-functions #'TeX-revert-document-buffer)
              '';
              config = ''
                (add-to-list 'TeX-view-program-selection
                  '(output-pdf "Evince"))
                (auctex-latexmk-setup)
              '';
              custom = {
                TeX-auto-save = true;
                TeX-parse-self = true;
              };
            };

            reftex = {
              enable = true;
              package = [];
              custom = {
                reftex-plug-into-AUCTeX = true;
                reftex-use-external-file-finders = true;
              };
            };

            git-gutter = {
              enable = true;
              hook = "(prog-mode . git-gutter-mode)";
              custom."git-gutter:update-interval" = 0.5;
            };

            git-gutter-fringe = {
              enable = true;
              config = ''
                (define-fringe-bitmap 'git-gutter-fr:added [224] nil nil '(center repeated))
                (define-fringe-bitmap 'git-gutter-fr:modified [224] nil nil '(center repeated))
                (define-fringe-bitmap 'git-gutter-fr:deleted [128 192 224 240] nil nil 'bottom)
              '';
            };

            rustic = {
              enable = true;
              external-packages = [pkgs.rust-analyzer];
              hook = "(rustic-mode . eglot-ensure)";
              custom.rustic-lsp-setup-p = false;
            };

            haskell-mode = {
              enable = true;
              external-packages = [pkgs.haskell-language-server];
              hook = "(haskell-mode . eglot-ensure)";
            };

            agda2-mode = {
              enable = true;
              package = pkgs.agdaPackages.agda-mode epkgs;
              mode = ''"\\.l?agda\\'"'';
            };

            nael = {
              enable = true;
              hook = "(nael-mode . eglot-ensure)";
            };

            tuareg = {
              enable = true;
              external-packages = [pkgs.ocamlPackages.ocaml-lsp];
              hook = "(tuareg-mode . eglot-ensure)";
            };

            jinx = {
              enable = true;
              hook = "(text-mode . jinx-mode)";
            };

            llvm-ts-mode.enable = true;

            mlir-mode = {
              enable = true;
              package = epkgs.callPackage ../../pkgs/mlir-mode {};
              hook = "(mlir-mode . eglot-ensure)";
            };

            tablegen-mode = {
              enable = true;
              package = epkgs.callPackage ../../pkgs/tablegen-mode {};
              hook = "(tablegen-mode . eglot-ensure)";
            };
          };

          tree-sitter.enable = true;

          hydra.hydra-agda = {
            hint = "nil";
            docText = ''

              _l_: Load         _f_: Next goal      _r_: Refine  _g_: Give       _s_: Solve         _u_: Arg
              _,_: Get context  _b_: Previous goal  _a_: Auto    _c_: Case split _e_: Eq. reasoning
            '';
            bindings = {
              "l" = "agda2-load";
              "f" = "agda2-next-goal";
              "b" = "agda2-previous-goal";
              "r" = "agda2-refine";
              "g" = "agda2-give";
              "c" = "agda2-make-case";
              "," = "agda2-goal-and-context";
              "a" = "agda2-auto-maybe-all";
              "s" = "agda2-solve-maybe-all";
              "e" = "reasoning-block";
              "u" = "universal-argument";
              "q" = {
                command = "nil";
                name = "cancel";
                colour = "blue";
              };
            };
          };

          keymap.my-latex-map = {
            "l" = "TeX-command-master";
          };

          keymap.my-rust-map = {
            "l" = "rustic-cargo-build";
          };

          global-variables = {
            delete-old-versions = -1;
            version-control = true;
            vc-make-backup-files = true;
            backup-directory-alist = "'((\".\" . \"~/.emacs.d/backups\"))";
            vc-follow-symlinks = true;
            auto-save-file-name-transforms = "'((\".*\" \"~/.emacs.d/auto-save-list/\" t))";
            inhibit-startup-screen = true;
            ring-bell-function = "'ignore";
            coding-system-for-read = "'utf-8";
            coding-system-for-write = "'utf-8";
            sentence-end-double-space = false;
            initial-scratch-message = "nil";
            gc-cons-threshold = 100000000;
            read-process-output-max = 1024 * 1024;
            enable-recursive-minibuffers = true;
            native-comp-async-report-warnings-errors = "nil";
            recentf-max-menu-items = 25;
            recentf-max-saved-items = 100;
            completion-cycle-threshold = 3;
            tab-always-indent = "'complete";
            read-extended-command-predicate = "#'command-completion-default-include-p";
            delete-trailing-lines = false;
            column-number-indicator-zero-based = false;
          };

          global-variable-defaults = {
            fill-column = 88;
          };

          global-modes = {
            tool-bar-mode = false;
            menu-bar-mode = false;
            scroll-bar-mode = false;
            global-hl-line-mode = true;
            global-display-line-numbers-mode = true;
            column-number-mode = true;
            recentf-mode = true;
          };

          preamble = ''
            (add-hook 'text-mode-hook #'delete-trailing-whitespace)
            (add-hook 'prog-mode-hook #'delete-trailing-whitespace)
            (setq-default pgtk-wait-for-event-timeout 0)
            (add-to-list 'default-frame-alist '(alpha-background . 80))

            (defun reasoning-block (n)
              (interactive "nLines: ")
              (let ((indent (current-indentation)))
                (cl-labels ((go (n)
                                (if (> n 0)
                                    (progn
                                      (insert (make-string (+ 2 indent) ?\s))
                                      (insert "?\n")
                                      (insert (make-string (+ 4 indent) ?\s))
                                      (insert "≈⟨ ? ⟩\n")
                                      (go (- n 1))))))
                  (insert "begin\n")
                  (go n)
                  (insert (make-string (+ 2 indent) ?\s))
                  (insert "? ∎"))))

            (defun major-mode-bind ()
              "bind key for major mode"
              (interactive)
              (pcase major-mode
                (`agda2-mode (hydra-agda/body))
                (`LaTeX-mode (set-transient-map my-latex-map))
                (`rustic-mode (set-transient-map my-rust-map))
                ))
          '';

          postSetup = ''
            (add-hook 'emacs-startup-hook
                      (lambda () (setq gc-cons-threshold 800000)))

            (defun stop-using-minibuffer ()
              "kill the minibuffer"
              (when (and (>= (recursion-depth) 1) (active-minibuffer-window))
              (abort-recursive-edit)))

            (add-hook 'mouse-leave-buffer-hook 'stop-using-minibuffer)

            (define-key key-translation-map (kbd "<escape>") (kbd "C-g"))

            ;; Mark eglot's flymake backend as safe - it doesn't execute code, just sends text to LSP
            (put 'eglot-flymake-backend 'flymake-always-safe t)
          '';
        };
      };
    };
  }
