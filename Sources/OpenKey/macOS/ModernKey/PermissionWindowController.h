//
//  PermissionWindowController.h
//  OpenKey
//

#import <Cocoa/Cocoa.h>

/// Guides the user through granting Accessibility permission and reports back
/// as soon as it is granted, so the app does not have to be relaunched.
@interface PermissionWindowController : NSWindowController <NSWindowDelegate>

- (instancetype)initWithGrantedHandler:(void (^)(void))handler;
- (void)present;

@end
