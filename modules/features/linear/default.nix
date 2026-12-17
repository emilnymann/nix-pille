{inputs, ...}: {
  flake-file.inputs.linear-cli = {
    url = "github:schpet/linear-cli/stable";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.darwinModules.linear = {pkgs, ...}: {
    system.defaults.CustomUserPreferences = {
      "com.linear" = {
        AutoUpdateDisabled = true;
      };
    };

    environment.systemPackages = [
      pkgs.linear
    ];
  };

  flake.homeModules.linear = {pkgs, ...}: {
    home.packages = [
      inputs.linear-cli.packages.${pkgs.stdenv.hostPlatform.system}.linear
    ];

    features.coding-agent.mcpServers.linear = {
      url = "https://mcp.linear.app/mcp";
    };
  };
}
