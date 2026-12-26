# Linux 7.3.11 trimmed for the ThinkPad L14 Gen 2a (Ryzen 5 PRO 5650U), built with Clang ThinLTO.
# Patches in ./patches (exported from the old topic/l14g2 branch); config in ./l14g2.config.
{ pkgs, lib }:

let
  llvm = pkgs.llvmPackages_21;
  # bintools from LLVM so LD_IS_LLD=y; with GNU ld, HAS_LTO_CLANG=n and oldconfig silently drops LTO.
  stdenvLLVM = pkgs.overrideCC pkgs.stdenv (llvm.clang.override { inherit (llvm) bintools; });
  configfile = ./l14g2.config;
in
(pkgs.linuxManualConfig {
  version = "7.3.11";
  modDirVersion = "7.3.11";
  src = pkgs.fetchurl {
    url = "https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.3.11.tar.xz";
    hash = "sha256-gROyLUDzuXEoPhNOXGZrOtfzh02cHpu8A1bKP/bPxl4=";
  };
  kernelPatches = map (p: {
    name = lib.removeSuffix ".patch" (baseNameOf p);
    patch = p;
  }) (lib.filesystem.listFilesRecursive ./patches);
  inherit configfile;
  stdenv = stdenvLLVM;
  # Host tools use the same clang wrapper: the default HOSTCC (gcc in depsBuildBuild) gets no rpath,
  # so certs/extract-cert fails to find libcrypto at build time.
  extraMakeFlags = [
    "LLVM=1"
    # Zen 3 only (Ryzen 5 PRO 5650U); default.nix already limits this kernel to the L14 Gen 2a.
    "KCFLAGS=-march=znver3"
    "HOSTCC=${stdenvLLVM.cc}/bin/cc"
    "HOSTCXX=${stdenvLLVM.cc}/bin/c++"
    "HOSTLD=${stdenvLLVM.cc.bintools}/bin/ld"
    "HOSTAR=${stdenvLLVM.cc.bintools}/bin/ar"
  ];
}).overrideAttrs
  (old: {
    nativeBuildInputs = old.nativeBuildInputs ++ [
      llvm.llvm
      llvm.lld
    ];
    # oldconfig may only change host-probe lines; anything else means the config no longer matches this toolchain.
    postConfigure = (old.postConfigure or "") + ''
      probes='^CONFIG_(CC_CAN_LINK|CC_CAN_LINK_STATIC|OPENSSL_SUPPORTS_[A-Z_]+|RUSTC_[A-Z0-9_]+)='
      if ! diff <(grep -Ev "$probes" ${configfile} | grep '^CONFIG_' | sort) \
                <(grep -Ev "$probes" "$buildRoot/.config" | grep '^CONFIG_' | sort); then
        echo "oldconfig changed l14g2.config: regenerate it with clang ${llvm.clang.version}"
        exit 1
      fi
      for o in LTO_CLANG_THIN LD_IS_LLD AS_IS_LLVM KERNEL_ZSTD MODULE_COMPRESS_ZSTD MODULE_DECOMPRESS; do
        grep -qx "CONFIG_$o=y" "$buildRoot/.config" || { echo "missing CONFIG_$o=y"; exit 1; }
      done
    '';
  })
