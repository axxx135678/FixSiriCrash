#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <dlfcn.h>

static void noop_void(id self, SEL _cmd) {
}

static NSInteger denied_status(id self, SEL _cmd) {
    return 2; // INSiriAuthorizationStatusDenied
}

static void denied_request(id self, SEL _cmd, void (^handler)(NSInteger)) {
    if (handler) {
        handler(2);
    }
}

static NSString *nil_language(id self, SEL _cmd) {
    return nil;
}

static void replace_class_method(Class cls, SEL sel, IMP imp) {
    Method m = class_getClassMethod(cls, sel);
    if (m) method_setImplementation(m, imp);
}

static void replace_instance_method(Class cls, SEL sel, IMP imp) {
    Method m = class_getInstanceMethod(cls, sel);
    if (m) method_setImplementation(m, imp);
}

__attribute__((constructor))
static void FixSiriCrashInit(void) {
    dlopen("/System/Library/Frameworks/Intents.framework/Intents", RTLD_NOW);
    Class cls = objc_getClass("INPreferences");
    if (!cls) return;

    replace_instance_method(cls, NSSelectorFromString(@"assertThisProcessHasSiriEntitlement"), (IMP)noop_void);
    replace_class_method(cls, NSSelectorFromString(@"siriAuthorizationStatus"), (IMP)denied_status);
    replace_class_method(cls, NSSelectorFromString(@"requestSiriAuthorization:"), (IMP)denied_request);
    replace_class_method(cls, NSSelectorFromString(@"siriLanguageCode"), (IMP)nil_language);
    replace_instance_method(cls, NSSelectorFromString(@"_siriAuthorizationStatus"), (IMP)denied_status);
    replace_instance_method(cls, NSSelectorFromString(@"requestSiriAuthorization:"), (IMP)denied_request);
    replace_instance_method(cls, NSSelectorFromString(@"_siriLanguageCode"), (IMP)nil_language);
}
