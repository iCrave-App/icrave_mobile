# Releasing iCrave (Android + iOS)

How to ship a new build to Google Play and the App Store. Use a Mac, because the iOS steps need Xcode.

- App ID / Bundle ID: `com.Icrave.icraveMobile`
- Flutter version: **3.41.4**, pinned in `.fvmrc`. Always run Flutter through `fvm`.
- Apple team: `D55C5XUAAJ` (automatic signing)

---

## 0. One-time setup

### Access you need
- **Google Play Console**: an invite to the iCrave app with permission to create and roll out releases.
- **App Store Connect / Apple Developer**: an invite to team `D55C5XUAAJ` with at least the *App Manager* role.
- **GitHub**: push access to `iCrave-App/icrave_mobile`.

### Tools
```bash
# Xcode (App Store) and its command-line tools
xcode-select --install

# CocoaPods
brew install cocoapods

# Java 17 (for the Android build)
brew install openjdk@17

# Android Studio, then from its SDK Manager install the Android SDK
# and the command-line tools. Accept the licences:
flutter doctor --android-licenses

# FVM, plus the project's Flutter version
dart pub global activate fvm
cd icrave_mobile
fvm install          # reads .fvmrc → 3.41.4
fvm flutter doctor   # everything except "Chrome"/"VS" should be green
```

### Signing in Xcode
Open Xcode, go to **Settings → Accounts**, and add the Apple ID that was invited to the team. Signing is set to *Automatic*, so Xcode creates the certificates and profiles for you.

Android signing needs nothing extra. `android/key.properties` and `android/app/icrave-release-key.jks` are in the repo, and Gradle picks them up automatically. **Never change or regenerate that keystore.** Play rejects any build signed with a different key.

---

## 1. Prepare the release (both platforms)

```bash
git checkout dev
git pull origin dev
git checkout -b release/<version>        # e.g. release/1.0.1-22
```

Bump the version in `pubspec.yaml`:

```yaml
version: 1.0.1+22
#        │     └─ build number: MUST go up by at least 1 for every upload, on both stores
#        └─ version name users see; bump it when releasing new features
```

Play and App Store Connect both reject a build number they have already seen. Use the same number for Android and iOS so they stay in sync.

Then clean and fetch packages:

```bash
fvm flutter clean
fvm flutter pub get
fvm flutter analyze      # must show 0 errors before you build
```

---

## 2. Android → Google Play

### Build the bundle
```bash
fvm flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`

(Play needs the `.aab`. An APK from `fvm flutter build apk --release` is only for sending a test build to someone directly.)

### Upload
1. Go to [play.google.com/console](https://play.google.com/console) and open **iCrave**.
2. In the left menu, go to **Test and release**. Choose the track:
   - **Internal testing** to check the build on our own phones first (recommended), or
   - **Production** to release to the public.
3. Click **Create new release**.
4. Under **App bundles**, upload `app-release.aab`.
5. Fill in **Release name** (it fills in automatically from the version) and **Release notes**.
6. Click **Next**, fix anything flagged in red, then **Save and publish** or **Start rollout**.
7. For production, Google reviews the build. That usually takes a few hours and can take up to a few days.

To promote a tested internal build to production, open the internal release and choose **Promote release → Production**. You don't need to upload again.

---

## 3. iOS → App Store

### Build and sync the iOS project
```bash
fvm flutter build ios --release --no-codesign
cd ios
pod install
cd ..
```
This writes the version from `pubspec.yaml` into the iOS project and installs the pods.

If `pod install` complains, run `cd ios && pod repo update && pod install`.

### Archive in Xcode
```bash
open ios/Runner.xcworkspace        # the .xcworkspace, NOT the .xcodeproj
```
1. In the top bar, set the run destination to **Any iOS Device (arm64)**, not a simulator.
2. Select **Runner** in the project navigator, open **Signing & Capabilities**, and check:
   - Team = iCrave (`D55C5XUAAJ`)
   - "Automatically manage signing" is ticked and shows no red errors
3. Under the **General** tab, confirm that Version and Build match `pubspec.yaml`.
4. Go to **Product → Archive** and wait a few minutes.
5. The **Organizer** window opens. Select the new archive and click **Distribute App**.
6. Choose **App Store Connect**, then **Upload**. Keep the default options and click **Next** through to **Upload**.

### Submit in App Store Connect
1. Go to [appstoreconnect.apple.com](https://appstoreconnect.apple.com), then **Apps → iCrave**.
2. Open the **TestFlight** tab. The build appears after Apple finishes processing it (about 5–30 minutes; you also get an email).
   - If it asks about **Export Compliance**, answer it. We use only standard HTTPS encryption, so the answer is "None of the algorithms mentioned above".
   - Internal testers can install it from TestFlight straight away.
3. To release it publicly, open the **App Store** tab and click **+** next to *iOS App* to create a new version, using the same version name as in `pubspec.yaml`.
4. Fill in **What's New in This Version**.
5. Under **Build**, click **+** and pick the build you just uploaded.
6. Click **Add for Review**, then **Submit to App Review**. Review usually takes about 24 hours.

---

## 4. After you ship

```bash
git add pubspec.yaml ios/ pubspec.lock
git commit -m "chore: release 1.0.1+22"
git push -u origin release/1.0.1-22
```
Open a PR from the release branch into `dev`, so the version bump isn't lost and the next person continues from the right build number.

---

## Quick reference

| Step | Command / place |
|---|---|
| Fetch packages | `fvm flutter clean && fvm flutter pub get` |
| Check for errors | `fvm flutter analyze` |
| Android bundle | `fvm flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab` |
| Android upload | Play Console → Test and release → Create new release |
| iOS prep | `fvm flutter build ios --release --no-codesign && cd ios && pod install` |
| iOS archive | `open ios/Runner.xcworkspace` → Any iOS Device → Product → Archive → Distribute App |
| iOS submit | App Store Connect → App Store tab → new version → pick build → Submit |

## Common problems

- **"Version code 21 has already been used"** (Play) or **"The bundle version must be higher"** (Apple): bump the `+N` in `pubspec.yaml` and rebuild.
- **Android build fails on the Java version**: make sure Java 17 is active (`java -version`). Don't add `org.gradle.java.home` to `android/gradle.properties`, because it breaks on everyone else's machine.
- **Xcode "No signing certificate" / "No profiles"**: your Apple ID isn't on team `D55C5XUAAJ` yet, or you haven't added it under Xcode → Settings → Accounts.
- **"Module not found" in Xcode**: you opened `Runner.xcodeproj` instead of `Runner.xcworkspace`, or you need to run `pod install`.
- **`java.util.zip.ZipException: zip END header not found`** (fails in under a second): an earlier Gradle download was cut off. Delete it and build again: `rm -rf ~/.gradle/wrapper/dists/gradle-8.8-bin`
- **Build sits at "Running Gradle task 'bundleRelease'..." for 15+ minutes**: another build (a second terminal, or Android Studio) is probably holding the lock. Stop everything with `cd android && ./gradlew --stop`, close the other build, and run only one. A normal first release build takes about 10 minutes.
- **Wrong Flutter version errors**: you ran `flutter` instead of `fvm flutter`.
