# OpenDoc - iOS and Mac App

To build the iOS and Mac versions of OpenDoc:

1.  **Requirement**: You need a macOS computer with Xcode installed.
2.  **Source Code**: The full source code is in the root of this repository.
3.  **Instructions**:
    *   Copy this entire repository to your Mac.
    *   Open terminal in the project folder.
    *   Run `flutter pub get`.
    *   Run `cd ios && pod install && cd ..`.
    *   **iOS**: Run `flutter build ios --release`.
    *   **macOS**: Run `flutter build macos --release`.

Note: We cannot provide pre-built `.ipa` or `.app` files from a Windows environment.
