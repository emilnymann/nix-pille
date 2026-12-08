{
  inputs,
  self,
  ...
}: {
  flake-file.inputs = {
    longshot-launcher = {
      url = "file+https://longshot.magicbean.dev/download/launcher/stable/linux";
      flake = false;
    };
    fsr4up-vk = {
      url = "github:auz466/fsr4up-vk";
      flake = false;
    };
    amd-fidelityfx-upscaler-vk-dll = {
      url = "file+https://raw.githubusercontent.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK/v2.4.0/Kits/FidelityFX/signedbin/amd_fidelityfx_upscaler_vk.dll";
      flake = false;
    };
  };

  perSystem = {pkgs, ...}: {
    packages = pkgs.lib.optionalAttrs (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
      fsr4up-vk = pkgs.callPackage ../../../pkgs/fsr4up-vk.nix {
        src = inputs.fsr4up-vk;
        amdDll = inputs.amd-fidelityfx-upscaler-vk-dll;
      };
      longshot-launcher = pkgs.callPackage ../../../pkgs/longshot-launcher.nix {
        src = inputs.longshot-launcher;
      };
    };
  };

  flake.nixosModules.longshot-launcher = {
    pkgs,
    lib,
    ...
  }: let
    isX86Linux = pkgs.stdenv.hostPlatform.system == "x86_64-linux";
    fsr4up-vk = self.packages.${pkgs.stdenv.hostPlatform.system}.fsr4up-vk;
  in {
    environment.systemPackages = lib.optionals isX86Linux [
      self.packages.${pkgs.stdenv.hostPlatform.system}.longshot-launcher
    ];

    environment.etc = lib.optionalAttrs isX86Linux {
      "longshot/amd_fidelityfx_upscaler_vk.so".source = "${fsr4up-vk}/lib/amd_fidelityfx_upscaler_vk.so";
    };

    # Grant desktop sessions access to /dev/udmabuf for faster GPU memory
    # imports in Longshot (especially impactful on AMD RADV).
    services.udev.extraRules = ''
      SUBSYSTEM=="misc", KERNEL=="udmabuf", TAG+="uaccess"
    '';
  };
}
