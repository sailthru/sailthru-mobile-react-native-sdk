#import <React/RCTEventEmitter.h>
#import <SailthruMobile/SailthruMobile.h>
#import <ReactNativeMobileSdkSpec/ReactNativeMobileSdkSpec.h>
@interface RNMessageStream : NativeRNMessageStreamSpecBase <NativeRNMessageStreamSpec, STMMessageStreamDelegate>

@property (nonatomic, strong) dispatch_semaphore_t eventSemaphore;
@property (nonatomic, assign) BOOL defaultInAppNotification;
@property (nonatomic, assign) BOOL inAppNotificationHandled;
@property (nonatomic, assign) NSTimeInterval notificationTimeoutSeconds;
- (void)emitInAppNotification:(NSDictionary *)payload;

@end
