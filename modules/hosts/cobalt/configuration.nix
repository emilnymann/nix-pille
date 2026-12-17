{
  self,
  inputs,
  ...
}: {
  flake = {
    darwinConfigurations.cobalt = inputs.nix-darwin.lib.darwinSystem {
      modules = [
        self.darwinModules.cobalt
        self.darwinModules.gpg-ssh
        self.darwinModules.myHomeManager
        self.darwinModules.theming
      ];
    };

    darwinModules.cobalt = {pkgs, ...}: {
      imports = [
        self.darwinModules."macos-base"
        self.darwinModules."work-apps"
        self.darwinModules.desktop
        self.darwinModules.linear
      ];

      networking.hostName = "cobalt";

      system.primaryUser = "ens";
      users.users.ens = {
        home = "/Users/ens";
        shell = pkgs.fish;
      };

      home-manager.users.ens = {
        imports = [
          self.homeModules.ens
        ];

        home.username = "ens";
        home.homeDirectory = "/Users/ens";
      };

      system.configurationRevision = self.rev or self.dirtyRev or null;
      system.stateVersion = 6;
    };
  };
}
