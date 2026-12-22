# Installs dependencies
install:
	poetry install

# Runs sample script
run:
	python run.py 10

# Runs tests
test:
	pytest

# Runs tests with coverage
test-cover:
	pytest --cov=konsensus tests/

precommit:
	pre-commit run --verbose --all-files --show-diff-on-failure

format:
	black konsensus

lint:
	pylint konsensus

build:
	poetry build

publish:
	poetry build
	twine upload --verbose -u '__token__' dist/*

LIKEC4 = npx -y likec4@1.62.0
DIAGRAM_SOURCES = docs/architecture
DIAGRAM_HASH = docs/diagrams/SOURCES.sha256

# Exports the LikeC4 views in docs/architecture to PNGs in docs/diagrams
diagrams:
	$(LIKEC4) validate $(DIAGRAM_SOURCES)
	$(LIKEC4) export png $(DIAGRAM_SOURCES) -o docs/diagrams --flat
	cat $(DIAGRAM_SOURCES)/*.c4 | sha256sum | cut -d' ' -f1 > $(DIAGRAM_HASH)

# Fails if the LikeC4 model is invalid or changed since the PNGs were last exported
diagrams-check:
	$(LIKEC4) validate $(DIAGRAM_SOURCES)
	@test "$$(cat $(DIAGRAM_SOURCES)/*.c4 | sha256sum | cut -d' ' -f1)" = "$$(cat $(DIAGRAM_HASH))" \
		|| (echo "docs/architecture changed since docs/diagrams was exported; run 'make diagrams' and commit the result" && exit 1)
