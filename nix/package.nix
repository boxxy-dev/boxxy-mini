{
  lib,
  stdenv,
  fetchgit,
  fetchurl,
  clang,
  runCommand,
  writeShellScript,
  curl,
  git,
  patchelf,
  unzip,
  dbus,
  fontconfig,
  freetype,
  harfbuzz,
  libGL,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,
  gitHash ? "unknown",
}:

let
  linesOf = file: lib.splitString "\n" (builtins.readFile file);
  valueIn =
    file: prefix:
    lib.removeSuffix "\"" (
      lib.removePrefix prefix (
        lib.findFirst (lib.hasPrefix prefix) (throw "no ${prefix} in ${toString file}") (linesOf file)
      )
    );
  # Versions and checksums are only in tools/setup.sh.
  pin = name: valueIn ../tools/setup.sh "${name}=";

  blood = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${pin "BLOOD"}/blood-${pin "BLOOD"}-linux-x86_64.tar.gz";
    sha256 = pin "BLOOD_SHA";
  };
  wgpu = fetchurl {
    url = "https://github.com/gfx-rs/wgpu-native/releases/download/v${pin "WGPU"}/wgpu-linux-x86_64-release.zip";
    sha256 = pin "WGPU_SHA";
  };
  wgpuLicense = fetchurl {
    url = "https://raw.githubusercontent.com/gfx-rs/wgpu-native/v${pin "WGPU"}/LICENSE.MIT";
    sha256 = pin "WGPU_LICENSE_SHA";
  };
  # Blood reads its packages from a git repository. A `.git` folder differs from one git version to the next, so this
  # keeps the files and the text of the commit, and the build makes the same commit from them again.
  # After a change of BLOOD_COMMIT, set the hash to lib.fakeHash and build once to see the new one.
  bloodSource = fetchgit {
    url = "https://github.com/anomalyco/blood.git";
    rev = pin "BLOOD_COMMIT";
    hash = "sha256-VvdtO8CrrwXLoZjddvg61b86Qk/buZxLQvnv0ESdIGM=";
    leaveDotGit = true;
    postFetch = ''
      git -C $out cat-file commit HEAD > $TMPDIR/commit
      rm -rf $out/.git
      mkdir $TMPDIR/files
      mv $out $TMPDIR/files/tree
      mkdir $out
      mv $TMPDIR/files/tree $TMPDIR/commit $out/
    '';
  };

  # Blood only takes headers from /usr, or from the folder of its compiler. So this one has copies of all that it needs.
  toolchain = runCommand "blood-toolchain" { } ''
    mkdir -p $out/bin $out/include $out/lib/clang
    cp -rL ${clang}/resource-root/include $out/lib/clang/include
    for headers in ${
      toString (map (p: "${lib.getDev p}/include") libs)
    } ${stdenv.cc.libc.dev}/include; do
      cp -rL --no-preserve=mode $headers/. $out/include/
    done
    # This one is next to the library.
    cp -L ${lib.getLib dbus}/lib/dbus-1.0/include/dbus/dbus-arch-deps.h $out/include/dbus-1.0/dbus/
    cp ${writeShellScript "cc" ''
      top=''${0%/*}/..
      exec ${clang}/bin/clang -Wno-unused-command-line-argument -nobuiltininc -isystem "$top/lib/clang/include" -isystem "$top/include" \
        -isystem "$top/include/freetype2" -isystem "$top/include/harfbuzz" \
        -isystem "$top/include/dbus-1.0" -L$NIX_BUILD_TOP/source/.deps/wgpu/static -Wl,--gc-sections "$@"
    ''} $out/bin/cc
  '';

  libs = [
    dbus
    fontconfig
    freetype
    harfbuzz
    libxcb
    libxkbcommon
    wayland
  ];

  # Opened while running, so the program doesn't link to them.
  runtimeLibs = [
    libGL
    vulkan-loader
  ];
in
stdenv.mkDerivation {
  pname = "boxxy-mini";
  version = valueIn ../apps/mini/build.blood "priv const VERSION: str = \"";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../LICENSE
      ../apps
      ../dev
      ../package.lock
      ../patches
      ../pkg
      ../tools
      ../workspace.blood
    ];
  };

  nativeBuildInputs = [
    clang
    curl
    git
    patchelf
    unzip
  ];

  buildInputs = libs;

  postPatch = ''
    patchShebangs dev tools
    substituteInPlace dev --replace-fail '$PWD/.deps/cc' '${toolchain}/bin/cc'
    substituteInPlace tools/setup.sh --replace-fail 'BLOOD_PKG_OFFICIAL_REPO=$PWD' 'BLOOD_CC=${toolchain}/bin/cc BLOOD_PKG_OFFICIAL_REPO=$PWD'
    substituteInPlace tools/setup.sh --replace-fail \
      'tar -xzf .deps/download/blood-$BLOOD.tar.gz -C .deps/blood' \
      'tar -xzf .deps/download/blood-$BLOOD.tar.gz -C .deps/blood; patchelf --set-interpreter ${stdenv.cc.bintools.dynamicLinker} .deps/blood/blood'
  '';

  # tools/setup.sh takes what is here already instead of downloading it.
  configurePhase = ''
    runHook preConfigure
    export HOME=$TMPDIR/home
    mkdir -p $HOME .deps/download
    cp ${blood} .deps/download/blood-${pin "BLOOD"}.tar.gz
    cp ${wgpu} .deps/download/wgpu-${pin "WGPU"}.zip
    cp ${wgpuLicense} .deps/download/wgpu-${pin "WGPU"}.license
    cp -r ${bloodSource}/tree .deps/blood-src
    chmod -R u+w .deps/blood-src
    git init -q .deps/blood-src
    git -C .deps/blood-src add -Af
    git -C .deps/blood-src write-tree
    git -C .deps/blood-src hash-object -t commit -w ${bloodSource}/commit | tee .deps/blood-src/.git/shallow
    ./dev setup
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    ./dev package $out ${gitHash}
    runHook postBuild
  '';

  dontInstall = true;

  # Later than the fixup that removes unused search paths.
  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath runtimeLibs} $out/bin/boxxy-mini
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/boxxy-mini +version --json | tee /dev/stderr | grep -q '"self_update_available": false'
    runHook postInstallCheck
  '';

  meta = {
    description = "Fast, GPU-drawn Linux terminal written in Blood";
    homepage = "https://github.com/boxxy-dev/boxxy-mini";
    license = lib.licenses.mit;
    mainProgram = "boxxy-mini";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      # The compiler and wgpu-native.
      binaryNativeCode
    ];
  };
}
