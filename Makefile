.PHONY: run build test app

run:
	swift run KeyVaultApp

build:
	swift build -c release

test:
	swift test

app:
	scripts/build-app.sh
