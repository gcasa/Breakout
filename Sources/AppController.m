#import "AppController.h"
#import "BreakoutView.h"

@implementation AppController

- (void)installMenus
{
    NSMenu *mainMenu;
    NSMenu *gameMenu;
    NSMenuItem *gameItem;

    mainMenu = [[[NSMenu alloc] initWithTitle:@"MainMenu"] autorelease];
    gameMenu = [[[NSMenu alloc] initWithTitle:@"Game"] autorelease];

    [gameMenu addItemWithTitle:@"New Game"
                        action:@selector(newGame:)
                 keyEquivalent:@"n"];
    [gameMenu addItemWithTitle:@"Pause"
                        action:@selector(pauseGame:)
                 keyEquivalent:@"p"];
    [gameMenu addItem:[NSMenuItem separatorItem]];
    [gameMenu addItemWithTitle:@"Quit"
                        action:@selector(terminate:)
                 keyEquivalent:@"q"];

    gameItem = [[[NSMenuItem alloc] initWithTitle:@"Game" action:NULL keyEquivalent:@""] autorelease];
    [mainMenu addItem:gameItem];
    [mainMenu setSubmenu:gameMenu forItem:gameItem];
    [NSApp setMainMenu:mainMenu];
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification
{
    NSRect frame = NSMakeRect(160.0, 160.0, 560.0, 500.0);
    NSUInteger style = NSTitledWindowMask | NSClosableWindowMask |
                       NSMiniaturizableWindowMask | NSResizableWindowMask;

    [self installMenus];

    window = [[NSWindow alloc] initWithContentRect:frame
                                         styleMask:style
                                           backing:NSBackingStoreBuffered
                                             defer:NO];
    [window setTitle:@"Breakout"];
    [window setMinSize:NSMakeSize(420.0, 360.0)];
    [window setAcceptsMouseMovedEvents:YES];

    breakoutView = [[BreakoutView alloc] initWithFrame:[[window contentView] bounds]];
    [[window contentView] addSubview:breakoutView];
    [window makeFirstResponder:breakoutView];
    [window makeKeyAndOrderFront:nil];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender
{
    return YES;
}

- (void)dealloc
{
    [breakoutView release];
    [window release];
    [super dealloc];
}

@end
