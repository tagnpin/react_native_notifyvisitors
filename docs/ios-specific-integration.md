# iOS Integration

This guide explains the iOS-specific configuration required to integrate the NVECTA React Native plugin into your React Native application.

**Official Documentation:**
https://www.nvecta.com/docs/react-native-ios-integration

---

## Overview

The iOS integration consists of the following steps:

1. Install iOS dependencies
2. Configure SDK credentials
3. Configure the AppDelegate
4. Initialize the SDK
5. Verify the integration
6. Configure Push Notifications (optional)

> **Choose one integration method**
>
> - **Version 4.9.0 and later:** [Simplified Integration](#option-1-simplified-integration-recommended) is recommended for new integrations. The SDK handles lifecycle and deep-link callbacks automatically.
> - **All versions:** [Manual Integration](#option-2-manual-integration) uses `nvInitialize()` and requires you to forward callbacks. Existing apps can keep this setup when upgrading.

---

## Prerequisites

Before proceeding, ensure that:

- React Native is installed and configured.
- Xcode is installed.
- Your app uses CocoaPods or React Native Swift Package Manager (SwiftPM).
- The NotifyVisitors React Native plugin has been installed in your React Native app.
- You have your **Brand ID** and **Secret Key** from the NVECTA Dashboard.

---

## 1. Install iOS Dependencies

Choose the dependency manager your React Native app uses. Both initialization methods work with CocoaPods. Starting with version 4.9.1, both also work with the SwiftPM options below.

### CocoaPods

Existing apps can keep their `Podfile` unchanged. For upgrading to `react_native_notifyvisitors` plugin version `4.9.1` or later, CocoaPods installs the React Native bridges.

From the root directory of your `React Native application` project, install the iOS dependencies by running:

```bash
npx pod-install ios
```

### React Native SwiftPM

For apps already using [React Native SwiftPM](https://reactnative.dev/blog/2026/12/09/react-native-0.89#swift-package-manager-default-for-new-projects), run this command from the app's `ios` directory after installing the npm package.

```bash
npx react-native spm update
```

The plugin's `Package.swift` uses React Native's generated `xcframeworks` package. React Native autolinks `RNNotifyvisitors`. This path requires Xcode 26 or later with Swift tools 6.2. It needs no Podfile flag or manual SDK installation.

### CocoaPods bridge with SwiftPM SDKs (optional)

Starting with plugin 4.9.1 plugin can supply native dependency using Swift Package Manager. CocoaPods still installs the React Native bridge. Use Xcode 26 or later with Swift tools 6.2 and a React Native version with the `spm_dependency` helper.

1. In `ios/Podfile`, add this line above the first app target, before `use_native_modules!`. Keep the existing `react_native_post_install` call.

   ```ruby
   ENV['NOTIFYVISITORS_USE_SPM'] = '1'
   ```

2. Remove any explicit `pod 'notifyvisitors'` and `pod 'notifyvisitorsNudges'` entries from the main app target. Run `npx pod-install ios` from the app root.
3. Open the app's `.xcworkspace`. In **File → Add Package Dependencies**, select the **app project** and use `https://github.com/tagnpin/nvecta-ios-sdk.git` with **Exact Version** `1.0.9`. If the app project already references this package, reuse it at that version.
4. Assign **notifyvisitors** and **notifyvisitorsNudges** to each main app target using the plugin. The Podfile flag lets the bridge compile. The app target needs both products so Xcode embeds the dynamic frameworks at launch. Leave `NVECTASDK` unselected because it also includes `notifyvisitors`. Keep the notification service extension configuration separate.
5. Build the app and check that its `.app/Frameworks` folder contains `notifyvisitors.framework` and `notifyvisitorsNudges.framework`. Keep your existing AppDelegate imports, SDK initialization and JavaScript calls.

To return to CocoaPods, remove the Swift package products from the app target, remove the Podfile flag and rerun `npx pod-install ios`. Keep any package products used by other targets.

---

## 2. Configure SDK Credentials

For React Native SwiftPM, open the app's Xcode project. For CocoaPods, open the workspace.

```text
ios/<YourReactNativeAppName>.xcworkspace
```

### Push Category (Required)

Both **Simplified Integration** and **Manual Integration** require this entry in the top-level `<dict>` of the main app's `Info.plist`.

```xml
<key>nvPushCategory</key>
<string>nvpush</string>
```

### Simplified Integration (4.9.0 and later)

Pass your Brand ID and Secret Key to `NVConfiguration` when you [register the SDK](#option-1-simplified-integration-recommended). You do not need to add `nvBrandID` or `nvSecretKey` to `Info.plist` for SDK initialization.

### Manual Integration (all versions)

`RNNotifyvisitors.nvInitialize()` reads your credentials from the main app's **Info.plist**. Add the following keys.

```xml
<key>nvBrandID</key>
<integer>YOUR_BRAND_ID</integer>

<key>nvSecretKey</key>
<string>YOUR_SECRET_KEY</string>
```

### Manual Integration Credentials

| Key              | Type   | Description                                                  |
| ---------------- | ------ | ------------------------------------------------------------ |
| `nvBrandID`      | Number | Your NotifyVisitors Brand ID                                 |
| `nvSecretKey`    | String | Your NotifyVisitors Secret Key                               |

> **Tip**
>
> You can edit `Info.plist` either as a **Property List** or as **Source Code**. Both approaches produce the same result.

> **Important**
>
> Replace the sample values above with your actual Brand ID and Secret Key available from the NVECTA Dashboard.

## 🔑 Where can I find my `BrandID` and `Encryption Key`?

Use your numeric Brand ID and Encryption Key as the `brandID` and `secretKey` in `NVConfiguration`, or as `nvBrandID` and `nvSecretKey` in `Info.plist` for Manual Integration.

You can obtain these credentials in one of the following ways:

- Retrieve them yourself from the **NVECTA Dashboard**.

**📍 NVECTA Dashboard**  
https://console.notifyvisitors.com/brand/admin/integration_javaScriptCode?active_tab=direct_integration

**📖 Detailed Guide**  
https://support.nvecta.com/support/solutions/articles/84000395836-how-to-get-brand-id-encryption-key-and-api-keys-in-nvecta

---

## 3. Configure AppDelegate

The SDK uses iOS application lifecycle callbacks to support:

- Session tracking
- Analytics
- Deep-link handling
- SDK lifecycle management

### Import the SDK

For React Native SwiftPM, add `import RNNotifyvisitors` to a Swift AppDelegate or `@import RNNotifyvisitors;` to an Objective-C AppDelegate. Continue with **AppDelegate Integration** below.

For either CocoaPods setup, use the following instructions.

### Swift

If your Swift `AppDelegate` cannot access `RNNotifyvisitors`, add the following import to your existing **Objective-C Bridging Header** or create one:

```objc
#import "RNNotifyvisitors.h"
```

Name the bridging header using:

```text
YOUR_PROJECT_NAME-Bridging-Header.h
```

Example:

```text
AwesomeProject-Bridging-Header.h
```

Configure the path under:

**Target → Build Settings → Swift Compiler - General → Objective-C Bridging Header**

Example:

```text
AwesomeProject/AwesomeProject-Bridging-Header.h
```

> **Note**
>
> A bridging header is only required if your Swift project cannot directly access the Objective-C plugin APIs.

<details>
<summary>Objective-C</summary>

Import the SDK header in `AppDelegate.m`:

```objc
#import "RNNotifyvisitors.h"
```

</details>

### AppDelegate Integration

Initialize the SDK once in `application(_:didFinishLaunchingWithOptions:)`. Keep your existing React Native startup code and use only one of the following options.

### Option 1: Simplified Integration (Recommended)

**Requires `react-native-notifyvisitors` 4.9.0 or later.**

Create an `NVConfiguration` and pass it to `RNNotifyvisitors`. Replace `1234` and `YOUR_SECRET_KEY` with your NVECTA credentials.

#### Swift

In `AppDelegate.swift`, insert this code after `factory.startReactNative(...)` and before `return true`. If your AppDelegate returns the result of `super.application(...)`, insert it before that return instead.

```swift
let config = NVConfiguration()
config.brandID = 1234
config.secretKey = "YOUR_SECRET_KEY"
#if DEBUG
config.appMode = "debug"
#else
config.appMode = "live"
#endif

RNNotifyvisitors.nvRegister(withConfiguration: config)
```

<details>
<summary>Objective-C</summary>

In `AppDelegate.m` or `AppDelegate.mm`, insert this code inside `application:didFinishLaunchingWithOptions:` before returning from the method. Keep your React Native module name, initial properties and call to `super` unchanged.

```objective-c
NVConfiguration *config = [[NVConfiguration alloc] init];
config.brandID = 1234;
config.secretKey = @"YOUR_SECRET_KEY";
#if DEBUG
config.appMode = @"debug";
#else
config.appMode = @"live";
#endif

[RNNotifyvisitors nvRegisterWithConfiguration:config];
```

</details>

#### Configuration Properties

| Property    | Description                                                 |
| ----------- | ----------------------------------------------------------- |
| `brandID`   | Your NVECTA Brand ID, a positive integer.                   |
| `secretKey` | Your non-empty NVECTA Encryption Key.                       |
| `appMode`   | Use `debug` for Debug builds and `live` for Release builds. |

> **Upgrading from Manual Integration**
>
> Replace `nvInitialize()` with the registration code above. Remove only the manual calls that forward lifecycle, deep-link and notification callbacks to NVECTA. Keep any handling your app, React Native or other SDKs need.
>
> If you use push notifications, keep [push registration](./ios-push-integration.md#21-register-for-push-notifications) after SDK initialization. The SDK handles APNs and notification delegate forwarding automatically.

Continue to [Verify the Integration](#4-verify-the-integration).

### Option 2: Manual Integration

Use the credentials in `Info.plist` and forward the following callbacks from your `AppDelegate`. Keep your project's existing React Native startup code, module name and bundle URL configuration.

#### Swift

```swift
import UIKit
import React
import React_RCTAppDelegate
import ReactAppDependencyProvider
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
  var window: UIWindow?

  var reactNativeDelegate: ReactNativeDelegate?
  var reactNativeFactory: RCTReactNativeFactory?

  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
  ) -> Bool {
    let delegate = ReactNativeDelegate()
    let factory = RCTReactNativeFactory(delegate: delegate)
    delegate.dependencyProvider = RCTAppDependencyProvider()

    reactNativeDelegate = delegate
    reactNativeFactory = factory

    window = UIWindow(frame: UIScreen.main.bounds)

    factory.startReactNative(
      withModuleName: "AwesomeProject",
      in: window,
      launchOptions: launchOptions
    )

    RNNotifyvisitors.nvInitialize()

    return true
  }

  func applicationDidEnterBackground(_ application: UIApplication) {
    RNNotifyvisitors.applicationDidEnterBackground(application)
  }
  func applicationDidBecomeActive(_ application: UIApplication) {
    RNNotifyvisitors.applicationDidBecomeActive(application)
  }
  func applicationWillEnterForeground(_ application: UIApplication) {
    RNNotifyvisitors.applicationWillEnterForeground(application)
  }

  func applicationWillTerminate(_ application: UIApplication) {
    RNNotifyvisitors.applicationWillTerminate()
  }

  func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
    RNNotifyvisitors.openUrl(with: app, url: url)

    return true
  }

}
```

<details>
<summary>Objective-C</summary>

```objective-c
#import "AppDelegate.h"
#import "RNNotifyvisitors.h"

#import <React/RCTBundleURLProvider.h>

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.moduleName = @"AwesomeProject";
    self.initialProps = @{};

    [RNNotifyvisitors nvInitialize];

    return [super application:application didFinishLaunchingWithOptions:launchOptions];
}

- (void)applicationDidEnterBackground:(UIApplication *)application {
  [RNNotifyvisitors applicationDidEnterBackground: application];
}

- (void)applicationWillEnterForeground:(UIApplication *)application {
  [RNNotifyvisitors applicationWillEnterForeground: application];
}
- (void)applicationDidBecomeActive:(UIApplication *)application {
  [RNNotifyvisitors applicationDidBecomeActive: application];
}

- (void)applicationWillTerminate:(UIApplication *)application {
  [RNNotifyvisitors applicationWillTerminate];
}

-(BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
  [RNNotifyvisitors openUrlWithApplication:app url: url];
  return  YES;
}

@end
```

</details>

#### Lifecycle Methods

| Method                             | Description                                                          |
| ---------------------------------- | -------------------------------------------------------------------- |
| `nvInitialize()`                   | Initializes the SDK.                                                 |
| `applicationDidEnterBackground()`  | Notifies the SDK when the application enters the background.         |
| `applicationWillEnterForeground()` | Notifies the SDK when the application returns to the foreground.     |
| `applicationDidBecomeActive()`     | Starts or resumes SDK session tracking.                              |
| `applicationWillTerminate()`       | Allows the SDK to perform cleanup before the application terminates. |
| `openUrl()`                        | Handles custom URL schemes and deep links.                           |

> **Note**
>
> Manual Integration requires these callbacks for analytics, session tracking and deep-link processing. Simplified Integration handles them automatically.

---

## 4. Verify the Integration

After completing the integration, verify the `NVECTA SDK` initialization from Xcode console logs. Build and run your iOS app from Xcode and check the logs in Xcode console.

Filter logs using our SDK tag:

```text
[NVECTA]
```

Example successful initialization logs:

```text
[NVECTA]-[INFO]: You are in debug mode
[NVECTA]-[INFO]: BrandID >>>>======>>>>> 123XX
[NVECTA]-[INFO]: Inside, write inAppBanner/Survey settings data finished.
```

> **Note:**
> If you do not see any logs with the `[NVECTA]` tag, you may be using an older version of the SDK. In that case, replace `NVECTA` with `notifyvisitors` when filtering the logs to view the same SDK logs under the `[notifyvisitors]` tag.

## Recommended Checks

Verify the following after app launch:

- The application builds successfully.
- The SDK initializes without errors.
- Initialization logs appear in the Xcode console.
- Your actual `BrandID` printed in logs successfully
- No runtime exceptions are reported.

If the SDK does not initialize correctly:

1. Check that `didFinishLaunchingWithOptions` calls exactly one initialization method.
2. For **Simplified Integration**, check the Brand ID, Secret Key and app mode passed to `nvRegister(withConfiguration:)`. For **Manual Integration**, check the `Info.plist` values, the call to `nvInitialize()` and the forwarded callbacks.
3. Start Metro and run the iOS app in separate terminals from the app root.

```bash
npm start
npm run ios
```

4. Follow [Step 1](#1-install-ios-dependencies) to refresh dependencies for your chosen setup. For either SwiftPM option, verify that Xcode resolves `nvecta-ios-sdk` and embeds both SDK frameworks in the main app.

5. Clean and rebuild the project in Xcode.

---

## 🔐 Mobile Measurement Partner (MMP) – IDFA Support

For IDFA-based attribution with NVECTA as your Mobile Measurement Partner (MMP), install the optional `react_native_nvecta_ads_tracker` package with `npm install react_native_nvecta_ads_tracker`. Follow the package guide to configure App Tracking Transparency (ATT) and IDFA. [React native ads tracker integration guide](https://github.com/tagnpin/react_native_nvecta_ads_tracker#readme)

---

## Next Steps

Once the SDK has been successfully integrated, you can continue with:

- [🎯 Tracking Screens](/docs/screen-tracking.md)
- [🔔 Push Notifications (iOS Specific)](/docs/ios-push-integration.md)
- [🎯 Tracking Events](/docs/event-tracking-integration.md)
- [👤 Tracking Users](/docs/user-tracking-integration.md)
- [💬 In-App Notifications](/docs/inapp-integration.md)
- [📥 Notification Center](/docs/notification-center-integration.md)

Refer to the official documentation for detailed implementation guides.

---

# Support

If you encounter any issues during integration:

- Contact the NVECTA Support Team.
- Raise a support request directly from the NVECTA Dashboard.
