{
  flake.modules.homeManager.helix =
    {
      pkgs,
      lib,
      ...
    }:
    {
      xdg.mimeApps.defaultApplications = lib.genAttrs [
        "application/json"
        "application/xml"
        "text/xml"
      ] (_: [ "Helix.desktop" ]);

      programs.helix = {
        enable = true;
        # 25.07.1 doesn't mark where a redraw starts and ends, so zellij sometimes shows half of one and
        # the screen updates top first. Backport of the fix on helix master, drop it on the next release.
        package = pkgs.helix.override {
          helix-unwrapped = pkgs.helix-unwrapped.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ ../../packages/helix-synchronized-output.patch ];
          });
        };
        defaultEditor = true;
        extraPackages = with pkgs; [
          ty # Python static type checker
          ruff # Pyhton linter and formatter
          nixd # Nix language server
          nixfmt # Nix formatter
          rust-analyzer # Rust language server
          rustfmt # Rust formmater
          clippy # Rust linter
          lldb # Debugger for llvm languages
          marksman # Markdown language server
          rumdl # Markdown linter and formatter
          libclang # C language family frontend for LLVM
          typescript-language-server # Typescript language server
          vscode-langservers-extracted # HTML/CSS/JSON/ESLint language servers extracted from vscode
          emmet-language-server # Emmet support based on LSP
          prettier # Formatter for HTML/CSS/JSON/ESLint languages
          superhtml # HTML Language server and Templating Language Library
          ruby-lsp # Ruby language server
          solargraph # Alternative  ruby language server
          rubocop # Ruby linter and formatter
          jdt-language-server # Java language server
          yaml-language-server # Yaml language server
          yamlfmt # Yaml formatter
          tinymist # Typst language server
          typstyle # Typst formatter
          ada-language-server # Ada, SPARK and GPR language server
        ];
        settings = {
          editor = {
            line-number = "relative";
            cursorline = true;
            auto-format = true;
            completion-timeout = 5;
            completion-trigger-len = 1;
            bufferline = "always";
            color-modes = true;
            end-of-line-diagnostics = "hint";
            lsp = {
              display-inlay-hints = true;
            };
            cursor-shape = {
              insert = "bar";
              normal = "block";
              select = "underline";
            };
            indent-guides = {
              render = true;
              skip-levels = 1;
            };
            soft-wrap = {
              enable = true;
              max-indent-retain = 80;
            };
            inline-diagnostics = {
              cursor-line = "warning";
            };
          };
          keys =
            let
              ccase = lib.getExe pkgs.ccase;
              arrow_keys = {
                "up" = "jump_view_up";
                "down" = "jump_view_down";
                "left" = "jump_view_left";
                "right" = "jump_view_right";
              };
              ccase_mode = {
                "`" = {
                  "l" = "switch_to_lowercase";
                  "u" = "switch_to_uppercase";
                  "c" = ":pipe ${ccase} --to camel";
                  "p" = ":pipe ${ccase} --to pascal";
                  "k" = ":pipe ${ccase} --to kebab";
                  "K" = ":pipe ${ccase} --to cobol"; # UPPER-KEBAB-CASE
                  "s" = ":pipe ${ccase} --to snake";
                  "S" = ":pipe ${ccase} --to constant"; # UPPER_SNAKE_CASE
                };
              };
            in
            {
              normal = {
                "C-y" = [
                  ":sh rm -f /tmp/unique-ca1ea106"
                  ":insert-output yazi \"%{buffer_name}\" --chooser-file=/tmp/unique-ca1ea106"
                  ":sh printf \"\\x1b[?1049h\\x1b[?2004h\" > /dev/tty"
                  ":open %sh{cat /tmp/unique-ca1ea106}"
                  ":redraw"
                  ":set mouse false"
                  ":set mouse true"
                ];
              }
              // arrow_keys
              // ccase_mode;
              insert = {
                "C-k" = "move_visual_line_up";
                "C-j" = "move_visual_line_down";
                "C-h" = "move_char_left";
                "C-l" = "move_char_right";
              }
              // arrow_keys;
              select = { } // arrow_keys // ccase_mode;
            };
          theme = "catppuccin_mocha";
        };
        # Check https://github.com/helix-editor/helix/blob/master/languages.toml for default language configuration
        # Only explictly set options you want to override / make explicit
        languages = {
          language = [
            {
              name = "python";
              language-servers = [
                "ty"
                "ruff"
              ];
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.ruff;
                args = [
                  "format"
                  "-"
                ];
              };
            }
            {
              name = "nix";
              language-servers = [ "nixd" ];
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.nixfmt;
              };
            }
            {
              name = "rust";
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.rustfmt;
              };
            }
            {
              name = "markdown";
              language-servers = [
                "marksman"
                # rumdl also does links, completion and rename, but marksman owns navigation
                {
                  name = "rumdl";
                  only-features = [
                    "diagnostics"
                    "code-action"
                    "format"
                  ];
                }
              ];
              auto-format = true;
            }
            {
              name = "c";
              file-types = [
                "c"
                "h"
              ]; # "h" is currently missing from the default config
              auto-format = true;
              formatter = {
                command = lib.getExe' pkgs.libclang "clang-format";
                args = [
                  "--style=WebKit"
                ];
              };
            }
            {
              name = "typescript";
              language-servers = [
                "typescript-language-server"
                "vscode-eslint-language-server"
                "emmet-language-server"
              ];
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.prettier;
                args = [
                  "--parser"
                  "typescript"
                ];
              };
            }
            {
              name = "tsx";
              language-servers = [
                "typescript-language-server"
                "vscode-eslint-language-server"
                "emmet-language-server"
              ];
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.prettier;
                args = [
                  "--parser"
                  "typescript"
                ];
              };
            }
            {
              name = "javascript";
              language-servers = [
                "typescript-language-server"
                "vscode-eslint-language-server"
                "emmet-language-server"
              ];
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.prettier;
                args = [
                  "--parser"
                  "typescript"
                ];
              };
            }
            {
              name = "jsx";
              language-servers = [
                "typescript-language-server"
                "vscode-eslint-language-server"
                "emmet-language-server"
              ];
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.prettier;
                args = [
                  "--parser"
                  "typescript"
                ];
              };
            }
            {
              name = "json";
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.prettier;
                args = [
                  "--parser"
                  "json"
                ];
              };
            }
            {
              name = "jsonc";
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.prettier;
                args = [
                  "--parser"
                  "jsonc"
                ];
              };
            }
            {
              name = "html";
              language-servers = [
                "vscode-html-language-server"
                {
                  name = "superhtml";
                  except-features = [ "format" ];
                }
                "emmet-language-server"
              ];
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.prettier;
                args = [
                  "--parser"
                  "html"
                ];
              };
            }
            {
              name = "css";
              language-servers = [
                "vscode-css-language-server"
                "emmet-language-server"
              ];
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.prettier;
                args = [
                  "--parser"
                  "css"
                ];
              };
            }
            {
              name = "scss";
              language-servers = [
                "vscode-css-language-server"
                "emmet-language-server"
              ];
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.prettier;
                args = [
                  "--parser"
                  "scss"
                ];
              };
            }
            {
              name = "ruby";
              language-servers = [
                "ruby-lsp"
                "solargraph"
              ];
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.rubocop;
                args = [
                  "--stdin"
                  "placeholder.rb"
                  "-a"
                  "--stderr"
                  "--fail-level"
                  "fatal"
                ];
              };
            }
            {
              name = "yaml";
              file-types = [
                "yml"
                "yaml"
                "ksy" # Kaitai struct files
              ];
              auto-format = true;
            }
            {
              name = "typst";
              auto-format = true;
              formatter = {
                command = lib.getExe pkgs.typstyle;
              };
            }
            {
              name = "ada";
              auto-format = true; # Formats through the language server, which has gnatformat built in
            }
          ];
          language-server = {
            rust-analyzer.config = {
              # Give rust-analyzer its own target dir so it doesn't fight any terminal `cargo build`/`cargo run`
              # commands for the build lock or invalidate each other's caches
              cargo.targetDir = true;
              check.command = "check";
              check.workspace = false;
            };
            # LSP mode lints live and formats in memory; unlike `rumdl fmt -` it never writes a .rumdl_cache
            rumdl = {
              command = lib.getExe pkgs.rumdl;
              args = [ "server" ];
              config = {
                # Default is editorFirst, which overrides a project's own rumdl config; this
                # uses the settings below only when the project has none (undocumented as of 0.3.10)
                configurationPreference = "filesystemFirst";
                settings.MD013 = {
                  line-length = 80;
                  reflow = true; # Hard-wrap prose on format instead of just warning
                  reflow-mode = "normalize"; # Refill whole paragraphs, so edits don't leave ragged short lines
                  code-blocks = false; # Code can't be rewrapped, so don't warn about it
                };
              };
            };
            emmet-language-server = {
              command = lib.getExe pkgs.emmet-language-server;
              args = [ "--stdio" ];
            };
            vscode-eslint-language-server = {
              config = {
                # Automatically fix ESLint errors
                codeActionsOnSave = {
                  mode = "all";
                  "source.fixAll.eslint" = true;
                };
                quiet = false;
                experimental = {
                  # Support for the modern ESLint configuration format
                  useFlatConfig = true;
                };
              };
            };
            ruby-lsp = {
              command = lib.getExe pkgs.ruby-lsp;
              config = {
                diagnostics = true;
                formatting = true;
              };
            };
            solargraph = {
              command = lib.getExe pkgs.solargraph;
              config = {
                diagnostics = true;
                formatting = false;
              };
            };
          };
        };
      };
    };
}
