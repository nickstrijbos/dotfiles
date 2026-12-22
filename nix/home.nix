{ config, lib, pkgs, inputs, ... }:

{
  home.username = "nickstrijbos";
  home.homeDirectory = "/Users/nickstrijbos";
  home.stateVersion = "25.05";

  # Allow unfree packages (required for terraform's BSL license)
  nixpkgs.config.allowUnfree = true;

  # Packages for day-to-day work
  home.packages = with pkgs; [
    # Kubernetes
    kubectl
    k9s
    kubectx
    kubernetes-helm
    kind
    kubelogin-oidc # int128/kubelogin (`kubectl oidc-login`); nixpkgs' `kubelogin` is the Azure one

    # OpenShift / ROSA
    openshift
    rosa

    # GitOps
    argocd
    fluxcd

    # Monitoring mixins (jsonnet, Prometheus rules, Grafana dashboards)
    go-jsonnet # jsonnet, jsonnetfmt, jsonnet-lint
    jsonnet-bundler # jb
    prometheus.cli # promtool only
    # Upstream test 0255 relies on /dev/full, which fails in the macOS sandbox
    (pint.overrideAttrs { doCheck = false; })
    vale

    # Infrastructure as Code
    terraform

    # Cloud
    awscli2

    # Containers
    docker-client

    # Audio and video
    ffmpeg

    # Terminal productivity
    fzf
    jq
    yq-go
    ripgrep
    eza
    bat
    zoxide
    go-task
    go

    # JavaScript (includes npm and npx)
    nodejs

    # Python (python3 tracks latest stable in nixpkgs-unstable, currently 3.14)
    python3
  ];

  # Enable home-manager to manage itself
  programs.home-manager.enable = true;

  # Zoxide is a modern replacement for z
  programs.zoxide.enable = true;

  # FZF integration
  programs.fzf.enable = true;

  # Git
  programs.git = {
    enable = true;
    settings = {
      user.name = "Nick Strijbos";
      user.email = "nick.strijbos@edsn.nl";
    };
    ignores = [
      ".opencode/"
      ".scratch/"
    ];
  };

  # Zsh
  programs.zsh = {
    enable = true;

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [
        "git"
        "kubectl"
        "helm"
        "docker"
        "terraform"
        "azure"
        "aws"
        "sudo"
        "fzf"
      ];
    };

    shellAliases = {
      argo = "argocd";
      flux = "flux";
      ota = "oc login https://api.rhos-ota.ynna.p1.openshiftapps.com:6443 --web";
      prod = "oc login https://api.rhos-p.0wz5.p1.openshiftapps.com:6443 --web";
      zshconfig = "code ~/.zshrc";
      ohmyzsh = "code ~/.oh-my-zsh";
      hm = "nix run home-manager -- switch --flake ~/.config/nix#nickstrijbos";
      hmu = "nix flake update --flake ~/.config/nix && nix run home-manager -- switch --flake ~/.config/nix#nickstrijbos";
    };

    initContent = ''
      export PATH=/Users/nickstrijbos/.opencode/bin:$PATH
      export PATH=/opt/homebrew/bin:$PATH
    '';
  };

  # Add opencode and Homebrew to PATH for all shells and sessions
  home.sessionPath = [
    "/Users/nickstrijbos/.opencode/bin"
    "/opt/homebrew/bin"
  ];
}
