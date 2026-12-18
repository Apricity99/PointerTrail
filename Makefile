APP := build/PointerTrail.app
CONTENTS := $(APP)/Contents
BINARY := $(CONTENTS)/MacOS/PointerTrail
ARCH := $(shell uname -m)

.PHONY: build check run
build:
	plutil -lint Resources/Info.plist
	mkdir -p "$(CONTENTS)/MacOS"
	cp Resources/Info.plist "$(CONTENTS)/Info.plist"
	xcrun swiftc -O -target $(ARCH)-apple-macos14.0 -module-cache-path .build/modules Sources/*.swift -o "$(BINARY)"
	codesign --force --sign - "$(APP)"
	codesign --verify --strict "$(APP)"

check: build
	"$(BINARY)" --check

run: build
	open "$(APP)"
