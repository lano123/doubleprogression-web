#!/usr/bin/env bash
# Nasadenie webu doubleprogression.eu: zostaví stránku zo zdroja a skopíruje hotový výstup sem.
#   ./sync.sh            build + kopírovanie (potom skontroluj git diff, commit a push)
#   ./sync.sh -n         len ukáže, čo by sa tu zmenilo (dry-run, v tomto repe nič neprepíše)
#   ./sync.sh --privacy  navyše prevezme zásady ochrany súkromia zo zdroja (inak sa privacy/ nemení)
#
# Zdroj webu: ~/projects/double-progression-web/stranka-3d (src/ → public/ cez `npm run build`, EN aj SK).
# Starý dizajn z ../double-progression-web/stranka/ sa od 3. 12. 2026 nenasadzuje.
set -euo pipefail
cd "$(dirname "$0")"

SRC=../double-progression-web/stranka-3d
PRIVACY_SRC=../double-progression-web/privacy/index.html
DRY=0
PRIVACY=0
for a in "$@"; do
  case "$a" in
    -n|--dry-run) DRY=1 ;;
    --privacy) PRIVACY=1 ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    *) echo "Neznámy parameter: $a (pozri ./sync.sh --help)" >&2; exit 2 ;;
  esac
done

[ -f "$SRC/package.json" ] || { echo "Chýba zdroj $SRC" >&2; exit 1; }
echo "» build: $SRC"
(cd "$SRC" && npm run build --silent)

# poistka: bez týchto súborov by rsync --delete zmazal živý web
for f in index.html sk/index.html assets/app.js assets/app.css assets/scene.js img/qr-play.svg img/qr-play-sk.svg sitemap.xml robots.txt favicon.ico; do
  [ -s "$SRC/public/$f" ] || { echo "Chýba $SRC/public/$f – build zlyhal? Nič nekopírujem." >&2; exit 1; }
done

# privacy/ sa kopíruje len cez --privacy; CNAME, .nojekyll, README.md a sync.sh patria len tomuto repu
RSYNC=(rsync -a --delete --itemize-changes
  --exclude=/.git/ --exclude=/CNAME --exclude=/.nojekyll --exclude=/README.md --exclude=/sync.sh --exclude=/privacy/)
if [ "$DRY" = 1 ]; then RSYNC+=(--dry-run); fi
echo "» kopírujem $SRC/public/ → $(pwd)"
"${RSYNC[@]}" "$SRC/public/" ./

if [ "$PRIVACY" = 1 ]; then
  [ -s "$PRIVACY_SRC" ] || { echo "Chýba $PRIVACY_SRC" >&2; exit 1; }
  if cmp -s "$PRIVACY_SRC" privacy/index.html; then
    echo "» privacy: bez zmeny"
  elif [ "$DRY" = 1 ]; then
    echo "» privacy: zmenila by sa (zo $PRIVACY_SRC)"
  else
    cp "$PRIVACY_SRC" privacy/index.html
    cp "$PRIVACY_SRC" "$SRC/public/privacy/index.html"
    echo "» privacy: prevzatá zo $PRIVACY_SRC"
  fi
fi

if [ "$DRY" = 1 ]; then echo "(dry-run: v tomto repe sa nič neprepísalo)"; fi
git status --short
