#!/usr/bin/env bash
# vsnote nix 一键安装脚本（发布资产，命名: vsnote_<版本>_nix_amd64.sh）
#
# 发布资产只需两个文件，放同一目录（目录名任意）:
#   vsnote_<版本>_amd64.deb
#   vsnote_<版本>_nix_amd64.sh   <- 本文件
#
# 用法: ./vsnote_<版本>_nix_amd64.sh
# 说明: nix 表达式内嵌在本脚本中，deb 以绝对路径引入，求值不需要 --impure。
#       注意: 表达式与 flakes 仓库 pkgs/vsnote.nix 是同一份内容的两个副本，
#       改动构建逻辑时两处需同步。
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"
command -v nix-build >/dev/null 2>&1 || { echo "错误: 未找到 nix，请先安装 Nix"; exit 1; }

shopt -s nullglob
debs=(vsnote_*.deb)
shopt -u nullglob
if [ ${#debs[@]} -ne 1 ]; then
  echo "错误: 同目录应恰好有一个 vsnote_*.deb，实际 ${#debs[@]} 个"
  exit 1
fi
deb=$(readlink -f "${debs[0]}")
version=$(basename "$deb" | sed -n 's/^vsnote_\([0-9.]*\)_amd64\.deb$/\1/p')
[ -n "$version" ] || { echo "错误: 无法从 $(basename "$deb") 解析版本号"; exit 1; }

# 安装表达式：debPath / version 由脚本通过 --argstr 注入
expr=$(mktemp /tmp/vsnote-nix-XXXXXX.nix)
trap 'rm -f "$expr"' EXIT
cat > "$expr" <<'EOF'
{ pkgs ? import <nixpkgs> { config.allowUnfree = true; }
, debPath
, version
}:
let
  inherit (pkgs)
    lib
    stdenv
    makeWrapper
    glib
    gtk3
    cairo
    pango
    dbus
    openssl
    webkitgtk_4_1
    libsoup_3
    ;
  # 带连字符的属性名不能出现在 inherit 里
  gdkPixbuf = pkgs."gdk-pixbuf";
  debName = "vsnote_${version}_amd64.deb";
in
stdenv.mkDerivation {
  pname = "vsnote";
  inherit version;
  src = builtins.path {
    path = debPath;
    name = debName;
    recursive = false;
  };

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;
  dontStrip = true;
  # deb 的 data.tar.gz 由 tauri-bundler 生成；手动解包避免 dpkg-deb 的兼容性问题。
  unpackPhase = ''
    runHook preUnpack
    mkdir extracted
    (
      cd extracted
      ar x $src
      tar xzf data.tar.gz --no-same-permissions
    )
    sourceRoot=extracted
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    # 布局与 deb 保持一致：Tauri 资源按 ../lib/vsnote 相对路径查找。
    mkdir -p $out/bin $out/lib/vsnote
    cp usr/bin/vsnote $out/bin/
    cp -r usr/lib/vsnote/. $out/lib/vsnote/

    wrapProgram $out/bin/vsnote \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          openssl
          glib
          gtk3
          gdkPixbuf
          cairo
          pango
          dbus
          webkitgtk_4_1
          libsoup_3
        ]
      }"

    # 桌面入口与图标
    mkdir -p $out/share/applications $out/share/icons
    cp usr/share/applications/*.desktop $out/share/applications/
    cp -r usr/share/icons/hicolor $out/share/icons/

    runHook postInstall
  '';

  meta = {
    description = "A lightweight cross-platform Markdown editor";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "vsnote";
  };
}
EOF

echo "==> 构建 vsnote $version"
OUT=$(nix-build "$expr" --argstr debPath "$deb" --argstr version "$version")
echo "    $OUT"

echo "==> 安装到 nix profile"
nix profile remove vsnote 2>/dev/null || true
nix profile install "$OUT"

echo
echo "安装完成"
echo "  启动: 命令行 vsnote 或桌面应用菜单"
echo "  升级: 替换新 deb 和本脚本后重新运行"
echo "  卸载: nix profile remove vsnote"
