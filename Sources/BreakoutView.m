#import "BreakoutView.h"

static const CGFloat BoardWidth = 512.0;
static const CGFloat BoardHeight = 420.0;
static const CGFloat PaddleWidth = 72.0;
static const CGFloat PaddleHeight = 10.0;
static const CGFloat BallSize = 9.0;
static const CGFloat BrickWidth = 42.0;
static const CGFloat BrickHeight = 14.0;
static const CGFloat BrickSpacing = 5.0;
static const int BrickRows = 6;
static const int BrickColumns = 10;

@implementation BreakoutView

- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self != nil)
    {
        NSString *paddleSoundPath = [[NSBundle mainBundle] pathForResource:@"PaddleHit" ofType:@"wav"];
        NSString *brickSoundPath = [[NSBundle mainBundle] pathForResource:@"BrickHit" ofType:@"wav"];
        bricks = [[NSMutableArray alloc] init];
        if (paddleSoundPath != nil)
        {
            paddleSound = [[NSSound alloc] initWithContentsOfFile:paddleSoundPath byReference:NO];
        }
        if (brickSoundPath != nil)
        {
            brickSound = [[NSSound alloc] initWithContentsOfFile:brickSoundPath byReference:NO];
        }
        [self setAutoresizingMask:(NSViewWidthSizable | NSViewHeightSizable)];
        [self newGame:nil];
        timer = [[NSTimer scheduledTimerWithTimeInterval:0.016
                                                  target:self
                                                selector:@selector(tick:)
                                                userInfo:nil
                                                 repeats:YES] retain];
    }
    return self;
}

- (void)dealloc
{
    [timer invalidate];
    [timer release];
    [paddleSound release];
    [brickSound release];
    [bricks release];
    [super dealloc];
}

- (BOOL)acceptsFirstResponder
{
    return YES;
}

- (BOOL)isFlipped
{
    return NO;
}

- (void)newGame:(id)sender
{
    CGFloat left;
    CGFloat top;
    int row;
    int column;

    [bricks removeAllObjects];
    left = (BoardWidth - (BrickColumns * BrickWidth) - ((BrickColumns - 1) * BrickSpacing)) / 2.0;
    top = BoardHeight - 88.0;

    for (row = 0; row < BrickRows; row++)
    {
        for (column = 0; column < BrickColumns; column++)
        {
            NSRect brick = NSMakeRect(left + column * (BrickWidth + BrickSpacing),
                                      top - row * (BrickHeight + BrickSpacing),
                                      BrickWidth,
                                      BrickHeight);
            [bricks addObject:[NSValue valueWithRect:brick]];
        }
    }

    score = 0;
    lives = 3;
    playing = YES;
    waitingToServe = YES;
    paddle = NSMakeRect((BoardWidth - PaddleWidth) / 2.0, 32.0, PaddleWidth, PaddleHeight);
    ball = NSMakePoint(NSMidX(paddle) - BallSize / 2.0, NSMaxY(paddle) + 6.0);
    ballVelocity = NSMakeSize(3.0, 4.2);
    [self setNeedsDisplay:YES];
}

- (void)serveBall
{
    if (playing == NO)
    {
        [self newGame:nil];
        return;
    }
    waitingToServe = NO;
}

- (void)pauseGame:(id)sender
{
    playing = !playing;
    [self setNeedsDisplay:YES];
}

- (void)playSound:(NSSound *)sound
{
    if (sound != nil)
    {
        [sound stop];
        [sound play];
    }
}

- (void)resetBallAfterMiss
{
    lives--;
    if (lives <= 0)
    {
        playing = NO;
        waitingToServe = YES;
        [self setNeedsDisplay:YES];
        return;
    }

    waitingToServe = YES;
    paddle.origin.x = (BoardWidth - PaddleWidth) / 2.0;
    ball = NSMakePoint(NSMidX(paddle) - BallSize / 2.0, NSMaxY(paddle) + 6.0);
    ballVelocity = NSMakeSize(3.0, 4.2);
}

- (NSRect)boardRect
{
    NSRect bounds = [self bounds];
    CGFloat scale = MIN(bounds.size.width / BoardWidth, bounds.size.height / BoardHeight);
    CGFloat width = BoardWidth * scale;
    CGFloat height = BoardHeight * scale;
    return NSMakeRect(NSMidX(bounds) - width / 2.0, NSMidY(bounds) - height / 2.0, width, height);
}

- (NSPoint)boardPointForEvent:(NSEvent *)event
{
    NSPoint point = [self convertPoint:[event locationInWindow] fromView:nil];
    NSRect board = [self boardRect];
    CGFloat scale = board.size.width / BoardWidth;
    return NSMakePoint((point.x - board.origin.x) / scale, (point.y - board.origin.y) / scale);
}

- (void)setPaddleCenterX:(CGFloat)x
{
    paddle.origin.x = x - paddle.size.width / 2.0;
    if (paddle.origin.x < 12.0)
    {
        paddle.origin.x = 12.0;
    }
    if (NSMaxX(paddle) > BoardWidth - 12.0)
    {
        paddle.origin.x = BoardWidth - 12.0 - paddle.size.width;
    }
    if (waitingToServe)
    {
        ball.x = NSMidX(paddle) - BallSize / 2.0;
    }
}

- (void)mouseDown:(NSEvent *)event
{
    [self setPaddleCenterX:[self boardPointForEvent:event].x];
    [self serveBall];
}

- (void)mouseDragged:(NSEvent *)event
{
    [self setPaddleCenterX:[self boardPointForEvent:event].x];
    [self setNeedsDisplay:YES];
}

- (void)mouseMoved:(NSEvent *)event
{
    [self setPaddleCenterX:[self boardPointForEvent:event].x];
    [self setNeedsDisplay:YES];
}

- (void)keyDown:(NSEvent *)event
{
    NSString *chars = [event charactersIgnoringModifiers];
    unichar key = ([chars length] > 0) ? [chars characterAtIndex:0] : 0;

    if (key == ' ' || key == NSCarriageReturnCharacter || key == NSEnterCharacter)
    {
        [self serveBall];
    }
    else if (key == 'n' || key == 'N')
    {
        [self newGame:nil];
    }
    else if (key == 'p' || key == 'P')
    {
        [self pauseGame:nil];
    }
    else if (key == NSLeftArrowFunctionKey)
    {
        [self setPaddleCenterX:NSMidX(paddle) - 24.0];
    }
    else if (key == NSRightArrowFunctionKey)
    {
        [self setPaddleCenterX:NSMidX(paddle) + 24.0];
    }
    else
    {
        [super keyDown:event];
        return;
    }

    [self setNeedsDisplay:YES];
}

- (void)tick:(NSTimer *)aTimer
{
    NSRect ballRect;
    NSUInteger i;

    if (playing == NO || waitingToServe)
    {
        [self setNeedsDisplay:YES];
        return;
    }

    ball.x += ballVelocity.width;
    ball.y += ballVelocity.height;
    ballRect = NSMakeRect(ball.x, ball.y, BallSize, BallSize);

    if (NSMinX(ballRect) <= 12.0 || NSMaxX(ballRect) >= BoardWidth - 12.0)
    {
        ballVelocity.width = -ballVelocity.width;
        ball.x += ballVelocity.width;
    }
    if (NSMaxY(ballRect) >= BoardHeight - 12.0)
    {
        if (ballVelocity.height > 0.0)
        {
            ballVelocity.height = -ballVelocity.height;
        }
        ball.y += ballVelocity.height;
    }
    if (NSMinY(ballRect) <= 0.0)
    {
        [self resetBallAfterMiss];
        [self setNeedsDisplay:YES];
        return;
    }

    ballRect = NSMakeRect(ball.x, ball.y, BallSize, BallSize);
    if (NSIntersectsRect(ballRect, paddle) && ballVelocity.height < 0.0)
    {
        CGFloat offset = (NSMidX(ballRect) - NSMidX(paddle)) / (paddle.size.width / 2.0);
        ballVelocity.width = 4.2 * offset;
        if (ballVelocity.height < 0.0)
        {
            ballVelocity.height = -ballVelocity.height;
        }
        ball.y = NSMaxY(paddle) + 1.0;
        [self playSound:paddleSound];
    }

    ballRect = NSMakeRect(ball.x, ball.y, BallSize, BallSize);
    for (i = 0; i < [bricks count]; i++)
    {
        NSRect brick = [[bricks objectAtIndex:i] rectValue];
        if (NSIntersectsRect(ballRect, brick))
        {
            [bricks removeObjectAtIndex:i];
            score += 10;
            ballVelocity.height = -ballVelocity.height;
            [self playSound:brickSound];
            if ([bricks count] == 0)
            {
                playing = NO;
                waitingToServe = YES;
            }
            break;
        }
    }

    [self setNeedsDisplay:YES];
}

- (void)drawBezelInRect:(NSRect)rect raised:(BOOL)raised
{
    [[NSColor colorWithCalibratedRed:(raised ? 0.96 : 0.05)
                                green:(raised ? 0.98 : 0.10)
                                 blue:(raised ? 1.00 : 0.18)
                                alpha:1.0] set];
    NSFrameRect(rect);
    [[NSColor colorWithCalibratedRed:(raised ? 0.38 : 0.42)
                                green:(raised ? 0.45 : 0.55)
                                 blue:(raised ? 0.52 : 0.70)
                                alpha:1.0] set];
    NSFrameRect(NSInsetRect(rect, 1.0, 1.0));
}

- (NSColor *)brickColorForRect:(NSRect)brick
{
    int row = (int)((BoardHeight - 88.0 - brick.origin.y + (BrickHeight / 2.0)) / (BrickHeight + BrickSpacing));

    if (row < 0)
    {
        row = 0;
    }
    if (row >= BrickRows)
    {
        row = BrickRows - 1;
    }

    switch (row)
    {
        case 0:
            return [NSColor colorWithCalibratedRed:0.92 green:0.20 blue:0.20 alpha:1.0];
        case 1:
            return [NSColor colorWithCalibratedRed:0.96 green:0.47 blue:0.16 alpha:1.0];
        case 2:
            return [NSColor colorWithCalibratedRed:0.96 green:0.78 blue:0.20 alpha:1.0];
        case 3:
            return [NSColor colorWithCalibratedRed:0.20 green:0.72 blue:0.32 alpha:1.0];
        case 4:
            return [NSColor colorWithCalibratedRed:0.16 green:0.56 blue:0.88 alpha:1.0];
        default:
            return [NSColor colorWithCalibratedRed:0.58 green:0.32 blue:0.82 alpha:1.0];
    }
}

- (void)drawRect:(NSRect)dirtyRect
{
    NSRect board = [self boardRect];
    CGFloat scale = board.size.width / BoardWidth;
    NSDictionary *hudAttributes;
    NSString *hud;
    NSUInteger i;

    [[NSColor colorWithCalibratedRed:0.15 green:0.30 blue:0.40 alpha:1.0] set];
    NSRectFill([self bounds]);

    [NSGraphicsContext saveGraphicsState];
    NSAffineTransform *transform = [NSAffineTransform transform];
    [transform translateXBy:board.origin.x yBy:board.origin.y];
    [transform scaleBy:scale];
    [transform concat];

    [[NSColor colorWithCalibratedRed:0.03 green:0.07 blue:0.12 alpha:1.0] set];
    NSRectFill(NSMakeRect(0.0, 0.0, BoardWidth, BoardHeight));
    [self drawBezelInRect:NSMakeRect(4.0, 4.0, BoardWidth - 8.0, BoardHeight - 8.0) raised:NO];

    for (i = 0; i < [bricks count]; i++)
    {
        NSRect brick = [[bricks objectAtIndex:i] rectValue];
        [[self brickColorForRect:brick] set];
        NSRectFill(brick);
        [self drawBezelInRect:brick raised:YES];
    }

    [[NSColor colorWithCalibratedRed:0.20 green:0.82 blue:0.92 alpha:1.0] set];
    NSRectFill(paddle);
    [self drawBezelInRect:paddle raised:YES];

    [[NSColor colorWithCalibratedRed:1.00 green:0.95 blue:0.35 alpha:1.0] set];
    NSRectFill(NSMakeRect(ball.x, ball.y, BallSize, BallSize));

    hudAttributes = [NSDictionary dictionaryWithObjectsAndKeys:
                     [NSFont userFixedPitchFontOfSize:12.0], NSFontAttributeName,
                     [NSColor colorWithCalibratedRed:0.86 green:0.94 blue:1.00 alpha:1.0], NSForegroundColorAttributeName,
                     nil];
    hud = [NSString stringWithFormat:@"Score: %04d    Balls: %d", score, lives];
    [hud drawAtPoint:NSMakePoint(18.0, BoardHeight - 28.0) withAttributes:hudAttributes];

    if (waitingToServe)
    {
        NSString *message;
        NSSize size;
        NSDictionary *attributes = [NSDictionary dictionaryWithObjectsAndKeys:
                                    [NSFont boldSystemFontOfSize:18.0], NSFontAttributeName,
                                    [NSColor colorWithCalibratedRed:1.00 green:0.95 blue:0.35 alpha:1.0], NSForegroundColorAttributeName,
                                    nil];
        if (playing)
        {
            message = @"Click or press Space";
        }
        else if ([bricks count] == 0)
        {
            message = @"You Win - Press N";
        }
        else
        {
            message = @"Game Over - Press N";
        }
        size = [message sizeWithAttributes:attributes];
        [message drawAtPoint:NSMakePoint((BoardWidth - size.width) / 2.0, 176.0)
              withAttributes:attributes];
    }

    [NSGraphicsContext restoreGraphicsState];
}

@end
