#import <XCTest/XCTest.h>
#import "RNMessageStream.h"
#import "Kiwi.h"
#import <UserNotifications/UserNotifications.h>
#import <OCMock/OCMock.h>
#import <SailthruMobile/SailthruMobile.h>

using JS::NativeRNMessageStream::RNMessage;

@interface RNMessageStream (PresentationTests)
+ (STMMessage *)messageFromRNMessage:(RNMessage &)message;
@end

@interface STMMessage (PresentationTests)
- (NSDictionary *)dictionary;
@end


NSDictionary* createRNMessageContents() {
    return @{
        @"title": @"Test Title",
        @"text": @"Test Text",
        @"id": @"1234567890",
        @"type": @"text_message",
        @"is_read": @1,
    };
}


SPEC_BEGIN(RNMessageStreamSpec)

describe(@"RNMessageStream", ^{
    __block STMMessageStream *messageStream = nil;
    __block RNMessageStream *rnMessageStream = nil;
    RNMessage *rnMessage = new RNMessage(createRNMessageContents());

    beforeEach(^{
        messageStream = [STMMessageStream mock];
        [messageStream stub:@selector(setDelegate:)];
        [STMMessageStream stub:@selector(new) andReturn:messageStream];
        rnMessageStream = [[RNMessageStream alloc] init];
    });

    afterAll(^{
        delete rnMessage;
    });
    
    context(@"the init method", ^{
        it(@"sets message stream delegate as self", ^{
            [[messageStream should] receive:@selector(setDelegate:)];
            RNMessageStream *rnMessageStream = [[RNMessageStream alloc] init];
            (void)rnMessageStream;
        });
    });
    
    context(@"the getMessage method", ^{
        it(@"calls the native method", ^{
            [[messageStream should] receive:@selector(messageFor:withCompletion:)];
            [rnMessageStream getMessage:@"test" resolve:nil reject:nil];
        });

        it(@"returns the message on success", ^{
            // Setup variables
            __block NSArray *check = nil;
            STMMessage *message = [STMMessage new];
            RCTPromiseResolveBlock resolve = ^(NSArray* count) {
                check = count;
            };
            KWCaptureSpy *messageIdCapture = [messageStream captureArgument:@selector(messageFor:withCompletion:) atIndex:0];
            KWCaptureSpy *completionCapture = [messageStream captureArgument:@selector(messageFor:withCompletion:) atIndex:1];

            // Start test
            [rnMessageStream getMessage:@"test" resolve:resolve reject:nil];

            // Capture arguments
            NSString *messageId = messageIdCapture.argument;
            [[messageId should] equal:@"test"];
            void (^completeBlock)(STMMessage * _Nullable, NSError * _Nullable) = completionCapture.argument;
            completeBlock(message, nil);

            // Verify result
            [[check shouldNot] beNil];
            [[check should] beKindOfClass:[NSDictionary class]];
        });

        it(@"returns the error on failure", ^{
            // Setup variables
            __block NSError *check = nil;
            RCTPromiseRejectBlock reject = ^(NSString* e, NSString* f, NSError* error) {
                check = error;
            };
            KWCaptureSpy *capture = [messageStream captureArgument:@selector(messageFor:withCompletion:) atIndex:1];

            // Start test
            [rnMessageStream getMessage:@"test" resolve:nil reject:reject];

            // Capture argument
            void (^completeBlock)(NSUInteger, NSError * _Nullable) = capture.argument;
            NSError *error = [NSError errorWithDomain:@"test" code:1 userInfo:nil];
            completeBlock(0, error);

            // Verify result
            [[check should] equal:error];
        });
    });
    
    context(@"the getMessages method", ^{
        it(@"calls the native method", ^{
            [[messageStream should] receive:@selector(messages:)];
            [rnMessageStream getMessages:nil reject:nil];
        });
        
        it(@"returns message array on success", ^{
            // Setup variables
            __block NSArray *check = nil;
            NSArray *inputArray = @[];
            RCTPromiseResolveBlock resolve = ^(NSArray* count) {
                check = count;
            };
            KWCaptureSpy *capture = [messageStream captureArgument:@selector(messages:) atIndex:0];
            
            // Start test
            [rnMessageStream getMessages:resolve reject:nil];
            
            // Capture argument
            void (^completeBlock)(NSArray * _Nullable, NSError * _Nullable) = capture.argument;
            completeBlock(inputArray, nil);
            
            // Verify result
            [[check shouldNot] beNil];
            [[check should] beKindOfClass:[NSArray class]];
        });
        
        it(@"returns error on failure", ^{
            // Setup variables
            __block NSError *check = nil;
            RCTPromiseRejectBlock reject = ^(NSString* e, NSString* f, NSError* error) {
                check = error;
            };
            KWCaptureSpy *capture = [messageStream captureArgument:@selector(messages:) atIndex:0];
            
            // Start test
            [rnMessageStream getMessages:nil reject:reject];
            
            // Capture argument
            void (^completeBlock)(NSUInteger, NSError * _Nullable) = capture.argument;
            NSError *error = [NSError errorWithDomain:@"test" code:1 userInfo:nil];
            completeBlock(0, error);
            
            // Verify result
            [[check should] equal:error];
        });
    });
    
    context(@"the getUnreadCount method", ^{
        it(@"calls the native method", ^{
            [[messageStream should] receive:@selector(unreadCount:)];
            
            [rnMessageStream getUnreadCount:nil reject:nil];
        });
        
        it(@"returns count on success", ^{
            // Setup variables
            __block NSNumber *check = nil;
            NSUInteger count = 5;
            RCTPromiseResolveBlock resolve = ^(NSNumber* count) {
                check = count;
            };
            KWCaptureSpy *capture = [messageStream captureArgument:@selector(unreadCount:) atIndex:0];
            
            // Start test
            [rnMessageStream getUnreadCount:resolve reject:nil];
            
            // Capture argument
            void (^completeBlock)(NSUInteger, NSError * _Nullable) = capture.argument;
            completeBlock(count, nil);
            
            // Verify result
            [[check shouldNot] beNil];
            [[check should] equal:@(count)];
        });
        
        it(@"returns error on failure", ^{
            // Setup variables
            __block NSError *check = nil;
            RCTPromiseRejectBlock reject = ^(NSString* e, NSString* f, NSError* error) {
                check = error;
            };
            KWCaptureSpy *capture = [messageStream captureArgument:@selector(unreadCount:) atIndex:0];
            
            // Start test
            [rnMessageStream getUnreadCount:nil reject:reject];
            
            // Capture argument
            void (^completeBlock)(NSUInteger, NSError * _Nullable) = capture.argument;
            NSError *error = [NSError errorWithDomain:@"test" code:1 userInfo:nil];
            completeBlock(0, error);
            
            // Verify result
            [[check should] equal:error];
        });
    });
    
    context(@"the markMessageAsRead:resolve:reject: method", ^{
        it(@"calls the native method", ^{
            [[messageStream should] receive:@selector(markMessageAsRead:withResponse:)];
            [rnMessageStream markMessageAsRead:*rnMessage resolve:nil reject:nil];
        });
    });
    
    context(@"the removeMessage:resolve:reject: method", ^{
        it(@"calls the native method", ^{
            [[messageStream should] receive:@selector(removeMessage:withResponse:)];
            [rnMessageStream removeMessage:*rnMessage resolve:nil reject:nil];
        });
    });
    
    context(@"the presentMessageDetail: method", ^{
        it(@"calls the native method", ^{
            [[expectFutureValue(messageStream) shouldEventuallyBeforeTimingOutAfter(5)] receive:@selector(presentMessageDetailForMessage:)];
            [rnMessageStream presentMessageDetail:*rnMessage];
        });
    });
    
    context(@"the dismissMessageDetail method", ^{
        it(@"calls the native method", ^{
            [[expectFutureValue(messageStream) shouldEventuallyBeforeTimingOutAfter(5)] receive:@selector(dismissMessageDetail)];
            
            [rnMessageStream dismissMessageDetail];
        });
    });
    
    context(@"the registerMessageImpression:message: method", ^{
        it(@"calls the native method", ^{
            [[messageStream should] receive:@selector(registerImpressionWithType:forMessage:)];
            [rnMessageStream registerMessageImpression:1 message:*rnMessage];
        });
    });
    
    context(@"the clearMessages method", ^{
        it(@"calls the native method", ^{
            [[messageStream should] receive:@selector(clearMessagesWithResponse:)];
            
            [rnMessageStream clearMessages:nil reject:nil];
        });
        
        it(@"returns success", ^{
            // Setup variables
            __block BOOL check = NO;
            RCTPromiseResolveBlock resolve = ^(NSObject *ignored) {
                check = YES;
            };
            KWCaptureSpy *capture = [messageStream captureArgument:@selector(clearMessagesWithResponse:) atIndex:0];
            
            // Start test
            [rnMessageStream clearMessages:resolve reject:nil];
            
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
            KWCaptureSpy *capture = [messageStream captureArgument:@selector(clearMessagesWithResponse:) atIndex:0];
            
            // Start test
            [rnMessageStream clearMessages:nil reject:reject];
            
            // Capture argument
            void (^completeBlock)(NSError * _Nullable) = capture.argument;
            NSError *error = [NSError errorWithDomain:@"test" code:1 userInfo:nil];
            completeBlock(error);
            
            // Verify result
            [[check should] equal:error];
        });
    });
    context(@"the useDefaultInAppNotification method", ^{
        it(@"sets the default value as YES", ^{
            [rnMessageStream useDefaultInAppNotification:YES];
            
            [[theValue(rnMessageStream.defaultInAppNotification) should] equal:theValue(YES)];
        });
        it(@"sets the default value as NO", ^{
            [rnMessageStream useDefaultInAppNotification:NO];
            
            [[theValue(rnMessageStream.defaultInAppNotification) should] equal:theValue(NO)];
        });
    });
    context(@"asynchronous presentation decisions", ^{
        it(@"preserves reserved presentation settings when a message returns from JavaScript", ^{
            NSMutableDictionary *input = [createRNMessageContents() mutableCopy];
            NSDictionary *settings = @{@"version": @1, @"notification": @{@"style": @"modal"}};
            input[@"_st_inapp_presentation"] = settings;
            RNMessage message(input);
            STMMessage *nativeMessage = [RNMessageStream messageFromRNMessage:message];
            [[[nativeMessage dictionary][@"_st_inapp_presentation"] should] equal:settings];
        });
        it(@"enables callbacks independently and correlates one response per request", ^{
            id mockStream = OCMPartialMock(rnMessageStream);
            OCMStub([mockStream emitOnPresentationRequest:[OCMArg any]]);
            [rnMessageStream setPresentationCallbacksEnabled:YES detail:NO];
            [[theValue([rnMessageStream respondsToSelector:@selector(prepareInAppNotificationForMessage:requestID:completion:)]) should] beYes];
            [[theValue([rnMessageStream respondsToSelector:@selector(prepareMessageDetailForMessage:requestID:completion:)]) should] beNo];
            STMMessage *message = [STMMessage new];
            message.title = @"Test";
            __block STMInAppPresentationDecision *first = nil;
            __block STMInAppPresentationDecision *second = nil;
            [rnMessageStream prepareInAppNotificationForMessage:message requestID:@"one" completion:^(STMInAppPresentationDecision *decision) { first = decision; }];
            [rnMessageStream prepareInAppNotificationForMessage:message requestID:@"two" completion:^(STMInAppPresentationDecision *decision) { second = decision; }];
            [rnMessageStream completePresentation:@"two" action:@"display" configuration:@{@"style": @"modal", @"shows_close_button": @NO}];
            [rnMessageStream completePresentation:@"two" action:@"suppress" configuration:nil];
            [[first should] beNil];
            [[theValue(second.action) should] equal:theValue(STMInAppPresentationActionDisplay)];
            [[theValue(second.configuration.presentationStyle) should] equal:theValue(STMInAppPresentationStyleModal)];
            [[second.configuration.showsCloseButton should] equal:@NO];
            [rnMessageStream completePresentation:@"one" action:@"handled" configuration:nil];
            [[theValue(first.action) should] equal:theValue(STMInAppPresentationActionHandled)];
            [mockStream stopMocking];
        });
    });
    it(@"cancels only the disabled presentation callback", ^{
        id mockStream = OCMPartialMock(rnMessageStream);
        OCMStub([mockStream emitOnPresentationRequest:[OCMArg any]]);
        [rnMessageStream setPresentationCallbacksEnabled:YES detail:YES];
        STMMessage *message = [STMMessage new];
        message.title = @"Test";
        __block STMInAppPresentationDecision *popup = nil;
        __block STMInAppPresentationDecision *detail = nil;
        [rnMessageStream prepareInAppNotificationForMessage:message requestID:@"popup" completion:^(STMInAppPresentationDecision *decision) { popup = decision; }];
        [rnMessageStream prepareMessageDetailForMessage:message requestID:@"detail" completion:^(STMInAppPresentationDecision *decision) { detail = decision; }];
        [rnMessageStream setPresentationCallbacksEnabled:NO detail:YES];
        [[theValue(popup.action) should] equal:theValue(STMInAppPresentationActionSuppress)];
        [[detail should] beNil];
        [rnMessageStream completePresentation:@"popup" action:@"display" configuration:nil];
        [rnMessageStream completePresentation:@"detail" action:@"handled" configuration:nil];
        [[theValue(popup.action) should] equal:theValue(STMInAppPresentationActionSuppress)];
        [[theValue(detail.action) should] equal:theValue(STMInAppPresentationActionHandled)];
        [mockStream stopMocking];
    });
    context(@"the shouldPresentInAppNotificationForMessage method", ^{
        __block STMMessage *marMessage;
        __block BOOL check;
        __block id mockRnMessageStream;

        beforeEach(^{
            rnMessageStream = [RNMessageStream new];
            mockRnMessageStream = OCMPartialMock(rnMessageStream);
            marMessage = [[STMMessage alloc] init];
            marMessage.title = @"Testing";
            marMessage.type = STMMessageTypeText;
            marMessage.text = @"Test Body";
            marMessage.attributes = @{@"attributeKey": @"attributeValue"};
        });

        afterEach(^{
            [mockRnMessageStream stopMocking];
        });

        context(@"the shouldPresentInAppNotificationForMessage method", ^{
            it(@"returns YES when defaultInAppNotification is YES", ^{
                [mockRnMessageStream useDefaultInAppNotification:YES];

                BOOL check = [rnMessageStream shouldPresentInAppNotificationForMessage:marMessage];

                [[theValue(check) should] equal:theValue(YES)];
            });

            it(@"returns YES when defaultInAppNotification is NO and notifyInAppHandled is NO", ^{
                [mockRnMessageStream useDefaultInAppNotification:NO];

                [[[mockRnMessageStream stub] andDo:^(NSInvocation *invocation) {
                    [mockRnMessageStream notifyInAppHandled:NO];
                }] emitInAppNotification:[OCMArg any]];

                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    check = [rnMessageStream shouldPresentInAppNotificationForMessage:marMessage];
                });

                [[expectFutureValue(theValue(check)) shouldEventually] beYes];
            });

            it(@"returns NO when defaultInAppNotification is NO and notifyInAppHandled is YES", ^{
                [mockRnMessageStream useDefaultInAppNotification:NO];

                [[[mockRnMessageStream stub] andDo:^(NSInvocation *invocation) {
                    [mockRnMessageStream notifyInAppHandled:YES];
                }] emitInAppNotification:[OCMArg any]];

                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    check = [rnMessageStream shouldPresentInAppNotificationForMessage:marMessage];
                });

                [[expectFutureValue(theValue(check)) shouldEventually] beNo];
            });

            it(@"returns YES after timeout when defaultInAppNotification is NO and JS does not respond", ^{
                [mockRnMessageStream useDefaultInAppNotification:NO];
                rnMessageStream.notificationTimeoutSeconds = 0.2;

                [[[mockRnMessageStream stub] andDo:^(NSInvocation *invocation) {
                    // do nothing — simulate JS not responding
                }] emitInAppNotification:[OCMArg any]];

                CFTimeInterval start = CFAbsoluteTimeGetCurrent();
                BOOL result = [rnMessageStream shouldPresentInAppNotificationForMessage:marMessage];
                CFTimeInterval elapsed = CFAbsoluteTimeGetCurrent() - start;

                [[theValue(result) should] beYes];
                [[theValue(elapsed) should] beGreaterThan:theValue(0.15)];
                [[theValue(elapsed) should] beLessThan:theValue(1.2)];
            });
        });
    });
});

SPEC_END
