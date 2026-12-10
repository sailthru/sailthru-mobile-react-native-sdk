# React Native : SailthruMobile SDK

Wraps the native SailthruMobile SDK for React Native apps.

> **Requires React Native 0.80+ with New Architecture enabled.** This SDK uses TurboModules and does not support the legacy architecture.

## Installation

`npm install react-native-sailthru-mobile --save`

```js
import { MobileSdk, Sailthru, MessageStream, Cheetah } from "react-native-sailthru-mobile";
```

For iOS:

1. Enable dynamic frameworks in your app's Podfile with `use_frameworks! :linkage => :dynamic`, then run `pod install` in the `ios` folder.
2. Open the app's `.xcworkspace` in Xcode and add the Swift package `https://github.com/sailthru/sailthru-mobile-ios-sdk.git`. Select the exact version in `node_modules/react-native-sailthru-mobile/ios/.native-ios-version`.
3. Add both `SailthruMobile` and `SailthruMobileExtension` products to the **app target** under **Frameworks, Libraries, and Embedded Content**, with **Embed & Sign** selected.

The podspec's `spm_dependency` links these products to the wrapper, but React Native does not add them to the app target automatically. The app target needs them to link native SailthruMobile calls and embed the dynamic frameworks.

On Android, use API 24 or higher and add our Maven URL to the repositories in the app-level `build.gradle`.

```
maven {
    url "https://github.com/sailthru/maven-repository/raw/master/"
}
```

You'll then need to call `startEngine` in the native SDKs when the application is created:


### iOS
Objective-C
```objc
#import <SailthruMobile/SailthruMobile.h>

- (BOOL)application:(UIApplication * )application didFinishLaunchingWithOptions:(NSDictionary * )launchOptions {
      ...
      NSError *error = nil;
      if (![[STMMobileSdk new] startEngine:SDK_KEY withAuthorizationOption:STMPushAuthorizationOptionProvisional error:&error]) {
          // Handle SDK initialization failure.
      }
      ...
}
```
Swift
```swift
import SailthruMobile

func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    ...
    do {
        try STMMobileSdk().startEngine(SDK_KEY, with: .provisional)
    } catch {
        // Handle SDK initialization failure.
    }
    ...
}
```

### Android
Java
```java
import com.sailthru.mobile.sdk.MobileSdk;

public class MainApplication extends Application implements ReactApplication {

    @Override
    public void onCreate() {
      super.onCreate();
      ...
      new MobileSdk().startEngine(this, SDK_KEY); // Obtain SDK key from your SailthruMobile app settings
      ...
    }

}
```
Kotlin
```kotlin
import com.sailthru.mobile.sdk.MobileSdk

class MainApplication : Application(), ReactApplication {

  override fun onCreate() {
    super.onCreate()
    ...
     MobileSdk().startEngine(this, SDK_KEY) // Obtain SDK key from your SailthruMobile app settings
    ...
  }

}
```

## Example

We have provided an example JS file for both iOS and Android. Examples of the promises-based wrapper can be found there.

## Development

You can setup the project locally for development and running the test suites.

### Prerequisites

You will need the following things installed on your system.

* [Git](https://git-scm.com/)
* [Node.js](https://nodejs.org/) (v24.12.0)
* [Yarn](https://yarnpkg.com/)
* [Android Studio](https://developer.android.com/studio)
* [Xcode](https://developer.apple.com/xcode/)

### Installation

Run `yarn` in the project root to install the required node dependencies.

Move into the `ios` folder and run `pod install --repo-update` to install React Native, Kiwi, and OCMock. Then open `SailthruMobileReactNative.xcworkspace` in Xcode; the native SailthruMobile SDK is resolved through Swift Package Manager for the wrapper and iOS tests. When upgrading the SDK, update the Xcode project's exact package version and resolve packages so `Package.resolved` matches `ios/.native-ios-version`. The test target checks both versions when it builds; you can also run `ruby ios/check-native-ios-version.rb` from the repo root.

Open the `android` folder in Android Studio and perform a gradle sync to install the Android dependencies.

### Testing

Run `yarn test` in the project root to run the Jest test suite.

Run `Product` -> `Test` in the Xcode toolbar to run the iOS test suite.

Run the `RNMobileSdkModuleTest` configuration in Android Studio to run the Android test suite.
