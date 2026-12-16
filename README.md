# mydoctor

A new Flutter project.

## Android release signing

Release APKs must be signed with the same keystore as the app already installed on the device. Create `android/key.properties` locally with the existing release keystore details; do not commit this file or the keystore:

```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=YOUR_KEY_ALIAS
storeFile=C:/path/to/the/existing-release-key.jks
```

Then build with `flutter build apk --release`. The build fails if release signing is missing or the keystore path does not exist.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
