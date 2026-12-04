{
  description = "BeLeap personal nix-overlay";

  nixConfig = {
    extra-substituters = [
      "https://beleap-nix-overlay.cachix.org"
    ];
    extra-trusted-public-keys = [
      "beleap-nix-overlay.cachix.org-1:ohTqgCzvf6utSvpz73lPpOIPkRo9L5DZT3ON0F4f7Kc="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-26.05";
    flake-utils.url = "github:numtide/flake-utils";
    nix-github-actions = {
      url = "github:nix-community/nix-github-actions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    boda-flake = {
      url = "github:BeLeap/boda?ref=0.2643.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
    kubectl-check-flake = {
      url = "github:BeLeap/kubectl-check?ref=v0.2615.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
    wezterm-flake = {
      url = "github:wezterm/wezterm?dir=nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };
    socratic-tutor = {
      url = "github:janestreet/agent_skills";
      flake = false;
    };
  };

  outputs = {
    nixpkgs,
    flake-utils,
    nix-github-actions,
    boda-flake,
    kubectl-check-flake,
    wezterm-flake,
    socratic-tutor,
    self,
    ...
  }: let
    overlay = import ./overlay.nix {
      inherit nixpkgs wezterm-flake boda-flake kubectl-check-flake socratic-tutor;
    };
  in
    {
      overlays = {
        default = overlay;
      };

      githubActions = nix-github-actions.lib.mkGithubMatrix {
        checks = nixpkgs.lib.getAttrs [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
        ] self.packages;
        platforms = {
          "x86_64-linux" = "ubuntu-latest";
          "aarch64-linux" = "ubuntu-24.04-arm";
          "aarch64-darwin" = "macos-latest";
        };
      };
    }
    // flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [overlay];
        };
      in {
        packages =
          {
            inherit
              (pkgs)
              kubectl-check
              boda
              nanum-myeongjo
              monoplex-kr-nerd
              dnsi
              empiriqa
              kotlin-lsp
              kubectl-sniff
              kubectl-rexec
              pchar
              joplin-terminal
              kmp-lsp
              saml-tracer
              ste
              slk
              wezterm-upstream
              socratic-tutor-skill
              ;
          }
          // pkgs.lib.optionalAttrs (system == "aarch64-darwin") {
            inherit
              (pkgs)
              envoy-tahoe
              kdeconnect-mac
              keeping-you-awake
              ax-cli
              poke-token-bar
              minute
              ;
          };
        checks = pkgs.lib.optionalAttrs (system == "aarch64-darwin") {
          kdeconnect-mac = pkgs.kdeconnect-mac;
          keeping-you-awake = pkgs.keeping-you-awake;
          ax-cli = pkgs.ax-cli;
          poke-token-bar = pkgs.poke-token-bar;
          minute = pkgs.minute;
        };
      }
    );
}
