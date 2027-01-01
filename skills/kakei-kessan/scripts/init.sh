#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

households="$(ls "$EXAMPLES" | tr '\n' ' ')"
[ $# -eq 2 ] || die "使い方: init.sh <作業フォルダ> <世帯型: ${households}>"
dest="$1"
household="$2"
[ -f "$EXAMPLES/$household/profile.yaml" ] || die "世帯型がありません: ${household}（${households}から選ぶ）"
[ ! -e "$dest/kakei.yaml" ] || die "$dest はすでに作業フォルダです"
for existing in lib periods/profile.yaml periods/records.yaml periods/plans.yaml; do
  [ ! -e "$dest/$existing" ] || die "$dest/$existing がすでにあります。別のフォルダを指定してください"
done

mkdir -p "$dest/periods" "$dest/disclosures"
cp -R "$ASSETS/lib" "$dest/lib"
cp "$EXAMPLES/$household/profile.yaml" "$dest/periods/profile.yaml"
printf 'months:\n' >"$dest/periods/records.yaml"
printf '{}\n' >"$dest/periods/plans.yaml"
printf 'household-type: "%s"\n' "$household" >"$dest/kakei.yaml"
[ -e "$dest/.gitignore" ] || printf '/disclosures/\nsources/\n/.backup/\n' >"$dest/.gitignore"

echo "作業フォルダを作りました: $(cd "$dest" && pwd)"
echo "次は periods/profile.yaml の科目を利用者に確認して直し、new.sh <期間ID> を実行する"
