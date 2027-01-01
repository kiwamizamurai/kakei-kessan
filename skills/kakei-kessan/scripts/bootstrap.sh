#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

[ "$(uname -s)" = Linux ] || die "bootstrap.sh は Linux の隔離環境用です。手元の PC では doctor.sh の Fix に従う"
command -v curl >/dev/null || die "curl がありません"

typst_version="0.15.1"
case "$(uname -m)" in
  x86_64) arch="x86_64" digest="a6d077d0a95eed5a2eba715b2dae06be954f624ccbf85758a03f389ded33118c" ;;
  aarch64 | arm64) arch="aarch64" digest="5aa8d74a3d906e60ea12a66ac2f37f8eef1b14cbad7182a745e393a10c23dcee" ;;
  *) die "対応していない CPU です: $(uname -m)" ;;
esac

mkdir -p "$TOOLS/bin" "$TOOLS/fonts"
work="$(mktemp -d)"
trap 'rm -r "$work"' EXIT

fetch() {
  curl -fsSL --retry 2 -o "$2" "$1" || die "取得できませんでした: $1（ネットワークの許可を確かめる）"
}

if ! command -v typst >/dev/null; then
  name="typst-${arch}-unknown-linux-musl"
  fetch "https://github.com/typst/typst/releases/download/v${typst_version}/${name}.tar.xz" "$work/typst.tar.xz"
  echo "${digest}  $work/typst.tar.xz" | sha256sum -c - >/dev/null || die "typst の照合に失敗しました"
  tar -xJf "$work/typst.tar.xz" -C "$work"
  mv "$work/$name/typst" "$TOOLS/bin/typst"
  export PATH="$TOOLS/bin:$PATH"
  echo "OK   typst ${typst_version}"
fi

base="https://raw.githubusercontent.com/notofonts/noto-cjk"
font_digest() {
  case "$1" in
    NotoSansCJKjp-Regular.otf) echo "68a3fc98800b2a27b371f2fb79991daf3633bd89309d4ffaa6946fd587f375b5" ;;
    NotoSansCJKjp-Bold.otf) echo "e53dcb0dcb2922e45d01aae1ebd2f382bb81d4229b18b6b883bd170678af1f76" ;;
    NotoSerifCJKjp-Regular.otf) echo "d9854c7a8ef170b5a7932558856fd64eb8de0b007cd823fed6f9f514ad2803d3" ;;
    NotoSerifCJKjp-Bold.otf) echo "861a2b2c0e24b23745c262be8c3fdef63f12628f0492fb120ee51aa55c503af8" ;;
  esac
}
export TYPST_FONT_PATHS="$TOOLS/fonts${TYPST_FONT_PATHS:+:$TYPST_FONT_PATHS}"
for family in Sans:Sans2.004 Serif:Serif2.003; do
  kind="${family%:*}"
  tag="${family#*:}"
  if grep -qx "Noto $kind CJK JP" <<<"$(typst fonts)"; then continue; fi
  for weight in Regular Bold; do
    file="Noto${kind}CJKjp-${weight}.otf"
    fetch "$base/$tag/$kind/OTF/Japanese/$file" "$work/$file"
    echo "$(font_digest "$file")  $work/$file" | sha256sum -c - >/dev/null || die "${file} の照合に失敗しました"
    mv "$work/$file" "$TOOLS/fonts/$file"
  done
  echo "OK   Noto $kind CJK JP"
done
echo "OK   準備できました（${TOOLS}）"
