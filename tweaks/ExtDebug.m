#import "StdPatch/StdPatch.h"

// ponytail: temporary debug tweak — dump view hierarchy around extensions & sidebar

static void logAncestors(NSView *view, const char *label) {
    NSLog(@"[ExtDebug] --- %s ancestor chain ---", label);
    NSView *v = view;
    int depth = 0;
    while (v && depth < 15) {
        NSLog(@"[ExtDebug]  %d: %@ frame=(%g,%g,%g,%g) subs=%lu",
              depth, NSStringFromClass([v class]),
              v.frame.origin.x, v.frame.origin.y,
              v.frame.size.width, v.frame.size.height,
              (unsigned long)v.subviews.count);
        v = v.superview;
        depth++;
    }
}

static void logChildren(NSView *parent, const char *label) {
    NSLog(@"[ExtDebug] --- %s children ---", label);
    for (NSView *sub in parent.subviews) {
        NSLog(@"[ExtDebug]   %@ frame=(%g,%g,%g,%g) hidden=%d",
              NSStringFromClass([sub class]),
              sub.frame.origin.x, sub.frame.origin.y,
              sub.frame.size.width, sub.frame.size.height,
              sub.isHidden);
    }
}

static void findAndLog(void) {
    // Find PinnedExtensionViews
    NSArray *extViews = DPFindViews(DPDiaPinnedExtension);
    NSLog(@"[ExtDebug] Total PinnedExtensionViews: %lu", (unsigned long)extViews.count);

    if (extViews.count > 0) {
        NSView *first = extViews[0];
        logAncestors(first, "Extension");
        if (first.superview) {
            logChildren(first.superview, "Extension parent");
            if (first.superview.superview) {
                logChildren(first.superview.superview, "Extension grandparent");
            }
        }
        for (NSView *ext in extViews) {
            NSLog(@"[ExtDebug]   ext frame=(%g,%g,%g,%g) hidden=%d",
                  ext.frame.origin.x, ext.frame.origin.y,
                  ext.frame.size.width, ext.frame.size.height,
                  ext.isHidden);
        }
    } else {
        NSLog(@"[ExtDebug] NO PinnedExtensionView found!");
    }

    // Find sidebar header
    NSArray *headers = DPFindViews(DPDiaSidebarHeader);
    NSLog(@"[ExtDebug] SidebarHeaderViews: %lu", (unsigned long)headers.count);
    if (headers.count > 0) {
        logAncestors(headers[0], "Sidebar header");
        if ([headers[0] superview]) {
            logChildren([headers[0] superview], "Sidebar header parent");
        }
    }

    // Find sidebar footer
    NSArray *footers = DPFindViews(DPDiaSidebarFooter);
    NSLog(@"[ExtDebug] SidebarFooterViews: %lu", (unsigned long)footers.count);

    // Find sidebar root
    NSArray *roots = DPFindViews(DPDiaSidebarRoot);
    NSLog(@"[ExtDebug] SidebarRootViews: %lu", (unsigned long)roots.count);
    if (roots.count > 0) {
        logChildren(roots[0], "Sidebar root");
    }
}

static void installPatch(void) {
    DPOnLaunch(^{
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            findAndLog();
        });
    });
}

DP_PATCH(ExtDebug) {
    .key = @"extDebug",
    .defaultOn = YES,
    .title = @"Extension Debug",
    .detail = @"Logs extension and sidebar view hierarchy on launch",
    .symbol = @"ladybug",
    .tint = @"systemRedColor",
    .section = @"ArcToDiaUI",
    .install = installPatch,
    .apply = NULL,
    .relaunch = YES,
};
