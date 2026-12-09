# File: Makefile
# Context: System Context Section 6 (Development Protocols)

# Raccourci de développement
# Charge les variables d'environnement depuis .env.local puis lance le Hugo épinglé du projet
dev: index
	@bash -c 'if [ -f .env.local ]; then set -a; source .env.local; set +a; fi; pnpm exec hugo server --disableFastRender'

# Build de Production (Conforme Section 6)
build:
	pnpm exec hugo --gc --minify

# Nettoyage profond des caches Hugo
clean:
	rm -rf public resources
	pnpm exec hugo mod clean

# Index de recherche pour le dev local : hugo server ne lance pas Pagefind,
# on indexe un build de public/ et on dépose l'index dans static/pagefind/
# (tous deux ignorés par git ; en prod, Netlify indexe public/ lui-même).
index:
	pnpm exec hugo --quiet --cleanDestinationDir
	pnpm exec pagefind --site public --output-path static/pagefind
