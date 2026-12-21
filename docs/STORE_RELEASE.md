# De9de9 Charge: publishing on Google Play and the App Store

Everything needed to publish **De9de9 Charge** (the app of De9de9's field sales
agents) in the **Google Play Console** and **App Store Connect**: what the app
is, how to distribute it, how to build and upload it, the texts to paste, the
privacy forms, and what is still missing.

Items marked **⬜ TODO** need an answer or an action from the team before the
first submission.

---

## 1. The app at a glance

| | |
|---|---|
| **Name** | De9de9 Charge |
| **What it is** | The app of De9de9's commercial agents ("commerciaux"). An agent signs in, scans the QR code a professional shows in the De9de9 app, and sells coins or a subscription plan for cash. The sale is applied at once; the professional gets a notification and a receipt. |
| **Who uses it** | Only De9de9 sales agents, with accounts created by a De9de9 admin. There is **no sign-up** in the app. |
| **Android package (application ID)** | `dz.avalonlabs.de9de9_charge` |
| **iOS bundle ID** | `dz.avalonlabs.de9de9Charge` (iOS does not allow `_` in bundle IDs) |
| **Version** | `1.0.0`, build `1` (set in `pubspec.yaml`: `version: 1.0.0+1`) |
| **Minimum OS** | Android 7.0 (API 24), target API 36 · iOS 15.0 |
| **Devices** | Phones, portrait only. iOS: iPhone only (iPads run it in iPhone mode). |
| **Language** | French (all screens) |
| **Category** | Business |
| **Price** | Free. No ads, no in-app purchases. |
| **Server** | `https://de9de9.dz:8443` (production, set in `.env`) |
| **Countries** | Algeria |

---

## 2. Choose how to distribute it (decide first)

The app is useless without an account created by De9de9, and it is meant for a
limited group of people (the agents). The stores treat that kind of app in
specific ways.

### Google Play

| Option | For | Review | Notes |
|---|---|---|---|
| **Internal testing** | Pilot, up to 100 testers (by e-mail list) | None, available in minutes | Best to start. Testers install from a Play link. |
| **Closed testing** | All agents (e-mail lists or Google Groups) | Yes (short) | Recommended for the real roll-out. Agents get automatic updates. |
| **Production** | Anyone can find and install it | Full review | Possible: the app is sign-in only. **If the developer account is a personal account created after Nov. 2023, Google requires a closed test with at least 12 testers for 14 days before production.** Organization accounts are exempt. |

**Recommendation:** internal testing for the pilot, then closed testing for all
agents. Production is optional.

### Apple

| Option | For | Review | Notes |
|---|---|---|---|
| **TestFlight: internal testers** | Up to 100 people who are members of the App Store Connect team | None | Builds expire after **90 days**. |
| **TestFlight: external testers** | Up to 10,000 people by e-mail or public link | Beta review (short) | Builds expire after **90 days**: a new build must be uploaded at least every 3 months. |
| **Unlisted app distribution** | A limited audience (partners, franchisees, field agents), on the App Store but not searchable: only people with the link find it | Full App Review + a request form to Apple | **Recommended for long-term use**: agents are external sellers, not employees. |
| **Custom app (Apple Business Manager)** | Organizations enrolled in Apple Business Manager | Full App Review | Only if the agents' phones are managed by an organization. |
| **Public App Store** | Everyone | Full App Review | Apple usually rejects apps reserved for a company's own staff or partners. Not recommended. |

**Recommendation:** TestFlight for the pilot, then **Unlisted app
distribution** (request it from App Store Connect → the app → *Unlisted App
Distribution request*).

---

## 3. Status before the first upload

| | Item | Status |
|---|---|---|
| ✅ | App name, application ID, bundle ID | Done |
| ✅ | App icon (Android adaptive + legacy, iOS all sizes, no transparency) | Done (`assets/branding/`) |
| ✅ | Splash screen (Android 12+ and older, iOS) | Done |
| ✅ | Release signing for Android (upload key) | Done: see §4.1. **Back the key up.** |
| ✅ | Android backup and device transfer turned off | Done (`allowBackup="false"` + data extraction rules) |
| ✅ | iOS privacy manifest (`ios/Runner/PrivacyInfo.xcprivacy`) | Done, in the Runner target |
| ✅ | Permission texts (camera, location, photos) | Done (French) |
| ✅ | Production server, logs off in release | Done |
| ✅ | Release build verified: signed with the upload key, Gradle/AGP/Kotlin version warnings gone | Done (`flutter build apk --release`) |
| ⬜ Known | One build warning remains: `package_info_plus` applies the old Kotlin plugin. Harmless today; a future Flutter version will refuse it. Fix: upgrade `geolocator` → `package_info_plus` 10 → `flutter_secure_storage` 10, and move to built-in Kotlin (test that signed-in sessions survive the storage upgrade). | Before the next Flutter upgrade |
| ⬜ TODO | **Privacy policy URL** (required by both stores) | See §8 |
| ⬜ TODO | **Support e-mail and support URL** | Needed for both listings |
| ⬜ TODO | **Reviewer account + test professional QR code** | See §9: without it, both reviews fail |
| ✅ | **iPhone only** (`TARGETED_DEVICE_FAMILY = 1`): no iPad screenshots needed; iPads still run the app in iPhone mode | Done |
| ✅ | **Export compliance**: `ITSAppUsesNonExemptEncryption = NO` in `ios/Runner/Info.plist` (standard HTTPS only), so App Store Connect stops asking on every upload | Done |
| ⬜ TODO | **Store graphics** (§7) | To produce |
| ⬜ TODO | **Crash reporting** (Firebase Crashlytics): strongly recommended before all agents get the app. If added, the privacy forms in §6 must be updated ("crash logs / diagnostics"). | Recommended |
| ⬜ TODO | The **pro app's "Mon QR code" screen** (De9de9 app) must be published at the same time, or professionals have no QR code to show | Other app |

---

## 4. Build and upload

### 4.1 Android signing (already set up)

* Upload keystore: `android/de9de9-charge-upload.jks`, alias `upload`.
* Passwords: `android/key.properties`.
* **Both files are gitignored and exist only on this Mac. Copy both to the
  team's password manager now.** If the upload key is lost, Google can reset it
  (Play App Signing), but it takes days and a support request.
* Upload key fingerprints (public, for Firebase / Google APIs):
  * SHA-1: `C9:68:8E:C4:04:01:0A:23:4F:C7:1C:AF:B6:51:54:8C:60:91:CC:9D`
  * SHA-256: `8C:1E:CE:E6:48:D5:0E:00:62:D2:17:13:F1:B8:D7:90:D9:F7:40:A4:0B:49:AD:0B:55:C8:38:FC:BE:B9:5D:19`
* Use **Play App Signing** (the default for new apps): Google keeps the key
  that signs what users install, and you upload with the key above. After the
  first upload, the *app signing key* fingerprints are in Play Console → *Test
  and release* → *App integrity*. Firebase and Google APIs need those too.

### 4.2 Android: build and upload

```bash
# 1. Raise the build number for every upload (versionCode must always grow):
#    pubspec.yaml → version: 1.0.0+2, then 1.0.0+3, ...

# 2. Build the App Bundle (Play requires .aab, not .apk):
flutter build appbundle --release \
  --obfuscate --split-debug-info=build/symbols/android

# 3. Upload build/app/outputs/bundle/release/app-release.aab in
#    Play Console → Test and release → Testing → Internal testing → Create release.
#    Keep build/symbols/android (needed to read crash reports of obfuscated builds).
```

### 4.3 iOS: one-time setup

1. **Apple Developer → Certificates, IDs & Profiles → Identifiers**: register
   the App ID `dz.avalonlabs.de9de9Charge`. No extra capability is needed
   (camera, location and photos only need the usage texts already in
   `Info.plist`).
2. **App Store Connect → Apps → +**: new iOS app, name *De9de9 Charge*,
   primary language **French**, bundle ID `dz.avalonlabs.de9de9Charge`, SKU
   e.g. `de9de9-charge-ios`.
3. Open `ios/Runner.xcworkspace` in Xcode → *Runner* target → *Signing &
   Capabilities* → choose the team, keep *Automatically manage signing*.

### 4.4 iOS: build and upload

```bash
# Same version rule: raise the build number (+2, +3...) for every upload.
flutter build ipa --release \
  --obfuscate --split-debug-info=build/symbols/ios

# Upload build/ios/ipa/*.ipa with the Transporter app (Mac App Store),
# or open build/ios/archive/Runner.xcarchive in Xcode → Organizer → Distribute.
```

* **Export compliance**: already answered by `ITSAppUsesNonExemptEncryption =
  NO` in `Info.plist` (standard HTTPS only), so App Store Connect doesn't ask.

---

## 5. Store listing texts (ready to paste)

Character limits were checked.

### Both stores

* **App name** (30): `De9de9 Charge`
* **Category**: Business (Apple secondary category: Productivity)
* **Contact**: support e-mail ⬜ TODO, website `https://de9de9.dz`

### Google Play

**Short description** (80 max)

* FR (74): `Réservée aux commerciaux De9de9 : scannez le QR du pro, vendez, encaissez.`
* EN (74): `For De9de9 sales agents only: scan a pro's QR code, sell and collect cash.`

**Full description** (4000 max). The Apple *Description* field uses the same text.

FR:

```text
De9de9 Charge est l'application des commerciaux De9de9.

Elle est réservée aux agents commerciaux disposant d'un compte fourni par De9de9 : il n'est pas possible de créer un compte depuis l'application.

Sur le terrain, l'agent :
• scanne le QR code « Mon QR code » affiché dans l'application De9de9 du professionnel ;
• vérifie qu'il s'agit de la bonne personne (photo et nom) ;
• vend des pièces (la quantité de son choix, dans les limites fixées par De9de9) ou un abonnement ;
• encaisse le montant en espèces : la vente est appliquée immédiatement sur le compte du professionnel, qui reçoit une notification et un reçu.

L'agent suit aussi :
• son activité du jour et du mois : visites, ventes, montant encaissé et commission ;
• le montant à remettre à De9de9 ;
• l'historique de ses ventes et son relevé mensuel (ventes et remises).

Fiable sur le terrain : une vente n'est jamais comptée deux fois, même si la connexion est perdue au moment de confirmer.

Besoin d'un compte ou d'aide ? Contactez votre responsable De9de9.
```

EN:

```text
De9de9 Charge is the app of De9de9 sales agents.

It is reserved for sales agents with an account provided by De9de9: accounts cannot be created from the app.

In the field, the agent:
• scans the "Mon QR code" shown in the professional's De9de9 app;
• checks it is the right person (photo and name);
• sells coins (any quantity within the limits set by De9de9) or a subscription plan;
• collects the amount in cash: the sale is applied at once to the professional's account, who gets a notification and a receipt.

The agent also follows:
• today's and this month's activity: visits, sales, cash collected and commission;
• the amount to hand over to De9de9;
• their sales history and monthly statement (sales and handovers).

Reliable in the field: a sale is never counted twice, even if the connection drops while confirming.

Need an account or help? Contact your De9de9 manager.
```

### Apple

* **Subtitle** (30): FR `Espace commercial De9de9` · EN `The De9de9 sales agent app`
* **Promotional text** (170):
  * FR: `L'outil des commerciaux De9de9 sur le terrain : scannez le QR code d'un professionnel, vendez des pièces ou un abonnement, suivez encaissements et commissions.`
  * EN: `The field tool of De9de9 sales agents: scan a professional's QR code, sell coins or a plan, and follow your cash and commissions.`
* **Keywords** (100):
  * FR: `commercial,vente,terrain,pièces,abonnement,encaissement,commission,qr,de9de9,professionnel`
  * EN: `sales,agent,field,coins,subscription,cash,commission,qr,de9de9,professional`
* **Description**: same as the Google Play full description.

### Release notes (version 1.0.0)

* FR: `Première version : scan du QR code professionnel, vente de pièces et d'abonnements, encaissement en espèces, activité du jour et du mois, historique, relevé mensuel et profil.`
* EN: `First release: scan a professional's QR code, sell coins and subscription plans, collect cash, daily and monthly activity, history, monthly statement and profile.`

---

## 6. Privacy forms

What the app sends to De9de9's server, all over HTTPS, to De9de9 only. Nothing
is sold or shared with third parties, there is no advertising and no
advertising ID.

| Data | Why | When | Required? |
|---|---|---|---|
| **Precise and approximate location** | Recorded with each scan, so the admin can check the visit took place at the professional's (fraud prevention) | With each scan, if the agent allowed location | Optional: the app works without it |
| **E-mail address or phone number** | Signing in (the agent's login) | At sign-in | Required |
| **Profile photo** | The agent's profile photo | Only when the agent changes it | Optional |
| **Sales recorded** (coins or plan sold to a professional, cash amount, commission) | The app's purpose | With each sale | Required |
| **Install ID** (a random ID created by the app, plus platform and app version) | One session per phone; the admin sees which phones and versions are in use | At sign-in and when the session is renewed | Required |
| **Account ID** (from the sign-in tokens) | Identifies the agent's requests | Every request | Required |

The app **does not** collect contacts, files, messages, browsing data, health
data, payment cards or bank details. The camera image used to scan a QR code
never leaves the phone; only the decoded text is sent.

### 6.1 Google Play: Data safety

*App content → Data safety.* Answers:

* Does your app collect or share any of the required user data types? **Yes**
* Is all of the user data collected by your app encrypted in transit? **Yes**
* Do you provide a way for users to request that their data is deleted? **Yes**, by contacting De9de9 (support e-mail). Accounts are created and closed by De9de9's admins, not in the app.

| Data type (Play wording) | Collected | Shared | Optional | Purposes |
|---|---|---|---|---|
| Location → **Approximate location** | Yes | No | Yes | App functionality; Fraud prevention, security, and compliance |
| Location → **Precise location** | Yes | No | Yes | App functionality; Fraud prevention, security, and compliance |
| Personal info → **Email address** | Yes | No | No | App functionality; Account management |
| Personal info → **Phone number** | Yes | No | No | App functionality; Account management |
| Personal info → **User IDs** | Yes | No | No | App functionality; Account management |
| Financial info → **Purchase history** | Yes | No | No | App functionality |
| Photos and videos → **Photos** | Yes | No | Yes | App functionality; Account management |
| Device or other IDs → **Device or other IDs** | Yes | No | No | App functionality; Fraud prevention, security, and compliance |

⬜ **TODO: Google ML Kit.** On Android, the QR scanner uses Google ML Kit
(`com.google.mlkit:barcode-scanning`). It scans on the phone, but the SDK can
send its own diagnostics to Google. Read Google's disclosure
(<https://developers.google.com/ml-kit/android-data-disclosure>) and add what it
lists (typically *App info and performance* and *Device or other IDs*) to the
form above.

If crash reporting is added later, also declare **App info and performance →
Crash logs, Diagnostics**.

### 6.2 Apple: App Privacy

*App Store Connect → the app → App Privacy.* These answers match
`ios/Runner/PrivacyInfo.xcprivacy`, which is already in the app. On iOS, QR
codes are read by Apple's on-device Vision framework: no third-party SDK
collects data.

* Do you or your third-party partners collect data from this app? **Yes**
* For every type below: **Linked to the user: Yes · Used for tracking: No ·
  Purpose: App Functionality** (Apple's *App Functionality* includes fraud
  prevention).

| Apple category | Data type |
|---|---|
| Location | Precise Location |
| Contact Info | Email Address, Phone Number |
| User Content | Photos or Videos |
| Identifiers | User ID, Device ID |
| Purchases | Purchase History |

### 6.3 Permissions (asked by the app)

| Permission | Android | iOS (text shown to the user) | Why |
|---|---|---|---|
| **Camera** | `CAMERA` | « La caméra sert à scanner le QR code du professionnel De9de9 et, si vous le souhaitez, à prendre votre photo de profil. » | Scanning the professional's QR code; also taking a profile photo |
| **Location (while using the app only)** | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` | « La position est jointe au scan pour le suivi des visites. Elle est facultative. » | Optional position with each scan. **No background location**, so Google's location declaration form is not needed. |
| **Photos** | No permission (Android's photo picker needs none) | « Vos photos servent uniquement à choisir votre photo de profil. » | Choosing a profile photo. No photo permission is requested on Android, so Google's photo and video permissions declaration is not needed. |
| Internet / network state | `INTERNET`, `ACCESS_NETWORK_STATE` | — | Talking to De9de9's server |

---

## 7. Graphics to produce

The logo sources are in `assets/branding/` (`icon.png` is the 1024 × 1024 app
icon, white background, no transparency).

### Google Play (*Grow users → Store presence → Main store listing*)

| Asset | Size / format | Required |
|---|---|---|
| App icon | 512 × 512 PNG, 32-bit, max 1 MB (scale `assets/branding/icon.png` down) | Yes |
| Feature graphic | 1024 × 500 JPG or PNG, no transparency | Yes |
| Phone screenshots | 2 to 8, PNG or JPG, 9:16, at least 1080 px wide recommended | Yes (min. 2) |

### Apple (*App Store Connect → the app → version page*)

| Asset | Size | Required |
|---|---|---|
| App icon | 1024 × 1024 | Taken from the build automatically |
| iPhone 6.9" screenshots | 1320 × 2868 (or 1290 × 2796), portrait, 1 to 10 | Yes |
| iPad 13" screenshots | 2064 × 2752 | Not needed: the app is iPhone only |

### Screens to capture

Use the **reviewer test account and the test professional** (§9), never real
agents or real professionals.

1. Login
2. Home: "À remettre", today's and this month's figures
3. Scanner
4. Visit: the professional, coins and plans
5. Confirmation: the coins stepper, "Encaisser … en espèces", commission
6. Receipt: "Vente enregistrée"
7. History and monthly statement
8. Profile

---

## 8. Privacy policy (required by both stores)

⬜ **TODO**: publish a page, for example `https://de9de9.dz/confidentialite-charge`,
and paste its URL in Play Console (*App content → Privacy policy*) and App
Store Connect (*App Information → Privacy Policy URL*).

It must at least say:

* who is responsible for the data (De9de9 / the company behind it, address,
  contact e-mail);
* what the app collects and why: the table in §6, including that location is
  optional and only taken with a scan;
* that data goes only to De9de9's servers, over HTTPS, and is not sold or used
  for advertising;
* how long it is kept (sales and visits: accounting retention period; profile
  photo: until replaced or the account is closed);
* how an agent can ask for access, correction or deletion (contact e-mail), and
  that accounts are created and closed by De9de9;
* the applicable law: in Algeria, **Law No. 18-07 of 10 June 2018** on the
  protection of personal data.

---

## 9. Notes for the store reviewers

Both reviews **fail** if the reviewer cannot sign in, or cannot do anything
once signed in. Before the first submission, ask the backend team for:

1. ⬜ **A reviewer agent account** on production (e-mail + password), with
   small limits. This is the only account the stores see.
2. ⬜ **A test professional** account, not a real customer, and **its QR
   code** as an image. The QR code is the share link
   `https://de9de9.dz/app/pro/<test-professional-id>`.
3. ⬜ Confirmation that sales made on the test professional can be ignored or
   cancelled by an admin.

**Google Play**: *App content → App access → All or some functionality is
restricted* → add the login, the password, and the instructions below.

**Apple**: *App Review Information → Sign-in required*: the login and password;
paste the notes below and attach the QR code image.

Notes to paste (EN):

```text
De9de9 Charge is used only by De9de9's field sales agents. Accounts are created by De9de9 admins; there is no sign-up.

To test:
1. Sign in with the account above.
2. Tap "Scanner un QR code" and scan the attached QR code (it is the share link of a TEST professional, not a real customer).
3. The test professional's page opens. Tap the coins option or a plan, choose a quantity, then "Confirmer et encaisser".
4. A receipt "Vente enregistrée" is shown. The sale appears in "Historique" and in the monthly statement (profile → "Relevé du mois").

No money is moved by the app: the agent collects cash in person, and the app only records the sale on De9de9's server. Sales on the test professional are cancelled by our admins.

Location is optional (the app works if it is refused). The camera is used only to read the QR code.
```

---

## 10. "App content" declarations (Google Play)

| Section | Answer |
|---|---|
| Privacy policy | URL from §8 |
| Ads | **No**, the app has no ads |
| App access | Restricted: credentials and instructions from §9 |
| Content rating (IARC questionnaire) | Category *Utility, Productivity, Communication, or Other* → no violence, no sexual content, no gambling, no user-generated content shared publicly, no purchase of digital goods in the app. Expected: **Everyone / PEGI 3** |
| Target audience | **18 and over** only (agents are adults; this also keeps the app out of the Families policy) |
| News app | No |
| Government app | No |
| Health apps | No health features |
| Financial features | The app records cash collected in person; it does not move money, hold a wallet, or offer banking, loans or payments. Answer **"My app doesn't provide any financial features"**, and keep the reviewer note from §9 explaining this. |
| Advertising ID | **No**: the app does not use it (no `AD_ID` permission) |
| Data safety | §6.1 |

**Apple equivalents**: *Age Rating* questionnaire → "None" everywhere →
lowest rating (4+). *Content Rights*: the app shows no third-party content.
**Account deletion** (guideline 5.1.1(v)) only applies to apps that let users
create accounts; De9de9 Charge does not.

---

## 11. Every release after the first

1. Raise the version in `pubspec.yaml`: `version: 1.0.1+2` (name + build
   number; the build number must always increase).
2. `flutter analyze && flutter test`.
3. Build: `flutter build appbundle` (Android) and `flutter build ipa` (iOS),
   as in §4.
4. Test the release build on a real Android phone and iPhone against the
   **staging** server before uploading (⬜ TODO: a real staging URL in
   `DEV_BASE_URL`; it is still a placeholder).
5. Upload, write the release notes (FR + EN), and on Play use a **staged
   rollout** (e.g. 20 %, then 100 %).
6. The scanner API has no forced-update gate. Agents on Play / TestFlight get
   updates automatically, but nothing forces an old version off. If that
   becomes a problem, ask the backend for a minimum app version that the app
   can enforce.

---

## 12. Technical reference

| | |
|---|---|
| Flutter | 3.50.3 or newer (Dart 3.14.3), required in `pubspec.yaml` |
| Android build | Gradle 9.5.0, Android Gradle Plugin 9.3.1, Kotlin 2.4.20, compile and target SDK 36, min SDK 24 |
| iOS | Deployment target 15.0, dependencies through CocoaPods (`ios/Podfile`) |
| Release signing | `android/key.properties` + `android/de9de9-charge-upload.jks` (gitignored) |
| Configuration | `.env` (gitignored; template `.env.example`): `BASE_URL`, `DEV_MODE`, `DEV_BASE_URL` |
| Branding | Sources in `assets/branding/`; regenerate with `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create` |
| Privacy | `ios/Runner/PrivacyInfo.xcprivacy`, `android/app/src/main/res/xml/data_extraction_rules.xml` |
