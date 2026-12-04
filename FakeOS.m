#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static NSOperatingSystemVersion kFake = {26, 0, 0};

static NSOperatingSystemVersion new_osv(id self, SEL _cmd) { return kFake; }
static NSString *new_sysver(id self, SEL _cmd) { return @"26.0"; }
static NSString *new_osstr(id self, SEL _cmd) { return @"Version 26.0 (Build 23A344)"; }
static BOOL new_atLeast(id self, SEL _cmd, NSOperatingSystemVersion v) {
    if (v.majorVersion != kFake.majorVersion) return v.majorVersion < kFake.majorVersion;
    return v.minorVersion <= kFake.minorVersion;
}

static void hook(Class c, SEL s, IMP imp) {
    Method m = class_getInstanceMethod(c, s);
    if (m) method_setImplementation(m, imp);
}

__attribute__((constructor)) static void init(void) {
    Class pi = [NSProcessInfo class];
    hook(pi, @selector(operatingSystemVersion), (IMP)new_osv);
    hook(pi, @selector(operatingSystemVersionString), (IMP)new_osstr);
    hook(pi, @selector(isOperatingSystemAtLeastVersion:), (IMP)new_atLeast);
    hook([UIDevice class], @selector(systemVersion), (IMP)new_sysver);
}
