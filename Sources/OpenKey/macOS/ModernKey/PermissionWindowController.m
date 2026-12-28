//
//  PermissionWindowController.m
//  OpenKey
//

#import "PermissionWindowController.h"
#import "MJAccessibilityUtils.h"

static NSString* const kAccessibilityPaneURL = @"x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility";

@implementation PermissionWindowController {
    void (^_grantedHandler)(void);
    NSTimer* _timer;
}

- (instancetype)initWithGrantedHandler:(void (^)(void))handler {
    NSWindow* window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 480, 260)
                                                   styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
                                                     backing:NSBackingStoreBuffered
                                                       defer:NO];
    window.title = @"OpenKey - Cấp quyền";
    window.releasedWhenClosed = NO;

    self = [super initWithWindow:window];
    if (self) {
        _grantedHandler = [handler copy];
        window.delegate = self;
        [self buildContent];
    }
    return self;
}

- (void)buildContent {
    NSView* content = self.window.contentView;

    [content addSubview:[self labelWithText:@"OpenKey cần quyền Trợ năng (Accessibility) để hoạt động"
                                       font:[NSFont boldSystemFontOfSize:14]
                                      frame:NSMakeRect(20, 200, 440, 40)]];

    [content addSubview:[self labelWithText:@"1. Bấm \"Mở cài đặt\".\n"
                                             "2. Trong mục Quyền riêng tư & Bảo mật > Trợ năng, bật OpenKey.\n"
                                             "3. Quay lại đây, OpenKey sẽ tự khởi động.\n\n"
                                             "Nếu OpenKey đã được bật mà vẫn không nhận, hãy chọn OpenKey trong danh sách, bấm nút \"−\" để xoá, rồi cấp quyền lại."
                                       font:[NSFont systemFontOfSize:13]
                                      frame:NSMakeRect(20, 90, 440, 105)]];

    [content addSubview:[self labelWithText:@"Đang chờ cấp quyền..."
                                       font:[NSFont systemFontOfSize:12]
                                      frame:NSMakeRect(20, 60, 440, 18)]];

    NSButton* openButton = [self buttonWithTitle:@"Mở cài đặt"
                                          action:@selector(onOpenSettings:)
                                           frame:NSMakeRect(340, 14, 126, 32)];
    openButton.keyEquivalent = @"\r";
    [content addSubview:openButton];

    [content addSubview:[self buttonWithTitle:@"Thoát"
                                       action:@selector(onQuit:)
                                        frame:NSMakeRect(238, 14, 92, 32)]];
}

- (NSTextField*)labelWithText:(NSString*)text font:(NSFont*)font frame:(NSRect)frame {
    NSTextField* label = [[NSTextField alloc] initWithFrame:frame];
    label.stringValue = text;
    label.font = font;
    label.editable = NO;
    label.selectable = NO;
    label.bezeled = NO;
    label.drawsBackground = NO;
    return label;
}

- (NSButton*)buttonWithTitle:(NSString*)title action:(SEL)action frame:(NSRect)frame {
    NSButton* button = [[NSButton alloc] initWithFrame:frame];
    button.title = title;
    button.bezelStyle = NSBezelStyleRounded;
    button.target = self;
    button.action = action;
    return button;
}

- (void)present {
    if (!self.window.isVisible)
        [self.window center];
    [NSApp activateIgnoringOtherApps:YES];
    [self.window makeKeyAndOrderFront:nil];

    if (!_timer) {
        _timer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                  target:self
                                                selector:@selector(checkPermission:)
                                                userInfo:nil
                                                 repeats:YES];
    }
}

- (void)checkPermission:(NSTimer*)timer {
    if (!MJAccessibilityIsEnabled())
        return;

    [_timer invalidate];
    _timer = nil;
    [self.window orderOut:nil];

    if (_grantedHandler) {
        void (^handler)(void) = _grantedHandler;
        _grantedHandler = nil;
        handler();
    }
}

- (void)onOpenSettings:(id)sender {
    //the system prompt also adds OpenKey to the Accessibility list
    MJAccessibilityOpenPanel();
    [[NSWorkspace sharedWorkspace] openURL:[NSURL URLWithString:kAccessibilityPaneURL]];
}

- (void)onQuit:(id)sender {
    [NSApp terminate:nil];
}

//without permission there is no status bar item, so closing the window quits
- (void)windowWillClose:(NSNotification*)notification {
    [NSApp terminate:nil];
}

@end
