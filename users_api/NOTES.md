# NOTES

## Level 1: Postman

GET /users -> 200, application/json; charset=utf-8, list of 10 users.

GET /users/999 -> 404, body: {}

POST /users (JSON body) -> 201, body = what I sent + "id": 11 added by the server.

GET /users?id=3 -> 200, a LIST with one user (not an object).

### User (top level)
| field    | JSON type | Dart type | nullable? |
|----------|-----------|-----------|-----------|
| id       | number    | int       | no        |
| name     | string    | String    | no        |
| username | string    | String    | no        |
| email    | string    | String    | no        |
| phone    | string    | String    | no        |
| website  | string    | String?   | yes (present in all 10 users, but I treat it as optional on purpose) |
| address  | object    | Address   | no        |
| company  | object    | record ({String name, String catchPhrase}) | no |

### address
| field   | JSON type | Dart type | nullable? |
|---------|-----------|-----------|-----------|
| street  | string    | String    | no |
| suite   | string    | String    | no |
| city    | string    | String    | no |
| zipcode | string    | String    | no |
| geo     | object    | Geo       | no (nested twice: address.geo) |

### address.geo
| field | JSON type | Dart type | nullable? |
|-------|-----------|-----------|-----------|
| lat   | STRING ("-37.3159") | double (double.parse) | no |
| lng   | STRING ("81.1496")  | double (double.parse) | no |

### company
| field      | JSON type | Dart type | nullable? |
|------------|-----------|-----------|-----------|
| name       | string    | String    | no |
| catchPhrase| string    | String    | no |
| bs         | string    | (not used)| - |


# Practice 12 Notes

## Package research

1. shared_preferences:
   Publisher: flutter.dev
   Last release: 2.5.6
   Platforms: Android, iOS, Linux, macOS, web, Windows
   Pub points: 160
   Dependencies: no dependencies of note
   License: BSD-3-Clause

2. flutter_secure_storage:
   Publisher: steenbakker.dev
   Last release: 11.2.0
   Platforms: all six platforms
   Pub points: 160 
   Dependencies: no dependencies of note
   License: BSD-3-Clause

3. path_provider:
   Publisher: flutter.dev
   Last release: 2.1.6
   Platforms: all platforms except web
   Pub points: 160
   Dependencies: no dependencies of note
   License: BSD-3-Clause

4. image_picker:
   Publisher: flutter.dev
   Last release: 1.2.4
   Platforms: all six platforms
   Pub points: 160
   Dependencies: no dependencies of note
   License: Apache-2.0, BSD-3-Clause

5. permission_handler:
   Publisher: baseflow.com
   Last release: 13.0.2
   Platforms: Android, iOS, web, Windows
   Pub points: 160
   Dependencies: no dependencies of note
   License: MIT

6. url_launcher:
   Publisher: flutter.dev
   Last release: 6.3.3
   Platforms: all six platforms
   Pub points: 160 
   Dependencies: no dependencies of note
   License: BSD-3-Clause

### Versions and the lock file

- `^1.2.0` means `>=1.2.0 <2.0.0`.
   - It accepts 1.2.0, 1.2.5, 1.3.0 and 1.9.9 (new features and fixes, no breaking changes under semver).
   - It refuses 1.1.9 (older than the minimum I need) and 2.0.0 (a major version may break the API).
- `pubspec.lock` is committed for an **app** so every teammate, CI run and release build uses
  exactly the same versions (reproducible builds). A library does not commit it.
- http resolved to <version from pubspec.lock>.
- `flutter pub outdated`: <package> could be newer (<current> -> <latest>) but I did not
  upgrade because <reason: caret blocks a new major / another package's constraint / want to read the changelog first>.

### Where would `prefs.setString('token', …)` have put the token?

- In a plain, unencrypted file in the app folder: on Android the SharedPreferences XML
  (or the DataStore file for the Async API), on iOS the UserDefaults plist.
- Who can read it: a device **backup**, **root / jailbreak**, or someone with a **cable**
  and a debug build.
- Secure storage uses the iOS **Keychain** and a key in the Android **Keystore**,
  protected by the OS.

### The two platform surprises

- **iOS:** Keychain items can **survive an uninstall**, so after a reinstall the old token
  may still be there and the app starts "signed in". Fix: remember a first-run flag in
  shared_preferences (which IS wiped on uninstall) and clear the Keychain when it is missing.
- **Android:** the Keystore key can be **invalidated when the lock screen is removed or
  changed**, so the encrypted token becomes unreadable. Fix: catch the exception, clear the
  store, and sign the user out (SecureStore.readToken does this).

### Camera permission sequence

- **Android:** 1st "Don't allow" -> `denied` (I may ask again). After the 2nd "Don't allow" the
  system stops showing the dialog and the status is `permanentlyDenied` (on some versions the
  2nd No already returns it). On the 3rd tap no system dialog appears, my own dialog does.
- **iOS:** the system dialog is shown **once**. After the 1st "Don't Allow" the status is
  already `permanentlyDenied`, so **1 No**. Only Settings can change it (`openAppSettings()`).
- The fourth Photos state on iOS (after granted, denied, restricted) is **limited**
  (iOS 14+: the user shared only selected photos).

### Why no `!` after a device await

`pickImage` returns null on Cancel, `launchUrl` returns false when no app can open the link,
and `request()` returns an enum with several values I must handle. Handle the No, and the
feature keeps working without the photo.

## Practice 13

### Level 2: the arrange step I could not write
I tried the "NoConnection sets error" test against the old UsersModel that built its own
repository. The first line I could not write was the arrange step: the model created
HttpUserRepository inside itself, so there was no place to hand it a fake, and any
test would have gone to the real network.

### Level 4: why widgets and not _buildHeader() methods
A widget can be const (Flutter skips it when the parent rebuilds), has its own rebuild
scope and BuildContext, and shows up by name in DevTools.
It can also be pumped alone in a test, which a method of a bigger widget can never be.



1. **Message:** type 'double' is not a subtype of type 'String' in type cast
2. **My first frame:** #0 Geo.fromJson (user.dart:<LL>:<CC>)
3. **Path:** Geo.fromJson <- Address.fromJson <- User.fromJson <- FakeUserRepository.getAll
   <- UsersModel.load (users_model.dart:<LL>:<CC>), <asynchronous suspension>
4. **Data that went in:** field address.geo.lat of user id 1 was the number -37.3159 instead of the string "-37.3159".

**Why #0 was the right place to throw and the wrong place to fix:** the cast `as String`
is where the broken claim is made, and the message names it, so failing fast there is correct;
but Geo knows nothing about servers or about what the user should see: only the repository,
which owns the contract with the server, can turn it into a BadResponseException and let the
screen show a generic error instead of a crash.

Unhandled Exception: type 'double' is not a subtype of type 'String' in type cast   ← 1. THE MESSAGE
#0      Geo.fromJson (package:users_api/features/users/user.dart:LL:CC)             ← 2. MY FIRST FRAME (line:column)
#1      new Address.fromJson (package:users_api/features/users/user.dart:LL:CC)
#2      new User.fromJson (package:users_api/features/users/user.dart:LL:CC)
#3      FakeUserRepository.getAll.<anonymous closure> (…fake_user_repository.dart:…)
...
#N      UsersModel.load (package:users_api/features/users/users_model.dart:LL:CC)   ← 3. THE PATH reaches my model
<asynchronous suspension>



# Application Identity and Version

Application ID:
kz.yourname.users

Version:
1.0.0+1

The first part (1.0.0) represents the human-readable
application version.

The second part (1) represents the build number used
by the application store.

The version name is primarily intended for users,
while the build number is used by distribution platforms.

The build number must increase with every new upload.

## Version Test

Changed version from 1.0.0+1 to 1.0.1+2.

The About screen correctly displays:
1.0.1 (2)

## Signing Key Security

The signing key is stored outside the project directory.

The key.properties file and .jks files are ignored by Git.

The signing key is backed up at:
[Describe your backup location without revealing passwords]

### Security Risks

If someone obtains my signing key and applicationId,
they may be able to sign an application that impersonates
my application.

Google Play App Signing helps protect the app signing key.
Google manages the app signing key while the developer
uses an upload key to authenticate uploaded bundles.

### Removing Secrets from Git History

If a secret was committed accidentally, deleting the file
and adding it to .gitignore is not sufficient.

Two useful commands:

git filter-repo --path android/key.properties --invert-paths

git push --force --all


## Signing
- Key backup: <where>, not the password.
- keytool -printcert output:
- Verifies
  Verified using v1 scheme (JAR signing): false
  Verified using v2 scheme (APK Signature Scheme v2): true
  Verified using v3 scheme (APK Signature Scheme v3): false
  Verified using v3.1 scheme (APK Signature Scheme v3.1): false
  Verified using v4 scheme (APK Signature Scheme v4): false

## If I had committed the key and the applicationId
A classmate could sign an app with MY key and MY id and ship it as an "update" that devices
accept as authentic (malware under my name). Play App Signing changes this: Google holds the real
app-signing key and I keep only an upload key, which Google can reset if it leaks, so a leaked
upload key is recoverable.

## Scrubbing a file from git history (and then treat the key as compromised)
git filter-repo --path android/key.properties --path upload-keystore.jks --invert-paths
git push --force --all

## Run / build
```
flutter run                                              # defaults (local, public host)
flutter run --dart-define=USE_FAKES=true                 # no network, two fake users
flutter run --dart-define-from-file=env/local.json       # local environment
flutter build apk --release --dart-define-from-file=env/prod.json
```

## Developer host switch
- fromEnvironment is a compile-time constant baked into the binary at build time; a tester cannot change it
  without rebuilding, so a runtime choice needs runtime storage (shared_preferences).
- It must never be visible in release: a user (or attacker) could point the app, and the Authorization
  header with the token, at any server. kDebugMode is a const, so the compiler removes the code from release.

## Crash logs
Without symbols a release crash shows addresses only, such as
`#00 abs 000000752c1f5a3c virt 00000000003a2a3c _kDartIsolateSnapshotInstructions+0x...`.
With the symbols archived for that exact build:
`flutter symbolize -i crash.txt -d releases\1.0.1+2\symbols\app.android-arm64.symbols`
turns it back into file names and line numbers.

## Sizes
- app-arm64-v8a-release.apk: <N> MB
- app-debug.apk: <N> MB

