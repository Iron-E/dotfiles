# This file defines overlays
{ nixpkgs-vimix, self, ... }:
let
  util = self.outputs.lib;
in
{
  # Bring custom packages rom the 'pkgs' directory
  additions =
    final: _prev:
    (import ../pkgs {
      inherit util;
      pkgs = final;
    });

  # This one contains whatever you want to overlay
  # You can change versions, add patches, set compilation flags, anything really.
  # https://nixos.wiki/wiki/Overlays
  modifications = final: prev: {
    neovim-unwrapped =
      let
        upstreamCurrent = prev.lib.versionAtLeast prev.zellij-unwrapped.version "0.46.1";
      in
      prev.lib.warnIf upstreamCurrent "neovim 0.13.0 is in nixpkgs, the version override can be removed" (
        if upstreamCurrent then
          prev.neovim-unwrapped
        else
          (prev.neovim-unwrapped.override {
            treesitter-parsers = {
              c.src = prev.fetchurl {
                url = "https://github.com/tree-sitter-grammars/tree-sitter-c/archive/v0.24.3.tar.gz";
                hash = "sha256:5dfc26299754bfec28fc91db880a16b32c67be28eef728222978b5ae923a00f7";
              };
              diff.src = prev.fetchurl {
                url = "https://github.com/tree-sitter-grammars/tree-sitter-diff/archive/v0.2.0.tar.gz";
                hash = "sha256:6092f7fd11e186d96d3c130fdbe8d03cfc426ee9cc62cf4a2112571b1b0372e6";
              };
              lua.src = prev.fetchurl {
                url = "https://github.com/tree-sitter-grammars/tree-sitter-lua/archive/v0.5.0.tar.gz";
                hash = "sha256:cf01b93f4b61b96a6d27942cf28eeda4cbce7d503c3bef773a8930b3d778a2d9";
              };
              vim.src = prev.fetchurl {
                url = "https://github.com/tree-sitter-grammars/tree-sitter-vim/archive/v0.8.1.tar.gz";
                hash = "sha256:93cafb9a0269420362454ace725a118ff1c3e08dcdfdc228aa86334b54d53c2a";
              };
              vimdoc.src = prev.fetchurl {
                url = "https://github.com/neovim/tree-sitter-vimdoc/archive/v4.3.0.tar.gz";
                hash = "sha256:4c46119abf86fcb29bc66878eb9a37666a936589769bea2b76308cd2119dfaf5";
              };
              query.src = prev.fetchurl {
                url = "https://github.com/tree-sitter-grammars/tree-sitter-query/archive/v0.8.0.tar.gz";
                hash = "sha256:c2b23b9a54cffcc999ded4a5d3949daf338bebb7945dece229f832332e6e6a7d";
              };
              markdown.src = prev.fetchurl {
                url = "https://github.com/tree-sitter-grammars/tree-sitter-markdown/archive/v0.5.4.tar.gz";
                hash = "sha256:481ce2c1cce7b1130bc8455c186052bd0fa461f1ff488666994c6a3da7fca2ac";
              };
            };
          }).overrideAttrs
            (
              _finalAttrs: prevAttrs: {
                version = "0.13.0";
                src = prevAttrs.src.override {
                  hash = "sha256-eV7Ur/mQdD7X5rk3MNDKn+If/b/e72tuX1P+AM25z6I=";
                };

                postInstall =
                  (prevAttrs.postInstall or "")
                  + (final.lib.optionalString final.stdenv.hostPlatform.isLinux ''
                    ln -s org.neovim.nvim.desktop $out/share/applications/nvim.desktop
                  '');
              }
            )
      );

    vimix-gtk-theme-beryl =
      let
        vimixPkgs = nixpkgs-vimix.legacyPackages.${prev.stdenv.targetPlatform.system};
        result = builtins.tryEval prev.vimix-gtk-themes;
      in
      prev.lib.warnIf result.success "vimix-gtk-themes is back in nixpkgs, nixpkgs-vimix can be removed"
        (if result.success then result.value else vimixPkgs.vimix-gtk-themes).override
        {
          colorVariants = [ "dark" ];
          themeVariants = [ "beryl" ];
        };

    vimix-icon-theme-beryl = prev.vimix-icon-theme.override {
      colorVariants = [ "Beryl" ];
    };

    zellij-unwrapped =
      let
        upstreamCurrent = prev.lib.versionAtLeast prev.zellij-unwrapped.version "0.46.1";
        warn = prev.lib.warnIf upstreamCurrent "zellij-unwrapped 0.46.1 is in nixpkgs, the version override can be removed";
        base = warn (
          if upstreamCurrent then
            prev.zellij-unwrapped
          else
            prev.zellij-unwrapped.overrideAttrs (
              finalAttrs: prevAttrs: {
                version = "0.46.1";
                src = prevAttrs.src.override {
                  hash = "sha256-sLH3ox4DY6JkrQAaI8IxnA7or1458gF4nEKBuPuQPI8=";
                };

                cargoDeps = prev.rustPlatform.fetchCargoVendor {
                  inherit (finalAttrs) pname version src;
                  hash = "sha256-qkXg4Vt+x3r1zka5htPtlO28B6bh+oiKGsinCdBASFA=";
                };

                buildInputs = (prevAttrs.buildInputs or [ ]) ++ [ prev.aws-lc ];
              }
            )
        );

        canRun = prev.stdenv.buildPlatform.canExecute prev.stdenv.hostPlatform;
      in
      prev.symlinkJoin {
        name = "zellij-unwrapped-${base.version}";
        paths = [ base ];

        passthru = (base.passthru or { }) // {
          inherit base;
        };

        inherit (base) pname version meta;
        nativeBuildInputs = prev.lib.optionals prev.stdenv.hostPlatform.isLinux [ prev.patchelf ];

        postBuild = # runs right after the lndir pass
          prev.lib.optionalString prev.stdenv.hostPlatform.isLinux # bash
            ''
              # Desktop integration, per upstream PACKAGING_DESKTOP.md.
              install -Dm644 ${base.src}/assets/dev.zellij.Zellij.desktop \
                $out/share/applications/dev.zellij.Zellij.desktop

              for size in 128 256 512; do
                install -Dm644 "${base.src}/zellij-utils/assets/icons/logo''${size}.png" \
                  "$out/share/icons/hicolor/''${size}x''${size}/apps/dev.zellij.Zellij.png"
              done

              install -Dm644 ${base.src}/assets/dev.zellij.Zellij.metainfo.xml \
                $out/share/metainfo/dev.zellij.Zellij.metainfo.xml
            ''
          +
            prev.lib.optionalString (prev.stdenv.hostPlatform.isDarwin && canRun) # bash
              ''
                scratch=$PWD/zellij-desktop-install
                ZELLIJ_DESKTOP_INTEGRATION=on HOME=$scratch \
                  $out/bin/zellij setup --install-desktop-entry

                mkdir -p $out/Applications
                mv $scratch/Applications/Zellij.app $out/Applications/Zellij.app
                rm -rf $scratch
              '';
      };

    # example = prev.example.overrideAttrs (oldAttrs: rec {
    # ...
    # });
  };
}
