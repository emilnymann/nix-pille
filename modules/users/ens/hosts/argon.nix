{
  self,
  lib,
  ...
}: {
  flake.nixosModules.argon = {
    config,
    pkgs,
    ...
  }: let
    openrouterKeyPath = config.sops.secrets."openrouter/api-key".path;
  in {
    sops.secrets."openrouter/api-key" = {
      owner = "ens";
      mode = "0400";
    };

    home-manager.users.ens = {config, ...}: {
      imports = with self.homeModules; [
        bitwarden
        discord
      ];

      programs.pi-coding-agent = {
        models.providers.openrouter.apiKey = "!${pkgs.coreutils}/bin/cat ${openrouterKeyPath}";

        settings = {
          defaultProvider = lib.mkForce "openrouter";
          defaultModel = lib.mkForce "google/gemini-4-neon";
          modelThinkingLevels = lib.mkForce {
            "openrouter/google/gemini-4-neon" = "high";
          };
          enabledModels = lib.mkForce [
            "openrouter/google/gemini-4-neon"
            "openrouter/google/gemini-4-hydrogen"
          ];

          subagents = {
            defaultProvider = lib.mkForce "openrouter";
            defaultModel = lib.mkForce "google/gemini-4-hydrogen";
            agentOverrides.oracle.model = lib.mkForce "openrouter/google/gemini-4-neon";
          };
        };
      };

      programs.glide-browser.profiles.${config.home.username} = {
        isDefault = true;
        name = config.home.username;
      };
    };
  };
}
