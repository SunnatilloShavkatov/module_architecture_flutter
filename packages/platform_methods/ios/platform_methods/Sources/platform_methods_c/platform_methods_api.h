// Objective-C view of `PlatformMethodsApi` (PlatformMethodsApi.swift), read by `dart run tool/ffigen.dart` and by the
// generated wrapper platform_methods_ios.m. Keep it identical to the Swift @objc API: selectors, parameter types and
// block signatures are matched at runtime, and a mismatch crashes.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface PlatformMethodsApi : NSObject

+ (BOOL)isEmulator;
+ (BOOL)isReviewAvailable;
+ (void)getDeviceIdWithCallback:(void (^)(NSString *_Nullable value, NSString *_Nullable code, NSString *_Nullable message, NSString *_Nullable details))callback;
+ (void)requestReviewWithCallback:(void (^)(NSString *_Nullable value, NSString *_Nullable code, NSString *_Nullable message, NSString *_Nullable details))callback;
+ (void)openStoreListing:(nullable NSString *)appStoreId callback:(void (^)(NSString *_Nullable value, NSString *_Nullable code, NSString *_Nullable message, NSString *_Nullable details))callback;

@end

NS_ASSUME_NONNULL_END
