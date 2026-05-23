#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import "AppController.h"

int main(int argc, const char **argv)
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    AppController *delegate;
    NSApplication *application;

    application = [NSApplication sharedApplication];
    delegate = [[AppController alloc] init];
    [application setDelegate:(id)delegate];
    [application run];

    [delegate release];
    [pool release];
    return 0;
}
