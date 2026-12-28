#import "AsyncStorage.h"

#import "RNCAsyncStorage.h"  // legacy storage

#if !TARGET_OS_VISION

#if __has_include("AsyncStorage-Swift.h")
#import "AsyncStorage-Swift.h"
#elif __has_include(<AsyncStorage/AsyncStorage-Swift.h>)
#import <AsyncStorage/AsyncStorage-Swift.h>
#endif

#endif

// A legacy storage failure rejects the way the Android legacy module does
// (createExceptionHandler): userInfo.type is "LegacyStorageException", so
// AsyncStorageError.nativeError classifies it, and the message carries the
// underlying cause (for example NSCocoaErrorDomain Code=640, out of space)
// instead of only the operation's name.
static NSString *RNCLegacyErrorMessage(NSString *operation, NSError *error)
{
    NSMutableArray<NSString *> *causes = [NSMutableArray new];
    id errors = error.userInfo[@"errors"];
    if ([errors isKindOfClass:[NSArray class]]) {
        for (id entry in (NSArray *)errors) {
            if ([entry isKindOfClass:[NSDictionary class]] &&
                [((NSDictionary *)entry)[@"message"] isKindOfClass:[NSString class]]) {
                [causes addObject:((NSDictionary *)entry)[@"message"]];
            }
        }
    }
    id message = error.userInfo[@"message"];
    if (causes.count == 0 && [message isKindOfClass:[NSString class]]) {
        [causes addObject:message];
    }
    if (causes.count == 0 && error != nil) {
        [causes addObject:error.localizedDescription];
    }
    if (causes.count == 0) {
        return operation;
    }
    return [NSString stringWithFormat:@"%@: %@", operation, [causes componentsJoinedByString:@"; "]];
}

static void RNCRejectLegacy(RCTPromiseRejectBlock reject, NSString *operation, NSError *error)
{
    NSString *message = RNCLegacyErrorMessage(operation, error);
    NSMutableDictionary *userInfo =
        error.userInfo ? [error.userInfo mutableCopy] : [NSMutableDictionary new];
    userInfo[@"type"] = @"LegacyStorageException";
    userInfo[@"message"] = message;
    NSError *legacyError = [NSError errorWithDomain:@"AsyncStorageError"
                                               code:error ? error.code : 0
                                           userInfo:userInfo];
    reject(@"AsyncStorageError", message, legacyError);
}

@implementation AsyncStorage
RCT_EXPORT_MODULE(RNAsyncStorage)

#if !TARGET_OS_VISION  // visionos not supported for SharedStorage
RCT_EXPORT_METHOD(getValues
                  : (nonnull NSString *)dbName keys
                  : (nonnull NSArray *)keys resolve
                  : (RCTPromiseResolveBlock)resolve reject
                  : (RCTPromiseRejectBlock)reject)
{
    RNStorage *db = [StorageRegistry.shared getRNStorageWithDbName:dbName];
    [db getWithKeys:keys resolver:resolve rejecter:reject];
}

RCT_EXPORT_METHOD(setValues
                  : (nonnull NSString *)dbName values
                  : (nonnull NSArray<NSDictionary *> *)values resolve
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{

    RNStorage *db = [StorageRegistry.shared getRNStorageWithDbName:dbName];
    [db setWithValues:values resolver:resolve rejecter:reject];
}

RCT_EXPORT_METHOD(removeValues
                  : (nonnull NSString *)dbName keys
                  : (nonnull NSArray *)keys resolve
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{

    RNStorage *db = [StorageRegistry.shared getRNStorageWithDbName:dbName];
    [db removeWithKeys:keys resolver:resolve rejecter:reject];
}

RCT_EXPORT_METHOD(clearStorage
                  : (nonnull NSString *)dbName resolve
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{

    RNStorage *db = [StorageRegistry.shared getRNStorageWithDbName:dbName];
    [db clearWithResolver:resolve rejecter:reject];
}

RCT_EXPORT_METHOD(storageExists
                  : (nonnull NSString *)dbName resolve
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{
    [StorageRegistry.shared storageExistsWithDbName:dbName resolver:resolve rejecter:reject];
}

RCT_EXPORT_METHOD(deleteStorage
                  : (nonnull NSString *)dbName resolve
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{
    [StorageRegistry.shared deleteStorageWithDbName:dbName resolver:resolve rejecter:reject];
}

RCT_EXPORT_METHOD(getKeys
                  : (nonnull NSString *)dbName resolve
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{

    RNStorage *db = [StorageRegistry.shared getRNStorageWithDbName:dbName];
    [db allKeysWithResolver:resolve rejecter:reject];
}
#endif

#pragma mark - Legacy Storage

RCT_EXPORT_METHOD(legacy_multiGet
                  : (nonnull NSArray *)keys resolve
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{
    RNCAsyncStorage *legacy = [RNCAsyncStorage sharedInstance];

    dispatch_async([legacy methodQueue], ^{
      NSError *error = nil;
      NSDictionary<NSString *, NSString *> *result = [legacy multiGet:keys error:&error];
      if (error) {
          dispatch_async(dispatch_get_main_queue(), ^{
            RNCRejectLegacy(reject, @"Failed to get values for keys", error);
          });
          return;
      }

      NSMutableArray *formatted = [NSMutableArray arrayWithCapacity:keys.count];
      for (NSString *key in keys) {
          id value = result[key];
          if (value == [NSNull null] || value == nil) {
              value = (id)kCFNull;
          }
          [formatted addObject:@[key, value]];
      }

      dispatch_async(dispatch_get_main_queue(), ^{
        resolve(formatted);
      });
    });
}

RCT_EXPORT_METHOD(legacy_multiSet
                  : (nonnull NSArray *)kvPairs resolve
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{
    RNCAsyncStorage *legacy = [RNCAsyncStorage sharedInstance];

    dispatch_async([legacy methodQueue], ^{
      NSError *error = nil;
      BOOL success = [legacy multiSet:kvPairs error:&error];

      if (!success) {
          dispatch_async(dispatch_get_main_queue(), ^{
            RNCRejectLegacy(reject, @"Failed to set key-value pairs", error);
          });
          return;
      }

      dispatch_async(dispatch_get_main_queue(), ^{
        resolve(nil);
      });
    });
}

RCT_EXPORT_METHOD(legacy_multiRemove
                  : (nonnull NSArray *)keys resolve
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{
    RNCAsyncStorage *legacy = [RNCAsyncStorage sharedInstance];

    dispatch_async([legacy methodQueue], ^{
      NSError *error = nil;
      BOOL success = [legacy multiRemove:keys error:&error];

      dispatch_async(dispatch_get_main_queue(), ^{
        if (!success) {
            RNCRejectLegacy(reject, @"Failed to remove keys", error);
        } else {
            resolve(nil);
        }
      });
    });
}

RCT_EXPORT_METHOD(legacy_getAllKeys
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{
    RNCAsyncStorage *legacy = [RNCAsyncStorage sharedInstance];

    dispatch_async([legacy methodQueue], ^{
      NSError *error = nil;
      NSArray<NSString *> *keys = [legacy getAllKeys:&error];

      dispatch_async(dispatch_get_main_queue(), ^{
        if (!keys) {
            RNCRejectLegacy(reject, @"Failed to get all keys", error);
        } else {
            resolve(keys);
        }
      });
    });
}

RCT_EXPORT_METHOD(legacy_clear
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{

    RNCAsyncStorage *legacy = [RNCAsyncStorage sharedInstance];

    dispatch_async([legacy methodQueue], ^{
      NSError *error = nil;
      BOOL success = [legacy clear:&error];

      dispatch_async(dispatch_get_main_queue(), ^{
        if (!success) {
            RNCRejectLegacy(reject, @"Failed to clear storage", error);
        } else {
            resolve(nil);
        }
      });
    });
}

RCT_EXPORT_METHOD(legacy_multiMerge
                  : (nonnull NSArray *)kvPairs resolve
                  : (nonnull RCTPromiseResolveBlock)resolve reject
                  : (nonnull RCTPromiseRejectBlock)reject)
{
    // merge is removed
    resolve(nil);
}

#ifdef RCT_NEW_ARCH_ENABLED
- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
    (const facebook::react::ObjCTurboModule::InitParams &)params
{
    return std::make_shared<facebook::react::NativeAsyncStorageSpecJSI>(params);
}
#endif

@end
