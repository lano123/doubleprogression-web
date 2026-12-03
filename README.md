# doubleprogression.eu

Web appky Double Progression (GitHub Pages, vlastná doména `doubleprogression.eu`).

- `/` – úvodná stránka po anglicky, `/sk/` – po slovensky. Zdroj oboch: `~/projects/double-progression-web/stranka-3d/` (od 3. 12. 2026 nový dizajn s 3D, Three.js).
- Návštevník zo Slovenska alebo Česka (jazyk prehliadača sk/cs alebo časové pásmo Bratislava/Praha) sa z `/` presmeruje na `/sk/`. Ručná voľba jazyka (EN/SK) sa pamätá; `/?lang=en` vždy otvorí anglickú verziu.
- `/privacy/` – zásady ochrany súkromia. Zdroj: `~/projects/double-progression-web/privacy/`, nasadzuje sa **len** cez `./sync.sh --privacy`.

Aktualizácia: `./sync.sh -n` (náhľad zmien) → `./sync.sh` (build zdroja a kopírovanie sem) → `git diff` → commit → push.
`CNAME`, `.nojekyll`, `README.md` a `sync.sh` patria len tomuto repu, sync ich nemení. Starý dizajn (`~/projects/double-progression-web/stranka/`) je v histórii gitu (posledný commit pred 3. 12. 2026).
