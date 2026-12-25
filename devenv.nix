{
  pkgs,
  lib,
  ...
}: {
  languages.shell.enable = true;

  languages.python = {
    enable = true;
    directory = ".";

    venv.enable = true;

    uv = {
      enable = true;
      sync.enable = true;
    };

    lsp.package = pkgs.ty;
  };

  packages = with pkgs;
    [
      nvchecker
      ruff
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      pacman
    ];

  enterShell = lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
    # nixpkgs pacman installs makepkg.conf into its own store path, not /etc
    export MAKEPKG_CONF="${pkgs.pacman}/etc/makepkg.conf"
  '';

  files = let
    mcpServers.devenv = {
      command = "devenv";
      args = ["mcp"];
    };
  in {
    ".mcp.json".json = {inherit mcpServers;};
    ".agents/plugins/devenv/plugin.json".json.name = "devenv";
    ".agents/plugins/devenv/mcp_config.json".json = {inherit mcpServers;};
  };

  enterTest = ''
    bash-language-server --version
    nvchecker --version
    ruff --version
    shellcheck --version
    shfmt --version
    python --version
    uv --version
    ty --version
    ${lib.optionalString pkgs.stdenv.hostPlatform.isLinux "makepkg --version"}
  '';
}
