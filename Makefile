.PHONY: run build test app dmg

run:
	swift run KeyVaultApp

build:
	swift build -c release

test:
	swift test

app:
	scripts/build-app.sh

dmg:
	scripts/build-dmg.sh
