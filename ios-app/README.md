# Seal Miriel 繁中 iOS App

A full-screen WKWebView shell for Seal Miriel with an early-injected Traditional Chinese runtime bootstrap.

## Build

GitHub Actions builds an **unsigned IPA** on a macOS runner. No Mac or paid Apple Developer account is required to build.

1. Open the repository's **Actions** tab.
2. Select **Build iOS IPA**.
3. Choose **Run workflow**.
4. When complete, download the `SealMirielZH-unsigned-IPA` artifact and extract the IPA.

## Install on iPhone

Use AltServer/AltStore or Sideloadly on Windows to sign the unsigned IPA with your own Apple ID. Free Apple ID sideloads typically expire after 7 days and need refreshing. Never put your Apple ID password or verification code into GitHub Actions or repository files.

## Notes

- The app uses WKWebView's default persistent website data store for cookies and web cache.
- The app has its own WebKit storage; it cannot import Safari Home Screen app cache. The game may need to download resources once again.
- The runtime is fetched from the project's jsDelivr URL at page startup. Internet access is required.
- This is an initial test build. Runtime injection timing and actual in-game translation must be verified on device.
