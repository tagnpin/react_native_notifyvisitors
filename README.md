![NVECTA logo; Formerly NotifyVisitors](https://i.ibb.co/MybKMHDm/NVECTA-000.jpg)

# NVECTA ReactNative SDK

[![npm version](https://img.shields.io/npm/v/react-native-notifyvisitors?logo=npm)](https://www.npmjs.com/package/react-native-notifyvisitors) ![Formerly](https://img.shields.io/badge/Formerly-NotifyVisitors-blue)

<br>

## 🚀 Quick Introduction

The NVECTA ReactNative SDK helps you integrate powerful customer engagement and analytics features into your ReactNative mobile applications. With NVECTA, you can track user activity, send personalized notifications, and improve user engagement through real-time insights and communication tools.

**The NVECTA React Native plugin is built without relying on any additional React Native framework**, giving you a lightweight and flexible integration that works directly with React Native applications.

To learn more, visit our [website](https://www.nvecta.com/) and explore the [documentation](https://www.nvecta.com/docs/react-native-plugin-installation) for installation and setup guidance.

Ready to get started? [Sign up here](https://console.notifyvisitors.com/console/account/login) to create your account.

<br>

## 📦 Integrate NVECTA into Your ReactNative App

#### Step1- To integrate the NVECTA ReactNative SDK into your ReactNative application, run the following command in your terminal:

**Bash** 

```bash
npm install react-native-notifyvisitors
```

#### Step2- To access NVECTA plugin methods, import the following package into your JavaScript or TypeScript file:

**JavaScript**

```javascript
import Notifyvisitors from 'react-native-notifyvisitors';
```

**TypeScript**

```typescript
import Notifyvisitors from 'react-native-notifyvisitors';
```

<br>

## ⚙️ Configurations

### 📱 Android Setup

For Android-specific integration steps, please refer to our technical [Android](/docs/android-specific-integration.md) documentation.

### 🍎 iOS Setup

Starting with `react-native-notifyvisitors` 4.9.0, you can use **Simplified Integration** on iOS. Existing apps can continue using **Manual Integration**. The [iOS setup guide](/docs/ios-specific-integration.md) covers both methods, CocoaPods, and the SwiftPM options available from 4.9.1.

<br>

## 📊 SDK Features & Guides

Explore the following guides to learn how to use key NVECTA SDK features in your ReactNative application.

### 🎯 Tracking Screens

Track user screen interactions to better understand user app behavior and engagement within your application.

➡️ [View Screen Tracking Documentation](/docs/screen-tracking.md)

### 🔔 Push Notifications

Configure and send push notifications to re-engage users with real-time updates and personalized communication.

**!IMPORTANT**

> ![iOS](https://img.shields.io/badge/iOS-Specific-blue)
> Rich push notifications on iOS require proper Notification Service Extension configuration. Please refer to the [iOS technical](/docs/ios-push-integration.md) documentation to complete the setup correctly.
>
> ![Android](https://img.shields.io/badge/Android-Specific-green)
> To receive push notifications on Android 12+ devices, you must configure the runtime push notification permission prompt in your application. Please refer to the [Android technical](/docs/android-push-integration.md) documentation to complete the setup correctly.

### 🎯 Tracking Events

Track user interactions and custom events to better understand user behavior and engagement within your application.

➡️ [View Event Tracking Documentation](/docs/event-tracking-integration.md)

### 👤 Tracking Users

Identify users, manage user profiles, and associate user activity for personalized engagement and analytics.

➡️ [View User Tracking Documentation](/docs/user-tracking-integration.md)

### 💬 In-App Notifications

Display targeted in-app messages and campaigns to engage users while they are actively using the application.

➡️ [View In-App Notification Documentation](/docs/inapp-integration.md)

### 📥 Notification Center

Manage and display user notifications within a centralized in-app notification center experience.

➡️ [View Notification Center Documentation](/docs/notification-center-integration.md)

<br>

## 🎯 Sample Integration

The [demo application](/docs/running-sample-app-in-local.md) provides a practical implementation example to help you quickly integrate and test the NVECTA ReactNative SDK.

<br>

## 🆕 Changelog

Refer to the NVECTA ReactNative SDK [Change Log](CHANGELOG.md).

<br>

## ❓Questions

Need help? Contact the NVECTA support team directly from the NVECTA Dashboard for assistance with integration, configuration, or troubleshooting.
