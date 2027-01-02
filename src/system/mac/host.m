// What a Mac app needs from the system and Blood's ui package doesn't offer: the menu bar, the Trash,
// and the colours the user chose. See src/system/host.blood.
#import <AppKit/AppKit.h>

static int picked = -1;

@interface VenaMenu : NSObject
@end

@implementation VenaMenu
- (void)pick:(NSMenuItem *)item {
    picked = (int)item.tag;
    // The main loop may be asleep, and a menu doesn't wake it.
    NSEvent *wake = [NSEvent otherEventWithType:NSEventTypeApplicationDefined location:NSZeroPoint modifierFlags:0
                                      timestamp:0 windowNumber:0 context:nil subtype:0 data1:0 data2:0];
    [NSApp postEvent:wake atStart:NO];
}
@end

static NSString *text(const uint8_t *at, uint64_t len) {
    return [[NSString alloc] initWithBytes:at length:len encoding:NSUTF8StringEncoding] ?: @"";
}

static void add_item(NSMenu *menu, NSArray<NSString *> *parts, VenaMenu *target, NSInteger at) {
    NSString *keys = parts[2];
    NSEventModifierFlags mods = NSEventModifierFlagCommand;
    unichar f = 0;
    if ([keys hasPrefix:@"⇧"]) { mods |= NSEventModifierFlagShift; keys = [keys substringFromIndex:1]; }
    if ([keys hasPrefix:@"F"] && keys.length > 1) { f = NSF1FunctionKey + [keys substringFromIndex:1].intValue - 1; mods = 0; }
    NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:parts[1] action:@selector(pick:)
                                          keyEquivalent:f ? [NSString stringWithCharacters:&f length:1] : keys.lowercaseString];
    item.keyEquivalentModifierMask = mods;
    item.target = target;
    item.tag = parts[0].intValue;
    if (at < 0) [menu addItem:item];
    else [menu insertItem:item atIndex:MIN(at, menu.numberOfItems)];
}

// One line is one item: "id<tab>name<tab>keys". A line with only a name starts a menu, and an empty one is a divider.
// The first menu is the app's own, so its items go after the About item. Later menus go after it and before Edit.
void vena_mac_menus(const uint8_t *at, uint64_t len) {
    static VenaMenu *target;
    NSMenu *bar = NSApp.mainMenu;
    if (target || !bar) return;
    target = [VenaMenu new];
    NSInteger next = 1;
    NSInteger sections = 0;
    NSInteger appItemAt = -1;
    NSMenu *menu = nil;
    for (NSString *line in [text(at, len) componentsSeparatedByString:@"\n"]) {
        NSArray<NSString *> *parts = [line componentsSeparatedByString:@"\t"];
        if (parts.count == 3) {
            if (menu) add_item(menu, parts, target, appItemAt);
            if (appItemAt >= 0) appItemAt++;
            continue;
        }
        if (line.length == 0) { if (menu) [menu addItem:NSMenuItem.separatorItem]; continue; }
        NSInteger there = 0;
        if (sections++ == 0) {
            appItemAt = 1;
        } else {
            appItemAt = -1;
            there = [bar indexOfItemWithTitle:line];
            if (there < 0) {
                NSMenuItem *top = [[NSMenuItem alloc] initWithTitle:line action:nil keyEquivalent:@""];
                top.submenu = [[NSMenu alloc] initWithTitle:line];
                there = MIN(next, bar.numberOfItems);
                [bar insertItem:top atIndex:there];
            }
        }
        menu = [bar itemAtIndex:there].submenu;
        next = there + 1;
    }
}

int vena_mac_picked(void) {
    int was = picked;
    picked = -1;
    return was;
}

// The accent colour as 0xRRGGBB, and bit 24 when the system is dark.
uint32_t vena_mac_look(void) {
    // The first look comes before the window exists, so NSApp may not be set yet.
    NSApplication *app = NSApp ?: [NSApplication sharedApplication];
    NSAppearanceName name = [app.effectiveAppearance bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]];
    // The window's own appearance follows what Vena sets, so the setting itself is read.
    bool dark = [[NSUserDefaults.standardUserDefaults stringForKey:@"AppleInterfaceStyle"] isEqualToString:@"Dark"];
    __block NSColor *c = nil;
    [[NSAppearance appearanceNamed:name] performAsCurrentDrawingAppearance:^{
        c = [NSColor.controlAccentColor colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    }];
    uint32_t rgb = ((uint32_t)lround(c.redComponent * 255) << 16) | ((uint32_t)lround(c.greenComponent * 255) << 8) | (uint32_t)lround(c.blueComponent * 255);
    return rgb | (dark ? 1u << 24 : 0);
}

// Moves a file to the Trash and writes where it is now. Gives the length of that path, or 0.
uint64_t vena_mac_trash(const uint8_t *path, uint64_t len, uint8_t *out, uint64_t room) {
    NSURL *now = nil;
    if (![NSFileManager.defaultManager trashItemAtURL:[NSURL fileURLWithPath:text(path, len)] resultingItemURL:&now error:nil]) return 0;
    NSData *bytes = [now.path dataUsingEncoding:NSUTF8StringEncoding];
    if (!bytes || bytes.length > room) return 0;
    memcpy(out, bytes.bytes, bytes.length);
    return bytes.length;
}

// The bundle's Resources folder, where the app ships its fonts, wherever the process was started from. Gives its length, or 0.
uint64_t vena_mac_resource_dir(uint8_t *out, uint64_t room) {
    NSData *bytes = [NSBundle.mainBundle.resourcePath dataUsingEncoding:NSUTF8StringEncoding];
    if (!bytes || bytes.length > room) return 0;
    memcpy(out, bytes.bytes, bytes.length);
    return bytes.length;
}
