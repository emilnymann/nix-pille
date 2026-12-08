{
  lib,
  stdenv,
  cmake,
  ninja,
  python3,
  vulkan-headers,
  src,
  amdDll,
}:
stdenv.mkDerivation {
  pname = "fsr4up-vk";
  version = "4.1.2";

  inherit src;

  nativeBuildInputs = [
    cmake
    ninja
    python3
  ];

  buildInputs = [
    vulkan-headers
  ];

  cmakeFlags = [
    "-DFSR4UP_AMD_DLL=${amdDll}"
    "-DFSR4UP_BUILD_HARNESS=OFF"
    "-DFSR4UP_BUILD_HARNESS_EXE=OFF"
  ];

  # Longshot copies this .so into its own build folder; statically link
  # libstdc++/libgcc so copied builds stay independent of Nix GC.
  env.LDFLAGS = "-static-libstdc++ -static-libgcc";

  installPhase = ''
    runHook preInstall
    install -Dm755 amd_fidelityfx_upscaler_vk.so \
      "$out/lib/amd_fidelityfx_upscaler_vk.so"
    install -Dm644 "$src/THIRD_PARTY_NOTICES.md" \
      "$out/share/doc/fsr4up-vk/THIRD_PARTY_NOTICES.md"
    runHook postInstall
  '';

  postFixup = ''
    patchelf --remove-rpath "$out/lib/amd_fidelityfx_upscaler_vk.so"
  '';

  meta = {
    description = "Native Linux Vulkan implementation of AMD FSR 4.1.2 upscaling";
    homepage = "https://github.com/auz466/fsr4up-vk";
    license = lib.licenses.mit;
    platforms = ["x86_64-linux"];
  };
}
