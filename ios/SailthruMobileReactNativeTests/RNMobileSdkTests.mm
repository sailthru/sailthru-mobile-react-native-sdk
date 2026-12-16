
#import <XCTest/XCTest.h>
#import "RNMobileSdk.h"
#import "Kiwi.h"
#import <UserNotifications/UserNotifications.h>
#import <SailthruMobile/SailthruMobile.h>

// interfaces to match RNMobileSdk
@interface STMMobileSdk ()

- (void)setWrapperName:(NSString *)wrapperName andVersion:(NSString *)wrapperVersion;

@end


SPEC_BEGIN(RNMobileSdkSpec)

describe(@"RNMobileSdk", ^{
    __block STMMobileSdk *mobileSdk = nil;
    __block STMMessageStream *messageStream = nil;
    __block RNMobileSdk *rnMobileSdk = nil;
    
    beforeEach(^{
        mobileSdk = [STMMobileSdk mock];
        [mobileSdk stub:@selector(setWrapperName:andVersion:)];
        [STMMobileSdk stub:@selector(new) andReturn:mobileSdk];
        
        messageStream = [STMMessageStream mock];
        [messageStream stub:@selector(setDelegate:)];
        [STMMessageStream stub:@selector(new) andReturn:messageStream];
        
        rnMobileSdk = [[RNMobileSdk alloc] init];
    });
    
    context(@"the init method", ^{
        it(@"sets the wrapper name and version", ^{
            [[mobileSdk should] receive:@selector(setWrapperName:andVersion:)];
            RNMobileSdk *rnMobileSdk = [[RNMobileSdk alloc] init];
            (void)rnMobileSdk;
        });
    });
    
    context(@"the updateLocation method", ^{
        it(@"calls the native method", ^{
            CGFloat latitude = 10, longitude = 15;
            [[mobileSdk should] receive:@selector(updateLocation:)];
            KWCaptureSpy *capture = [mobileSdk captureArgument:@selector(updateLocation:) atIndex:0];
            
            [rnMobileSdk updateLocation:latitude lon:longitude];
            
            CLLocation *location = capture.argument;
            [[theValue(location.coordinate.latitude) should] equal:theValue(latitude)];
            [[theValue(location.coordinate.longitude) should] equal:theValue(longitude)];
        });
    });
    
    context(@"the getDeviceID:reject: method", ^{
        it(@"calls the native method", ^{
            [[mobileSdk should] receive:@selector(deviceID:)];
            
            [rnMobileSdk getDeviceID:nil reject:nil];
        });
        
        it(@"returns count on success", ^{
            // Setup variables
            __block NSString *check = nil;
            NSString *deviceID = @"Device ID";
            RCTPromiseResolveBlock resolve = ^(NSString* deviceID) {
                check = deviceID;
            };
            KWCaptureSpy *capture = [mobileSdk captureArgument:@selector(deviceID:) atIndex:0];
            
            // Start test
            [rnMobileSdk getDeviceID:resolve reject:nil];
            
            // Capture argument
            void (^completeBlock)(NSString * _Nullable, NSError * _Nullable) = capture.argument;
            completeBlock(deviceID, nil);
            
            // Verify result
            [[check shouldNot] beNil];
            [[check should] equal:deviceID];
        });
        
        it(@"returns error on failure", ^{
            // Setup variables
            __block NSError *check = nil;
            RCTPromiseRejectBlock reject = ^(NSString* e, NSString* f, NSError* error) {
                check = error;
            };
            KWCaptureSpy *capture = [mobileSdk captureArgument:@selector(deviceID:) atIndex:0];
            
            // Start test
            [rnMobileSdk getDeviceID:nil reject:reject];
            
            // Capture argument
            void (^completeBlock)(NSString * _Nullable, NSError * _Nullable) = capture.argument;
            NSError *error = [NSError errorWithDomain:@"test" code:1 userInfo:nil];
            completeBlock(0, error);
            
            // Verify result
            [[check should] equal:error];
        });
    });
    
    context(@"the setGeoIPTrackingEnabled:resolve:reject: method", ^{
        it(@"calls the native method", ^{
            [[mobileSdk should] receive:@selector(setGeoIPTrackingEnabled:withResponse:) withArguments:theValue(YES), any(), any()];
            
            [rnMobileSdk setGeoIPTrackingEnabled:YES resolve:nil reject:nil];
        });
        
        it(@"returns success", ^{
            // Setup variables
            __block BOOL check = NO;
            RCTPromiseResolveBlock resolve = ^(NSObject *ignored) {
                check = YES;
            };
            KWCaptureSpy *capture = [mobileSdk captureArgument:@selector(setGeoIPTrackingEnabled:withResponse:) atIndex:1];
            
            // Start test
            [rnMobileSdk setGeoIPTrackingEnabled:YES resolve:resolve reject:nil];
            
            // Capture argument
            void (^completeBlock)(NSError * _Nullable) = capture.argument;
            completeBlock(nil);
            
            // Verify result
            [[theValue(check) should] equal:theValue(YES)];
        });
        
        it(@"returns error on failure", ^{
            // Setup variables
            __block NSError *check = nil;
            RCTPromiseRejectBlock reject = ^(NSString* e, NSString* f, NSError* error) {
                check = error;
            };
            KWCaptureSpy *capture = [mobileSdk captureArgument:@selector(setGeoIPTrackingEnabled:withResponse:) atIndex:1];
            
            // Start test
            [rnMobileSdk setGeoIPTrackingEnabled:YES resolve:nil reject:reject];
            
            // Capture argument
            void (^completeBlock)(NSError * _Nullable) = capture.argument;
            NSError *error = [NSError errorWithDomain:@"test" code:1 userInfo:nil];
            completeBlock(error);
            
            // Verify result
            [[check should] equal:error];
        });
    });
    
    context(@"the setCrashHandlersEnabled: method", ^{
        it(@"calls the native method", ^{
            [[mobileSdk should] receive:@selector(setCrashHandlersEnabled:)];
            
            [rnMobileSdk setCrashHandlersEnabled:YES];
        });
    });
    
    context(@"the registerForPushNotifications method", ^{
        __block NSProcessInfo *mockInfo = nil;
        __block UNUserNotificationCenter *mockCenter;
        
        beforeEach(^{
            NSOperatingSystemVersion version;
            version.majorVersion = 10;
            version.minorVersion = 0;
            version.patchVersion = 0;
            
            mockInfo = [NSProcessInfo mock];
            [mockInfo stub:@selector(operatingSystemVersion) andReturn:theValue(version)];
            
            [NSProcessInfo stub:@selector(processInfo) andReturn:mockInfo];
            
            mockCenter = [UNUserNotificationCenter mock];
            [mockCenter stub:@selector(requestAuthorizationWithOptions:completionHandler:)];
            [UNUserNotificationCenter stub:@selector(currentNotificationCenter) andReturn:mockCenter];
        });
        
        it(@"requests authorization from the UNUserNotificationCenter", ^{
            [[mockCenter should] receive:@selector(requestAuthorizationWithOptions:completionHandler:)];
            
            [rnMobileSdk registerForPushNotifications];
        });
        
        context(@"if application is not registered for remote notifications", ^{
            __block UIApplication *mockApplication;
            beforeEach(^{
                mockApplication = [UIApplication mock];
                [mockApplication stub:@selector(isRegisteredForRemoteNotifications) andReturn:theValue(NO)];
                [UIApplication stub:@selector(sharedApplication) andReturn:mockApplication];
            });
            
            it(@"registers for remote notifications", ^{
                [[mockApplication should] receive:@selector(registerForRemoteNotifications)];
                
                [rnMobileSdk registerForPushNotifications];
            });
        });
    });
    
    context(@"the syncNotificationSettings method", ^{
        it(@"calls the native method", ^{
            [[mobileSdk should] receive:@selector(syncNotificationSettings)];
            
            [rnMobileSdk syncNotificationSettings];
        });
    });
    
    context(@"the setInAppNotificationsEnabled: method", ^{
        it(@"calls the native method", ^{
            [[mobileSdk should] receive:@selector(setInAppNotificationsEnabled:)];
            
            [rnMobileSdk setInAppNotificationsEnabled:YES];
        });
    });
    
});

SPEC_END
