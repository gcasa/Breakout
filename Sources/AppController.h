#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

@class BreakoutView;

@interface AppController : NSObject
{
    NSWindow *window;
    BreakoutView *breakoutView;
}
@end
