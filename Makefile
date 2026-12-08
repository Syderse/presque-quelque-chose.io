# File: Makefile
# Context: System Context Section 6 (Development Protocols)

# Raccourci de développement
# Charge les variables d'environnement depuis .env.local puis lance le Hugo épinglé du projet
dev:
	@bash -c 'if [ -f .env.local ]; then set -a; source .env.local; set +a; fi; pnpm exec hugo server --disableFastRender'

# Build de Production (Conforme Section 6)
build:
	pnpm exec hugo --gc --minify

# Nettoyage profond des caches Hugo
clean:
	rm -rf public resources
	pnpm exec hugo mod clean
