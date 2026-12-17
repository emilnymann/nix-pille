# DO-NOT-EDIT. This file was auto-generated using github:denful/flake-file.
# Use `nix run .#write-flake` to regenerate it.
{
  description = "ENS NixOS flake";

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (
      inputs.import-tree.filterNot (
        file:
        inputs.nixpkgs.lib.hasInfix "hardware-configuration" file
        || inputs.nixpkgs.lib.hasPrefix "_" (baseNameOf file)
      ) ./modules
    );

  inputs = {
    amd-fidelityfx-upscaler-vk-dll = {
      url = "file+https://raw.githubusercontent.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK/v2.4.0/Kits/FidelityFX/signedbin/amd_fidelityfx_upscaler_vk.dll";
      flake = false;
    };
    bitwarden-firefox-addon = {
      url = "file+https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
      flake = false;
    };
    breezex-dark = {
      url = "https://github.com/ful1e5/BreezeX_Cursor/releases/download/v2.0.1/BreezeX-Dark.tar.xz";
      flake = false;
    };
    difftastic-nvim = {
      url = "github:clabby/difftastic.nvim";
      flake = false;
    };
    dlsslop-amd = {
      url = "github:imaami/dlsslop-amd/29ea4ace16985fdfb758b6c3cf9bad61f749d8cf";
      flake = false;
    };
    dooing = {
      url = "github:atiladefreitas/dooing";
      flake = false;
    };
    flake-file.url = "github:denful/flake-file";
    flake-parts.url = "github:hercules-ci/flake-parts";
    fsr4up-vk = {
      url = "github:auz466/fsr4up-vk";
      flake = false;
    };
    glide = {
      url = "github:glide-browser/glide.nix";
      inputs = {
        home-manager.follows = "home-manager";
        nixpkgs.follows = "nixpkgs";
      };
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprmac = {
      url = "github:zacharytgray/HyprMac";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    import-tree.url = "github:vic/import-tree";
    janestreet-agent-skills = {
      url = "github:janestreet/agent_skills";
      flake = false;
    };
    linear-cli = {
      url = "github:schpet/linear-cli/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    longshot-launcher = {
      url = "file+https://longshot.magicbean.dev/download/launcher/stable/linux";
      flake = false;
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    nixvim.url = "github:nix-community/nixvim";
    onepassword-firefox-addon = {
      url = "file+https://addons.mozilla.org/firefox/downloads/latest/1password-x-password-manager/latest.xpi";
      flake = false;
    };
    presenterm-nvim = {
      url = "github:Piotr1215/presenterm.nvim";
      flake = false;
    };
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex-app = {
      url = "file+https://blob.superlogical.com/download/rex-app/stable/latest.dmg";
      flake = false;
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tuicr = {
      url = "github:xendarboh/tuicr.nvim";
      flake = false;
    };
    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";
  };
}
