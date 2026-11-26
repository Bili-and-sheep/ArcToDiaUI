#import "StdPatch/StdPatch.h"

// ponytail: let window close cleanly, then reopen a fresh one via Cmd+N menu action
// blocking NSWindow close causes zombie state → crash in DPPresentCommandBar

static BOOL _active = NO;
static BOOL _hooked = NO;
static id _observer = nil;

static BOOL hookShouldTerminateAfterLastWindow(id self, SEL _cmd, NSWindow *w) {
    if (_active) return NO;
    return (BOOL)DPCallOriginal(hookShouldTerminateAfterLastWindow, self, w);
}

static void reopenWindow(void) {
    NSMenu *mainMenu = [NSApp mainMenu];
    for (NSMenuItem *topItem in mainMenu.itemArray) {
        NSMenu *submenu = topItem.submenu;
        if (!submenu) continue;
        for (NSMenuItem *item in submenu.itemArray) {
            if ([item.keyEquivalent isEqualToString:@"n"] &&
                (item.keyEquivalentModifierMask & NSEventModifierFlagCommand) &&
                !(item.keyEquivalentModifierMask & NSEventModifierFlagShift) &&
                item.action) {
                [NSApp sendAction:item.action to:item.target from:item];
                return;
            }
        }
    }
}

static void startObserver(void) {
    if (_observer) return;
    _observer = [[NSNotificationCenter defaultCenter]
        addObserverForName:@"NSWindowDidCloseNotification"
                    object:nil
                     queue:nil
                usingBlock:^(NSNotification *note) {
        if (!_active) return;
        // Small delay to let the close finish cleanly
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            BOOL hasVisible = NO;
            for (NSWindow *w in [NSApp windows]) {
                if (w.isVisible && ![w isKindOfClass:[NSPanel class]]) {
                    hasVisible = YES;
                    break;
                }
            }
            if (!hasVisible) reopenWindow();
        });
    }];
}

static void installPatch(void) {
    DPPatch *patch = DPPatchNamed(@"arcKeepAlive");
    if (patch && DPEffectiveOn(patch)) {
        _active = YES;
        if (!_hooked) {
            _hooked = YES;
            Class delegate = [[NSApp delegate] class];
            if (delegate) {
                DPHookClass(delegate,
                            @selector(applicationShouldTerminateAfterLastWindowClosed:),
                            (IMP)hookShouldTerminateAfterLastWindow);
            }
        }
        DPOnLaunch(^{ startObserver(); });
    }
}

static void applyPatch(DPPatch *patch) {
    _active = patch->on;
    if (!_hooked) {
        _hooked = YES;
        Class delegate = [[NSApp delegate] class];
        if (delegate) {
            DPHookClass(delegate,
                        @selector(applicationShouldTerminateAfterLastWindowClosed:),
                        (IMP)hookShouldTerminateAfterLastWindow);
        }
    }
    startObserver();
}

DP_PATCH(ArcKeepAlive) {
    .key = @"arcKeepAlive",
    .defaultOn = YES,
    .title = @"Arc Keep Alive",
    .detail = @"Reopen window when all tabs close instead of quitting",
    .symbol = @"macwindow",
    .tint = @"systemPurpleColor",
    .section = @"ArcToDiaUI",
    .install = installPatch,
    .apply = applyPatch,
    .relaunch = YES,
};
