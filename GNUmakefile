ifndef GNUSTEP_MAKEFILES
$(error GNUSTEP_MAKEFILES is not set. Source GNUstep.sh before building, or use 'make -f Makefile' on macOS)
endif

include $(GNUSTEP_MAKEFILES)/common.make

APP_NAME = Breakout
Breakout_OBJC_FILES = Sources/main.m Sources/AppController.m Sources/BreakoutView.m
Breakout_RESOURCE_FILES = Resources/Info-gnustep.plist

include $(GNUSTEP_MAKEFILES)/application.make
