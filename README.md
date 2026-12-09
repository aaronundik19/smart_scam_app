# SmartScam: Smart Scam Detection and User Awareness System

An Android app that helps people in Malaysia recognise scam messages and phone
numbers, understand **why** something looks like a scam, and learn how to stay
safe.

Final Year Project (FYP2), Bachelor of Computer Science (Hons.),
University of Technology Sarawak (UTS).

- **Student:** Aaron Undik anak Gelau
- **Supervisor:** Mohammad Zahiruddin bin Ibrahim

**[Download the APK (v1.0)](https://github.com/aaronundik19/smart_scam_app/releases/latest)**

![App screens](docs/all_screens.png)

## Features

### Scam Message Detector
- Paste a message, or **upload a screenshot**. The text and sender are read on
  the phone with on-device text recognition.
- Choose where the message arrived: SMS, WhatsApp or Other.
- Each message is classified as **Low Risk**, **Suspicious** or **Scam
  Detected**.
- **Why This Looks Risky** shows the score breakdown and explains every warning
  sign.
- Works with English and Malay messages.
- **Share to app:** in WhatsApp or Messages, long-press a message and tap
  Share → SmartScam to check it straight away.

### Phone Number Checker
- Shows whether a number or sender ID is a verified sender, a listed sender
  that is still pending verification, a reported number or an unknown number.
- Links to PDRM Semak Mule.

### Awareness and Learning
- Six scam topics: Banking & OTP, Lottery & Prize, Job Offers, Investments,
  Parcel & Macau, and Charity. Each has an explanation, a real-life example,
  warning signs, and do's and don'ts.
- An 8-question awareness quiz drawn from a bank of 37 questions, with an
  explanation for every answer.
- Awareness progress: the latest quiz score, awareness level (High, Moderate
  or Low), best score and number of attempts.

### Scam Reporting
- A report form that is filled in from the scan, with a scam category,
  suggested reasons and a confirmation step.
- Duplicate reports of the same sender are blocked.
- Report History with filters.
- NSRC hotline 997 for urgent cases.

## Screenshots

| Scan result | Why it looks risky | Phone checker |
|---|---|---|
| <img src="docs/screenshots/06a_scam_detected.png" width="220"> | <img src="docs/screenshots/06b_why_this_looks_risky.png" width="220"> | <img src="docs/screenshots/07_phone_number_checker.png" width="220"> |

| Learning topics | Quiz summary | Report history |
|---|---|---|
| <img src="docs/screenshots/08_learn_about_common_scams.png" width="220"> | <img src="docs/screenshots/13b_quiz_complete.png" width="220"> | <img src="docs/screenshots/19_report_history.png" width="220"> |

## How detection works

Detection is rule-based and runs entirely on the phone. A message gets points
from four sources:

1. **Sender trust:** the sender is checked against a Malaysian sender
   reference database of bank, telco and government senders. Only references
   that have been verified count as official.
2. **Content:** keyword groups in English and Malay, such as urgency, requests
   for an OTP or password, links, investment offers, parcel fees, job offers,
   prizes, threats, family impersonation and app installs.
3. **Behaviour:** for example, a mobile number claiming to be a bank, or an
   unverified sender asking for personal details.
4. **Number reputation:** reports of the sender.

| Total score | Result |
|---|---|
| 0–4 | Low Risk |
| 5–8 | Suspicious |
| 9 or more | Scam Detected |

For SMS, a link, a request to call a number or a request for personal details
is always flagged, following Malaysia's anti-smishing measures. The full
detection pseudocode is in [`docs/pseudocode_v3.txt`](docs/pseudocode_v3.txt).

## Privacy

Everything stays on the device. Messages and screenshots are checked on the
phone and are never uploaded. Accounts, quiz progress and reports are stored
only on the device.

## Install

1. Download the APK from the [latest release](https://github.com/aaronundik19/smart_scam_app/releases/latest) on an
   Android phone.
2. Open it. If Android asks, allow **Install unknown apps** for your browser or
   file manager.
3. Open **SmartScam**.

## Build from source

Requirements: [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or
newer, and Android Studio with the Android SDK.

```
flutter pub get
flutter run                 # run on a connected phone or emulator
flutter build apk --release # build an installable APK
```

## Tests

```
flutter test
```

72 unit and widget tests cover the detection rules, sender verification, phone
checker, reports, quiz and full app flows.

To measure detection accuracy on a labelled set of messages:

```
dart run tool/evaluate_detector.dart path/to/messages.csv
```

## Built with

- [Flutter](https://flutter.dev) (Dart)
- [Google ML Kit text recognition](https://developers.google.com/ml-kit/vision/text-recognition/v2)
  for reading screenshots on the device
- shared_preferences for on-device storage

## Project structure

```
lib/
  screens/    all app screens
  services/   detector, sender verification, phone checker, reports,
              screenshot reading
  data/       learning content, quiz questions, keywords, sender references
  models/     data models
  state/      app state and storage
test/         unit and widget tests
tool/         detector evaluation script
docs/         screenshots and detection pseudocode
```

## Limitations

- Rule-based detection can miss scams that contain no warning signs, such as a
  friendly "wrong number" opener.
- Most entries in the sender reference database are still pending verification
  against official sources.
- Reports are stored on the device only, so they are not shared between users.
- Android only; iOS is possible with Flutter but has not been built.

## Disclaimer

This app is an educational project. Its results are guidance only and cannot
guarantee that a message is safe or a scam. If you think you have been
scammed, call the National Scam Response Centre (NSRC) at **997** immediately.
