.PHONY: run build test app

run:
	swift run LokaliteApp

build:
	swift build -c release

test:
	swift test

app:
	scripts/build-app.sh
