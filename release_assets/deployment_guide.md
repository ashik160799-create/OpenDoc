# OpenDoc Deployment Guide

This guide covers how to deploy the **OpenDoc** application for Android, Web, iOS, and macOS.

## 1. Android Deployment (Play Store)

**Status**: ✅ Built on Windows
**File Location**: `build/app/outputs/bundle/release/app-release.aab`

**Steps:**
1.  **Google Play Console**: Log in to [play.google.com/console](https://play.google.com/console).
2.  **Create App**: Click **Create App** > Enter "OpenDoc" as the name.
3.  **Store Listing**:
    *   Copy content from `release_assets/descriptions.txt`.
    *   Upload the icon from `assets/logo.png`.
    *   Upload screenshots (capture them from the app first using `release_assets/screenshot_plan.md`).
4.  **Privacy Policy**: Use the content from `release_assets/privacy_policy.txt`. Host it (e.g., on GitHub Pages) and paste the URL.
5.  **Internal Testing First**:
    *   Go to **Testing** > **Internal testing**.
    *   Create a release and upload the AAB.
    *   Add testers (email addresses).
    *   Verify on device.
    *   **Promote to Production** when stable.
6.  **Upload Bundle**: Go to **Production** > **Create New Release**.
    *   Upload the `app-release.aab` file.
    *   Review release notes.
7.  **Review**: Submit for review.

---

## 2. Web Deployment

**Status**: ⏳ Building (Check `build/web`)
**File Location**: `build/web/` (contains `index.html`, `main.dart.js`, etc.)

**Hosting Options:**

### Option A: Firebase Hosting (Recommended)
1.  Install tools: `npm install -g firebase-tools`
2.  Login: `firebase login`
3.  Init: `firebase init` (Select Hosting, choose `build/web` as public directory, configure as single-page app: Yes).
4.  Deploy: `firebase deploy`

### Option B: GitHub Pages
1.  Create a repo named `username.github.io` or `opendoc-web`.
2.  Push contents of `build/web` to the `gh-pages` branch.
3.  Note: You might need to change `<base href="/">` in `index.html` to `/<repo-name>/` if using a project page.

### Option C: Netlify / Vercel
1.  Drag and drop the `build/web` folder into their dashboard.

---

## 3. iOS & macOS Deployment

**Status**: ⚠️ Requires Mac Environment
**Note**: Since we are currently in a Windows environment, we cannot compile the final binaries (`.ipa` or `.app`) for Apple platforms. However, the project is **fully configured**.

**Steps to Build on Mac:**
1.  **Transfer Source**: Copy the entire `c:\play\All Document Viewer App` folder to a Mac.
2.  **Setup**:
    ```bash
    flutter pub get
    cd ios
    pod install
    cd ..
    ```
3.  **Build iOS**:
    ```bash
    flutter build ios --release --no-codesign
    ```
    *   Open `ios/Runner.xcworkspace` in Xcode.
    *   Select your Development Team in Signing & Capabilities.
    *   **Product** > **Archive** > **Distribute App**.

4.  **Build macOS**:
    ```bash
    flutter build macos --release
    ```
    *   Open `macos/Runner.xcworkspace` in Xcode.
    *   Enable "App Sandbox" if distributing to App Store.
    *   **Product** > **Archive**.

---

## 4. Release Assets Checklist

All necessary assets are located in the `release_assets` folder:

*   [ ] `descriptions.txt`: Title, Short & Full Descriptions.
*   [ ] `privacy_policy.txt`: Text for your policy page.
*   [ ] `screenshot_plan.md`: Guide for capturing store screenshots.
*   [ ] `release_notes.md`: Changelog for this release.

## 5. Future Roadmap (Post-Launch)
*   [ ] **Dark Mode**: Add theme toggle.
*   [ ] **File Search**: Implement global search.
*   [ ] **Favorites**: Bookmark important files.
*   [ ] **Share**: Add native share sheet.
*   [ ] **Monetization**: Add AdMob banner (optional).

