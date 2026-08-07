#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

@interface BreakoutView : NSView
{
    NSTimer *timer;
    NSSound *paddleSound;
    NSSound *brickSound;
    NSMutableArray *bricks;
    NSRect paddle;
    NSPoint ball;
    NSSize ballVelocity;
    int score;
    int lives;
    BOOL playing;
    BOOL waitingToServe;
}

- (void)newGame:(id)sender;
- (void)serveBall;
- (void)pauseGame:(id)sender;

@end
