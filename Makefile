GO ?= go
VERSION ?= 1.1.0
LDFLAGS := -s -w

.PHONY: build test dist smoke clean
build:
	CGO_ENABLED=0 $(GO) build -trimpath -ldflags="$(LDFLAGS)" -o tailremote .

test:
	$(GO) test -count=1 ./...

dist:
	mkdir -p dist
	GOOS=windows GOARCH=amd64 $(GO) build -trimpath -ldflags="$(LDFLAGS)" -o dist/tailremote-windows-amd64.exe .
	GOOS=windows GOARCH=arm64 $(GO) build -trimpath -ldflags="$(LDFLAGS)" -o dist/tailremote-windows-arm64.exe .
	GOOS=linux   GOARCH=amd64 $(GO) build -trimpath -ldflags="$(LDFLAGS)" -o dist/tailremote-linux-amd64 .
	GOOS=linux   GOARCH=arm64 $(GO) build -trimpath -ldflags="$(LDFLAGS)" -o dist/tailremote-linux-arm64 .
	GOOS=darwin  GOARCH=amd64 $(GO) build -trimpath -ldflags="$(LDFLAGS)" -o dist/tailremote-darwin-amd64 .
	GOOS=darwin  GOARCH=arm64 $(GO) build -trimpath -ldflags="$(LDFLAGS)" -o dist/tailremote-darwin-arm64 .

smoke: build
	./scripts/smoke.sh

clean:
	rm -rf dist tailremote
