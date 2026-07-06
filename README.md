# Breakout

An OPENSTEP-style Breakout game written in Objective-C with AppKit/Cocoa.
This is a clone of an old NeXTSTEP demo known as "Boink.app".

<img width="519" height="509" alt="breakout" src="https://github.com/user-attachments/assets/670041ed-01f9-456a-be1c-2593beeef216" />

The app keeps the presentation deliberately simple: a grayscale beveled playfield,
rows of bricks, a paddle, a ball, score tracking, and a small lives counter. It
can be built as a native macOS `.app` bundle or with GNUstep.

## Controls

- Move the mouse to position the paddle.
- Click, press `Space`, or press `Return` to serve the ball.
- Press `P` to pause or resume.
- Press `N` to start a new game.
- Use the left and right arrow keys for keyboard paddle movement.

## Build On macOS

Use the included macOS makefile:

```sh
make -f Makefile
```

Run the app:

```sh
make -f Makefile run
```

The built app bundle is created at:

```text
build/Breakout.app
```

## Build With GNUstep

Source your GNUstep environment first so `GNUSTEP_MAKEFILES` is available, then
run `make` with the GNUstep makefile:

```sh
. /path/to/GNUstep.sh
make
```

Install into the selected GNUstep domain:

```sh
make install
```

For package builds, pass the destination expected by your packaging system, for
example:

```sh
make install GNUSTEP_INSTALLATION_DOMAIN=SYSTEM DESTDIR=/tmp/pkgroot
```

The GNUstep target uses the same Objective-C sources and installs the app through
GNUstep-make's standard application target.

## Project Layout

```text
Sources/
  AppController.*   Application setup and window management
  BreakoutView.*    Game state, input handling, collision logic, and drawing
  main.m            App entry point

Resources/
  Info.plist        macOS bundle metadata
  Breakout.icns     App icon
  BreakoutIcon.svg  Editable icon source

BreakoutInfo.plist  GNUstep bundle metadata template
```

## Clean

```sh
make -f Makefile clean
make clean
```

## Generative AI disclosure

I did this application EXPLICITLY to demonstrate AI and how it can be used to create a game fairly easily.

GC
