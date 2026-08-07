APP_NAME = Breakout
BUILD_DIR = build
APP_DIR = $(BUILD_DIR)/$(APP_NAME).app
CONTENTS = $(APP_DIR)/Contents
MACOS = $(CONTENTS)/MacOS
RESOURCES = $(CONTENTS)/Resources
SOURCES = Sources/main.m Sources/AppController.m Sources/BreakoutView.m

.PHONY: all clean run

all: $(MACOS)/$(APP_NAME)

$(MACOS)/$(APP_NAME): $(SOURCES) Resources/Info.plist Resources/Breakout.icns Resources/PaddleHit.wav Resources/BrickHit.wav
	mkdir -p $(MACOS) $(RESOURCES)
	cp Resources/Info.plist $(CONTENTS)/Info.plist
	cp Resources/Breakout.icns $(RESOURCES)/Breakout.icns
	cp Resources/PaddleHit.wav $(RESOURCES)/PaddleHit.wav
	cp Resources/BrickHit.wav $(RESOURCES)/BrickHit.wav
	clang -fno-objc-arc -framework Cocoa -Wall -Wextra -Wno-unused-parameter -Wno-deprecated-declarations -o $@ $(SOURCES)

run: all
	open $(APP_DIR)

clean:
	rm -rf $(BUILD_DIR)
