# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

`presque-quelque-chose` est un site personnel **Hugo** (français) : un « cabinet de curiosités » dense et littéraire — textes longs, carnets, recherches académiques, objets audio/vidéo, rhizome de liens, forum maison, almanach pataphysique. **Ce n'est pas un blog linéaire.** Le contenu est l'œuvre ; l'UI est au service du texte.

## Commands

```sh
# Dév local (charge .env.local, Hugo épinglé du projet). JAMAIS `hugo` global.
make dev            # = pnpm dev = pnpm exec hugo server --disableFastRender

# Build de prod
make build          # = pnpm exec hugo --gc --minify
pnpm exec hugo --gc --minify --cleanDestinationDir --printPathWarnings   # build de vérif complet

make clean          # rm -rf public resources (caches Hugo)

# Veille radiophonique (projet Python séparé, hors site)
cd antenne_radio && make test      # tests pytest ; make run ; make export-public
```

- Toujours commencer par `git status --short` ; le worktree peut contenir un chantier en cours.
- Vérifier le build après toute modification de gabarit/CSS/build.
- Hugo Extended `0.160.1` est épinglé via `pnpm exec hugo`. Netlify l'utilise aussi (pas de `HUGO_VERSION` dans `netlify.toml`).
- Privilégie toujours si possible les solutions hugoesques (hugo native) pour assurer la robustesse et la performance speedy lightweight.

## Architecture (le non-évident)

- **Sorties JSON custom = API statique.** Deux `outputFormats` JSON dans `config/_default/hugo.yaml` produisent des endpoints consommés par du JS : `RANDOMIZER` → `/articles-aleatoires.json` (article au hasard), `ALMANACH` → `/almanach/index.json`. **`ALMANACH` est déclaré uniquement dans `content/almanach/_index.md`** ; ne jamais le remettre dans `outputs.section`. Après build : `public/almanach/index.json` doit exister, `public/almanach/index.html` ne doit PAS exister.
- **Données build-time.** `data/almanach.yaml` et `static/data/*.json` (dom-story, pataphysique) sont lus au build/runtime ; `static/antenne-radio/index.json` est rendu côté serveur (`readFile | transform.Unmarshal`) — c'est une **whitelist auditée**, n'ajouter aucun champ.
- **Moteurs JS vanilla, chargés par page** (via `layouts/partials/functions/js-loader.html`), pas globalement : `PataphysicalDate.js`, `almanach.js`, `dom.js`, `patafoin.js` (+ `assets/vendor/supabase.min.js`).
- **Scripts en ligne = une seule source** : `layouts/partials/functions/inline-js.html`, écrits par `functions/inline-script.html "nom"`. Hugo génère `public/_headers` (`layouts/index.headers`) avec la CSP et leurs empreintes sha256, sans `'unsafe-inline'`. Aucun autre `<script>` en ligne, aucun attribut `onclick` : des écouteurs.
- **Antenne radio** : page 1 = liste de section ; pages 2…N (`/antenne-radio/page/n/`) et filtres par source et par langue (`/antenne-radio/source/…`, `/antenne-radio/langue/…`) créés par le content adapter `content/antenne-radio/_content.gotmpl`, hors collections et sitemap ; flux RSS `/antenne-radio/index.xml`.
- **Sidenotes Tufte** via `layouts/shortcodes/sidenote.html` (variantes `note` / `comment`) — utilisées massivement dans le contenu. La syntaxe `{{< sidenote >}}` ne doit jamais casser.
- **Forum Patafoin** : Supabase, projet `patafoin` lié par la CLI (`supabase`, connectée). Variables `HUGO_SUPABASE_URL` / `_KEY` (`.env.local` en local, Netlify en prod, repli params). Tables `topics` / `posts`, structure dans `supabase/migrations/`. Lectures avec `supabase db query --remote --read-only`. Projet gratuit tenu éveillé par `.github/workflows/patafoin-reveil.yml` (secrets GitHub `SUPABASE_URL` / `SUPABASE_KEY`). Sauvegardes des messages dans `~/Documents/sauvegardes/patafoin/`, hors git.
- **Projet ancien publié après coup** : garder `date` (date de réalisation) et ajouter `publishDate` (jour de mise en ligne). L’accueil trie et date « Nouvelles entrées » sur `publishDate`.
- **`netlify.toml`** porte les headers de sécurité/perf et les redirects SEO ; la CSP est dans `layouts/index.headers`. Si un embed/API casse en prod, vérifier la CSP. Pagefind (épinglé en devDependency) est indexé après build (étape Netlify).
- **`antenne_radio/`** (Python) est un projet séparé qui moissonne et exporte le JSON whitelisté — **hors périmètre du site** ; seul son rendu Hugo nous concerne.
- Doc de reprise détaillée : `docs/AGENTS.md` (config à ne pas casser), `docs/HISTORIQUE.md` (archéologie), `docs/CHANTIERS.md` (tâches).

## Direction & principes UI (LOI DURABLE)

Le site est en **refonte vers un idéal ultra-typographique** — esprit (souple, pas dogmatique) de bestmotherfucking.website. Le plan et les prompts vivent dans **`docs/refonte-typeheavy/`**. Décisions verrouillées (2026-06) :

| | Cible |
|---|---|
| Palette | **Clair par défaut** (papier chaud `#fbfaf7`, texte quasi-noir), **bascule sombre** mémorisée (`data-theme="dark"`, `localStorage` `pqch.theme`), haut contraste dans les deux modes. Tout passe par les tokens `:root` de `site.css` : jamais de couleur en dur |
| Corps | **Serif système** (Charter/Georgia/Times…) |
| CSS/build | **Un seul CSS écrit à la main** (`assets/css/site.css`), **sans Tailwind ni Hugo Blox** |
| Accueil | **Planche imprimée** dense : cartes de section, nouvelles entrées, objets (hasard, almanach, DOM, thésaurus). Pas d'en-tête général sur l'accueil |
| DOM | **Sacré** : le bouton-récit (000→999, `dom-story.json`, pierre tombale) reconverti, jamais supprimé |
| Layout | **Limité et centré** (`max-width: ~40em-45em` pour la lecture, ~68rem pour l'accueil-index), respirant, responsive par défaut |

**L'économie de moyens est le cœur du projet (esthétique ET fonctionnelle).** Esprit motherfuckingwebsite.com : la page doit rester légère, rapide, sobre en énergie et en octets. Mais **sobriété technique ≠ minimalisme visuel** : la densité, l'abondance, le maximalisme de *contenu* et de *mise en page* sont bienvenus, à condition d'être obtenus avec presque rien (HTML sémantique, un CSS à la main, quelques variables). Quand un effet coûte, on cherche la technique plus fine qui le rend gratuit (ex. ombre pleine décalée en `box-shadow` sans flou plutôt qu'un pseudo-élément, nuancier en `linear-gradient` à arrêts francs, variante foncée d'un pastel par `oklch(from …)` plutôt qu'un jeu de couleurs en double). Bannir les tics « design d'IA » : dégradés noir→gris, glassmorphism, ombres floues, halos, cartes arrondies génériques, animations d'apparition. On imite des principes, jamais l'esthétique reconnaissable d'un autre site.

**Identité graphique actuelle : imprimerie en pastels profonds.**
- **Gamme** : huit pastels `--p-rose`, `--p-abricot`, `--p-miel`, `--p-sauge`, `--p-menthe`, `--p-ciel`, `--p-lavande`, `--p-mauve`, à même clarté et même saturation en OKLCH (seule la teinte tourne ; le miel un cran plus clair pour ne pas virer au kaki), un cran plus profonds en mode clair (le défaut), un cran plus clairs sur encre. Pas de couleurs criardes ni fluo.
- **Un pastel par section** (`--sec-ink`, classe `sec-*` sur `<body>` et sur les cartes d'accueil) : solutions imaginaires rose, recherches lavande, ondes & pixels ciel, antenne radio abricot, rhizome sauge, patafoin miel, pages hors section menthe. `--sec-deep` en donne la version foncée pour les rares glyphes colorés (grands numéros, lettrine).
- **Une seule couleur par mot ou par objet.** Pas de double fond, pas de seconde encre décalée, pas d'ombre colorée sous un titre. L'équilibre vient du contraste entre motifs (aplat, filets, cadre), jamais de la superposition de couleurs.
- Aplats DERRIÈRE un texte `--on-ink`, coins carrés, filets pleins (2 px, l'épaisseur des cadres, pour les séparations majeures ; 1 px entre entrées ; jamais de double filet), numéros d'inventaire. Jamais de texte courant en couleur d'encre.
- **Objets** (cartes, embeds, fiches, boutons) : cadre `2px solid var(--rule)` et **ombre pleine décalée d'un seul pastel** (`box-shadow: 5px 5px 0`, encre de l'objet ou de la section), sur le modèle du bouton « plan ». **Plus de trames de points** (ni ombres, ni soleils, ni écrans en trame). Au survol d'un objet cliquable, le titre se souligne : ni trame, ni nouvelle couleur.
- **Gras réservé aux vrais titres.** Navigation, libellés, méta, titres d'entrées de liste restent en graisse normale ; la hiérarchie passe par la taille, l'italique, les petites capitales et les filets.

**Principes web/UI à respecter pour toute intervention sur l'UI** (et à ne PAS contredire en réintroduisant l'ancien maximalisme *technique* : frameworks, widgets, images décoratives) :

1. **Contrastes francs, jamais de gris baveux.** Texte papier sur encre (sombre) ou quasi-noir sur papier (clair). Pour distinguer un texte secondaire : taille, graisse, italique, petites capitales, filets — **jamais** une couleur grise délavée.
2. **Aucune fonte distante.** Stacks système uniquement. Pas de `fonts.googleapis.com`, pas de `@import url(...)`.
3. **Léger et rapide, même rendu partout.** HTML sémantique, CSS minimal, JS quasi nul. Pas d'effets fragiles, de dépendances exotiques, de CDN si on peut auto-héberger.
4. **Rien ne doit gêner le texte.** Le texte est le héros ; tout le reste se tait.
5. **Sobriété d'animation.** Limiter aux `opacity`/`transform`/couleurs/bordures. Bannir animations infinies décoratives, `transition-all`, `will-change` permanent, gros `filter`/`backdrop-blur`/`drop-shadow`.
6. **Ne charger une image que si elle porte un contenu réel.** Préférer le CSS et la typographie.
7. **Confort de lecture strict.** Interlignage aéré (`line-height` ~1.5–1.6 pour le corps, ~1.2 pour les titres) et lignes courtes (max ~80 caractères) pour ne pas fatiguer l'œil.
8. **Cache et compression au cœur.** Configuration agressive des headers de cache et compression (Gzip/Brotli) via `netlify.toml` ; pas de gaspillage de bande passante.

Quand tu touches à l'UI : tends vers ces principes, n'en ré-éloigne pas le site. En cas de doute esthétique, choisis la version la plus simple, la plus lisible, la plus légère.

## Règles d'or quand tu édites

- **Le contenu est sacré.** Ne jamais modifier `content/**/*.md`, `data/`, `static/data/`, `static/antenne-radio/index.json` sauf demande explicite. On refond l'UI (layouts, CSS, JS, build), pas les textes. Préserver les URLs accentuées (`/blog_coree/`) et les front matters.
- **Préserver les endpoints & la discipline.** Sorties JSON (ALMANACH/RANDOMIZER), RSS, whitelist antenne radio, redirects SEO, CSP. Si on retire un domaine (fonte, CDN), **adapter** la CSP de `layouts/index.headers`, ne pas la casser.
- **Mesurer avant/après** dès qu'on touche `static/`, le CSS, les embeds ou le pipeline : `du -sh .git static public`, poids CSS/JS, présence des endpoints.
- **Hugo récent** : `build` (pas `_build`), `cascade.target`, `files`, `locale`, `hugo.Data`, parcours via `hugo.Sites` (pas `site.AllPages`). Détails dans `docs/AGENTS.md` › « Configuration A Ne Pas Casser ».
- **Liens internes** : toujours `[texte](/chemin/de/contenu/#ancre)` — le render hook (`layouts/_markup/render-link.html`) résout via `GetPage` → permalien canonique (dé-accentuation, validation). Un chemin relatif non résolu fait échouer le build. Ne jamais écrire `{{< relref … >}}` ni de chemins relatifs `../`.
- **Commits** petits, testés, réversibles ; un sujet par commit. Ne jamais masquer un build ou un test échoué.
- **Style** : non catégorique aux emojis et aux tirets cadratins. Attention à la casse, évite de mettre des majuscules partout comme en anglais. Les tags doivent systématiquement être écrits en minuscules.
- **Casse des titres (règle approximative)** : tout en minuscules pour les titres de section, les grands menus, le nom du site et l'interface (kickers, libellés, boutons) ; cas limites à trancher au cas par cas. Les titres de dossiers, d'articles et de pièces s'écrivent normalement : majuscule au premier mot seulement (et aux noms propres), jamais de majuscule à chaque mot à l'anglaise. Jamais de point final dans un titre (article, dossier, menu…), sauf jeu volontaire, rare. Un titre d'œuvre ou de revue en italique passe par le champ `titre` en markdown (`titre: "Articles *Strapontin*"`), `title` restant en texte brut.
- **Autant que possible** : fais des suggestions de modifications ou d'autres manières de faire qui te semblent meilleures par rapport à ma demande et suggère les en me posant des questions avant exécution si tu juges cela pertinent.
