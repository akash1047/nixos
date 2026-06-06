{ pkgs, gamingPkgs, ... }:

{
  home.packages = with pkgs; [
    neovim
    alacritty
    ghostty
    tmux
    lazygit

    fish
    eza
    direnv
    fastfetch

    nodejs
    pnpm
    go
    zig
    zls
    rustup
    python3
    uv
    git
    gh
    gcc
    gnumake
    pkg-config
    openssl
    libffi
    zlib
    ripgrep
    fd
    unzip
    tree-sitter

    lua-language-server
    stylua

    nerd-fonts.jetbrains-mono

    claude-code
    ollama

    lutris
    heroic
    mangohud
    mangojuice
    protonup-qt
    gamingPkgs.winetricks-git
    gamingPkgs.dxvk             # DirectX 9/10/11 → Vulkan (Wine/Lutris)
    gamingPkgs.vkd3d-proton     # DirectX 12 → Vulkan (Wine/Lutris)
    gamingPkgs.dxvk-nvapi       # NVIDIA DLSS/Reflex support in Wine games

    discord

    easyeffects
    pavucontrol

    libreoffice-fresh
    postman
    google-chrome

    docker-compose

    antigravity
    opencode-desktop
    opencode
    typst
    jq
  ];

  programs.fish.shellAliases = {
    oss = "sudo nixos-rebuild switch --flake ~/nixos#nixos";
  };

  home.stateVersion = "25.11";
}
