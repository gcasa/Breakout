ifndef GNUSTEP_MAKEFILES
$(error GNUSTEP_MAKEFILES is not set. Source GNUstep.sh before building, or use 'make -f Makefile' on macOS)
endif

include $(GNUSTEP_MAKEFILES)/common.make

PACKAGE_NAME = Breakout
VERSION = 1.0

APP_NAME = Breakout

Breakout_OBJC_FILES = \
	Sources/main.m \
	Sources/AppController.m \
	Sources/BreakoutView.m

Breakout_OBJCFLAGS = \
	-Wall \
	-Wextra \
	-Wno-unused-parameter \
	-Wno-deprecated-declarations

Breakout_APPLICATION_ICON = icon_512x512.png
Breakout_RESOURCE_FILES = \
	Resources/Breakout.iconset/icon_512x512.png \
	Resources/PaddleHit.wav \
	Resources/BrickHit.wav

include $(GNUSTEP_MAKEFILES)/application.make
