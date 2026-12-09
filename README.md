# Smart Scam Detection & Awareness System

A Flutter app for the FYP *Smart Scam Detection and User Awareness System for
Digital Communication* (University of Technology Sarawak). It turns the FYP1
design (the 16-screen UI prototype, the system architecture, system flow and
user journey diagrams, and the survey findings) into a working app.

![All screens](docs/all_screens.png)

## What the app does

- **Scam Message Detector.** Paste a message, or **upload a screenshot** (in
  the Android and iOS apps). The sender and text are read on the phone. Choose
  where the message arrived (**SMS**, **WhatsApp** or **Other**). The app
  checks the sender against a Malaysian sender reference database, scores the
  message and classifies it as **Low Risk**, **Suspicious** or **Scam
  Detected**. Every point is explained. It understands English and Malay.
- **Share to app (Android).** In WhatsApp or Messages, long-press a message
  and tap **Share → SmartScam**. The app opens and scans it straight away.
- **Phone Number Checker.** Shows whether a number is a verified sender, a
  reference that is still pending verification, a reported number or an
  unknown number. Numbers with many verified reports are flagged for blacklist
  review. It reminds you that caller ID can be faked and links to PDRM Semak
  Mule.
- **Learn.** Six scam topics, each with an explanation, a real-life example,
  warning signs and do's and don'ts: Banking & OTP, Lottery & Prize, Job
  Offers, Investments, Parcel & Macau, and Charity.
- **Quiz.** 37 questions. Each quiz has **8 questions, one for each theme**:
  prizes, OTPs, urgency, parcels, jobs, bank messages, short links and
  reporting. Questions you haven't answered correctly yet come first. Every
  answer is explained, and the quiz ends with a summary.
- **Awareness progress.** Your awareness score is your latest quiz
  percentage. The screen shows your level (High, Moderate or Low), best score,
  number of attempts, the change since your last quiz, topics opened and
  checks made.
- **Report a Scam.** NSRC hotline 997 and Semak Mule, plus an in-app report
  form. It is filled in from your scan and suggests a scam category and
  reasons. A report needs a category, at least one reason and a confirmation.
  You can't report the same sender twice. **Report History** lists your
  reports, with filters.
- **Accounts.** Register, log in with email or student ID, or continue as a
  guest. Everything is stored **on the device only**. No message is ever saved
  or sent anywhere, so the privacy screen is accurate.

## How it maps to the FYP1 report

| FYP1 design | In the app |
|---|---|
| **User Interface Module** | `lib/screens/` |
| **Scam Detection Support Module** | `lib/services/scam_detector.dart`, `lib/services/phone_checker.dart` |
| **Awareness and Learning Module** | `lib/data/learning_content.dart`, `lib/data/quiz_bank.dart`, `lib/screens/learn/`, `lib/screens/quiz/` |
| **Feedback and Reporting Module** | `lib/models/awareness_progress.dart`, `lib/screens/profile/progress_screen.dart`, `lib/screens/profile/report_screen.dart`, `lib/screens/profile/report_history_screen.dart` |
| Flow diagram, **Yes** branch | Warning → *Learn Why* (explanation) → lesson for that scam type → quiz → score updated |
| Flow diagram, **No** branch | Safe communication advice → general safety tips; the check still counts in your progress |

**Pseudocode v3 → code**

| Pseudocode module | Code |
|---|---|
| 1 System Initialisation | thresholds in `lib/services/scam_detector.dart`, trust levels in `lib/services/sender_id.dart`, report statuses in `lib/models/scam_report.dart` |
| 2 User Input Selection | `screens/scan/detection_mode_screen.dart`, `screens/scan/message_detector_screen.dart` |
| 3 Screenshot OCR Text Extraction | `lib/services/screenshot_reader.dart` (on-device ML Kit text recognition), `lib/services/screenshot_parser.dart` (sender from the header, cleaning) |
| 4 Malaysian Sender Reference Database | `lib/data/sender_directory.dart` |
| 5 Sender Normalisation, 6 Malaysian Sender Verification | `lib/services/sender_id.dart` |
| 7 Keyword and Pattern Database | `lib/data/detection_keywords.dart` |
| 8 Keyword Based Risk Analysis, 9 Behaviour Based Analysis, 10 Malaysian SMS Safety Rules, 11 Official Reference Protection, 12 Detected Message Type, 14 Final Scam Message Analysis, 15 Safety Recommendation | `lib/services/scam_detector.dart` |
| 13 Phone Number Reputation, 28 Adaptive Keyword Update, 29 Blacklist Management | `lib/services/report_database.dart` |
| 16 Phone Number Checker | `lib/services/phone_checker.dart`, `screens/scan/phone_checker_screen.dart` |
| 17 Automatic Report Form Filling, 18 Suggested Report Reasons, 19 Report Validation, 20 False Report Prevention, 21 Report Submission | `lib/services/report_rules.dart`, `screens/profile/report_screen.dart`, `submitReport` in `lib/state/app_state.dart` |
| 22 Report History | `screens/profile/report_history_screen.dart` |
| 23 Report Review (future admin) | the "Verified Report" and "Rejected Report" statuses in `lib/models/scam_report.dart` |
| 24 Learning Module | `lib/data/learning_content.dart`, `screens/learn/` |
| 25 Awareness Quiz, 26 Quiz Progress Tracking, 27 Awareness Progress Display | `lib/data/quiz_bank.dart`, `lib/models/quiz_session.dart`, `lib/models/awareness_progress.dart`, `screens/quiz/`, `screens/profile/progress_screen.dart` |
| 30 Application Data Storage | `lib/state/app_state.dart` (saved on the device) |
| 31 Output | Result card on `message_detector_screen.dart` and the *Learn Why* screen (`scan_explanation_screen.dart`) |

| Prototype page | Screen file |
|---|---|
| 1 Splash | `screens/splash_screen.dart` |
| 2 Welcome Back | `screens/auth/login_screen.dart` |
| 3 Create Account | `screens/auth/register_screen.dart` |
| 4 Hello, Aaron! | `screens/home_screen.dart` |
| 5 Select Detection Mode | `screens/scan/detection_mode_screen.dart` |
| 6 Scam Message Detector | `screens/scan/message_detector_screen.dart` |
| 7 Phone Number Checker | `screens/scan/phone_checker_screen.dart` |
| 8 Learn About Common Scams | `screens/learn/learn_screen.dart` |
| 9 Banking & OTP Scams (all 6 topics) | `screens/learn/category_detail_screen.dart` |
| 10 Safety Tips | `screens/learn/safety_tips_screen.dart` |
| 11 Quiz Time | `screens/quiz/quiz_intro_screen.dart` |
| 12 Quick Awareness Quiz | `screens/quiz/quiz_question_screen.dart` |
| 13 Result | `screens/quiz/quiz_result_screen.dart` |
| 14 Your Awareness Progress | `screens/profile/progress_screen.dart` |
| 15 About the App | `screens/profile/about_screen.dart` |
| 16 Privacy & Contact | `screens/profile/privacy_screen.dart` |
| *New:* Why This Looks Risky | `screens/scan/scan_explanation_screen.dart` |
| *New:* Quiz Complete | `screens/quiz/quiz_summary_screen.dart` |
| *New:* Profile, Report a Scam, Report History | `screens/profile/profile_screen.dart`, `screens/profile/report_screen.dart`, `screens/profile/report_history_screen.dart` |

**Changes from the prototype, and why**

- Two extra scam topics, **Parcel & Macau** and **Charity**. Both come from
  your survey (Figure 4.7) and literature review (Section 2.2).
- A **Why This Looks Risky** screen behind "Learn Why", so the app explains
  its result, which is the main point of the project.
- **Report Scam Message** works now; it was marked "Future Feature". It comes
  with a **Report History** screen.
- A **Quiz Complete** summary after the 8th question.
- A **Profile** tab screen, so you can reach About, Privacy, Report History,
  Reset and Log Out.
- An optional **Student ID** on registration, because the login screen
  accepts "Email / Student ID".
- **Privacy text** reworded so it matches what the app actually does.

## Running it

You need Flutter (3.47 or newer) and Android Studio. On Windows:

1. Install Flutter: <https://docs.flutter.dev/get-started/install>. The
   easiest way is VS Code with the Flutter extension.
2. Install **Android Studio**. Then open *SDK Manager* and install the Android
   SDK and *Android SDK Command-line Tools*.
3. In a terminal, run `flutter doctor --android-licenses`, then `flutter doctor`.
   Fix anything it marks with ✗.
4. Open this folder in VS Code and run `flutter pub get`.
5. Connect an Android phone with **USB debugging** turned on, or start an
   emulator. Then run:

   ```
   flutter run
   ```

**Install it on your phone (APK):**

```
flutter build apk --release
```

The file is `build/app/outputs/flutter-apk/app-release.apk`. Copy it to your
phone and open it. You may need to allow "Install unknown apps".

**Run in a browser:** `flutter run -d chrome`

**App icon and splash screen.** The icon artwork is in `assets/icon/`. After
changing it, run:

```
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Tests

```
flutter test
```

There are 72 tests:
- the detector: thresholds, every sender trust level (including references
  pending verification and shared short codes), the SMS anti-smishing rule
  for each channel, the verified sender limit, impersonation from mobile
  numbers, number reputation, and the rules kept from version 2 (threats,
  family impersonation, app installs, reported callback numbers, no-sender
  requests)
- the phone checker, sender formats and reference lookup
- reports: validation messages, report status, suggested reasons, duplicates,
  report counts and candidate phrases
- the screenshot parser
- the awareness score, awareness levels and the 8-theme quiz
- full app flows: scan → Learn Why, a verified Maxis sender, the whole report
  flow → Report History filters, phone checks, the 8-question quiz → summary
  → View Scores, register, log out and log in, About → Privacy
- Share to app: shared while open, shared before login, and skipping the
  splash screen

The screenshot reader (ML Kit) and the Android share handler can only run on
a real phone, so test **Upload Screenshot** and **Share → SmartScam** on your
device.

## How detection works

Detection follows **version 3 of the project's pseudocode**, which is in
[`docs/pseudocode_v3.txt`](docs/pseudocode_v3.txt). Lines marked
`[KEPT FROM V2]`, `[CHANGED]` or `[NEW]` show where the app differs from the
consolidated pseudocode you wrote. Remove the markers before putting it in
your report. Every part of the score is shown on the *Learn Why* screen.

**1. Sender trust.** The sender is put into a standard format
(`+60 12-345 6789` becomes `0123456789`; `80000 Maxis` becomes `80000MAXIS`)
and looked up in the sender reference database:

| Trust | When | Baseline |
|---|---|---|
| Official Bank / Official Telco / Government Gateway / Official Verified | Matches a **verified** reference | 0 |
| Reference Match Pending Verification | Matches a reference nobody has checked yet, or an identifier shared by several organisations | 0 |
| Untrusted | A normal mobile number, and the message claims to be from a bank, telco, government agency or courier | 1 |
| Unknown | Anything else | 1 |
| Not Provided | No sender entered | 1 |

**Only verified references are treated as official.** Right now only the
Maxis (`80XXX MAXIS`) and Hotlink (`80XXX HLINK`) formats are marked verified.
The bank short codes, other telco senders and hotlines are all *Pending
Verification* until you check them. To verify one, open
`lib/data/sender_directory.dart` and set `verified: true`, `source` (the
official page you checked) and `lastVerified` (the date). Fill in `source` for
Maxis and Hotlink too.

**2. Content (keyword groups).**

| Points | Group |
|---|---|
| +2 | Urgency |
| +1 (verified sender) / +2 (others) | Organisation or authority |
| +2 | Financial |
| +3 | Personal information |
| +3 | Link, including web addresses without `http` or `www` |
| +4 | Investment |
| +3 | Parcel |
| +3 | Job offer |
| +3 | Prize or reward |
| +3 | Threat or legal pressure, e.g. arrest, warrant, saman, "tekan 1", account blocked *(kept from v2)* |
| +3 | Family or friend impersonation, e.g. "new number", "hp rosak" *(kept from v2)* |
| +3 | App install or remote access, e.g. .apk, AnyDesk, screen sharing *(kept from v2)* |

**3. Behaviour.**

| Points | Rule |
|---|---|
| +2 | Unverified sender (Unknown, Untrusted or **Not Provided**) using an organisation name with urgency **or threats** |
| +3 | Unverified sender with a link |
| +3 | Unverified sender asking for personal information |
| +5 | Untrusted sender claiming to be a bank |
| +4 | Untrusted sender claiming to be a telco or government agency |
| +3 | Message asks you to contact a number that has been reported *(kept from v2)* |

**4. Malaysian SMS safety rule.** For **SMS only**, a link, a request to call
a number, or a request for personal information gives the warning *"SMS
contains content restricted under Malaysian anti-smishing rules"*. It adds no
points, but the result is at least Suspicious.

**5. Number reputation.** +2 for each accepted report of the sender (demo
reports, plus "User Reported" and "Verified Report" reports, one per user).
Verified senders get 0.

**6. Verified sender limit.** For a verified sender with no SMS warning,
personal-information request, link or investment offer, content + behaviour +
baseline is limited to 3. If any of those are present, the type becomes
**Official Sender Requires Verification**.

**Decision:** total **0–4 Low Risk**, **5–8 Suspicious**, **9+ Scam Detected**.
A Low Risk result becomes Suspicious if there is an SMS warning or an
impersonation rule applied.

**Phone Number Checker:**
- Verified reference → **Low Risk**
- 3+ accepted reports → **High report-based scam risk** (Scam Detected)
- 1–2 accepted reports → **Reported Number** (Suspicious)
- Reference pending verification → **Reference Match Pending Verification**
  (Suspicious)
- Otherwise → **Unknown Number** (Suspicious)
- 5+ verified reports → also **Flagged for blacklist review**

**Reports:**
- Reports about verified or pending senders, low-risk messages, or unclear
  reports (under 15 characters, or "Other" as the only reason) are saved as
  **Manual Verification** and don't change the sender's report count.
- Other reports are **User Reported**.
- Each user can report a sender once. The next attempt shows "You have
  already reported this sender". On one phone, only different accounts
  (and the guest) count separately.
- A 2–4 word phrase found in 3 or more accepted reports is listed as a
  **candidate scam phrase** for review. It is not used in scoring.

**Decisions made while implementing the pseudocode.** These are all marked
in `pseudocode_v3.txt`:
- **"Claims to be from a bank" means the message presents itself as the
  bank.** For example, it starts with "MAYBANK:", says "this is PDRM", or
  says "your account". Only mentioning a bank doesn't count; otherwise a
  friend writing "I'm at the bank" from their phone would be flagged.
- **"Requests personal information" means asking for it**, for example "reply
  with your OTP". A genuine bank SMS that says "Your OTP is 123456, do not
  share it" mentions an OTP but doesn't ask for it, so it doesn't break the
  SMS rule. The +3 for personal-information keywords still applies to any
  mention.
- **The impersonation rules only apply to Untrusted senders**, so a listed
  number in mobile format, such as 0162211800, is never flagged for being in
  mobile-number format.
- **Payment confirmations are checked before billing** for verified senders,
  because billing words like "payment" also appear in receipts.
- **A detected type is only shown for Suspicious or Scam Detected messages,
  or verified senders.** "OTP Scam" on a harmless message would mislead.
- **Kept from version 2,** because they catch scams that v3 alone missed:
  - the behaviour rules also apply when no sender is entered, so leaving the
    sender empty never makes a message look safer
  - the Threat, Family impersonation and App install keyword groups, and the
    Family Impersonation, Malicious App and Charity scam types
  - points for the Job offer and Prize groups
  - the reported callback number rule
  - Malay keywords and common variants
  - six learning topics
- **Matching uses whole words.** "pin" doesn't match "pinjam", and "rm"
  doesn't match "confirm", but "rm" does match "RM50".

**Awareness score (0–100)**

The score is the percentage of your **latest** quiz (8 questions), as in the
pseudocode:

| Score | Level |
|---|---|
| 80–100 | High Awareness |
| 50–79 | Moderate Awareness |
| 0–49 | Low Awareness |

Before your first quiz the score shows **Not started**. The progress screen
also shows your best score, the change since your previous quiz, topics opened
and checks made, but these don't change the score.

## Evaluating the detector (Objective 3)

```
dart run tool/evaluate_detector.dart path/to/messages.csv
dart run tool/evaluate_detector.dart path/to/messages.csv --with-sender
dart run tool/evaluate_detector.dart path/to/messages.csv --channel=whatsapp
```

A message counts as flagged when it is classified Suspicious or Scam Detected.
Messages are treated as SMS unless you pass `--channel=whatsapp` or
`--channel=other`. The tool prints:
- a confusion matrix
- accuracy, precision, recall and F1
- the scams it missed and its false alarms

These are ready for your report. It reads:
- `label,message` CSV files
- `label,sender,message` CSV files, with `--with-sender`
- the tab-separated format of the
  [UCI SMS Spam Collection](https://archive.ics.uci.edu/dataset/228/sms+spam+collection)
  (`ham`/`spam` labels)

Two sample files are included so you can try the tool. **They are not real
data**, so don't report these numbers as results:

| File | Messages | Accuracy | Precision | Recall |
|---|---|---|---|---|
| `tool/sample_messages.csv` (no senders), pseudocode v1 | 42 | 88.1% | 100% | 77.3% |
| `tool/sample_messages.csv` (no senders), pseudocode v2 and v3 | 42 | 97.6% | 100% | 95.5% |
| `tool/sample_messages_with_sender.csv`, v1, v2 and v3 | 13 | 100% | 100% | 100% |

Versions 2 and 3 were written after seeing the misses in version 1, so their
improvement on these same messages is expected. Measure the detector on new,
real messages before claiming it in your report.

The one remaining miss is a "wrong number" opener ("Is this Sarah? I found
your number in my contacts"). It has no warning words, which shows the limit
of keyword rules and is a good reason to mention machine learning as future
work.

For FYP2, collect real messages (for example, from survey respondents with
their consent) and report results on those.

## Next steps for FYP2

1. **Check the data.**
   - Verify the sender references in `lib/data/sender_directory.dart` against
     official bank and telco websites, and mark the ones you confirm as
     verified (see *Sender trust* above). Until then, messages from bank short
     codes such as 66628 show *Reference Match Pending Verification*.
   - Replace the made-up demo scam numbers in
     `lib/data/demo_scam_numbers.dart`.
   - Consider moving reports to **Firebase Firestore**, so report counts,
     the blacklist review and candidate phrases are shared between users, and
     an admin can mark reports Verified or Rejected (module 23). If you do,
     update the privacy text in `privacy_screen.dart`.
2. **Optional: Firebase Authentication**, so accounts work across devices.
   `LocalAuthService` is a self-contained class you can swap out.
3. **Optional: a machine-learning model.** Train TF-IDF + Logistic Regression
   in Python with scikit-learn, and compare its F1 score with the rules using
   the same data. Rule-based detection misses scams that have no trigger
   words. The sample file includes two ("Hi Mum, new number" and a
   wrong-number opener), which makes a good discussion point.
4. **Update your report's pseudocode** with `docs/pseudocode_v3.txt`, after
   removing the `[KEPT FROM V2]`, `[CHANGED]` and `[NEW]` markers.
5. **Usability testing:**
   - Use the **System Usability Scale (SUS)** questionnaire.
   - Compare **awareness scores before and after** using the app.
   - Use *Profile → Reset My Progress* between participants, or give each
     participant their own account.
6. **Replace the placeholder contact details** in `lib/app_info.dart`.
   `support@smartscam.my` and `www.smartscam.my` came from the prototype.

## Project structure

```
lib/
  main.dart                 app entry
  app_info.dart             names, contact details, links
  theme/app_theme.dart      colours from the prototype
  models/                   scam categories, quiz, progress, scam reports
  data/                     lessons, quiz bank, keywords, sender references,
                            demo numbers
  services/                 detector, sender IDs, phone checker, reports,
                            screenshot reading, sharing, local accounts
  state/app_state.dart      signed-in user, progress, reports
  screens/                  all screens (see table above)
  widgets/                  shared UI: cards, logo, score ring
test/                       unit and widget tests
tool/                       detector evaluation script and sample data
docs/                       screenshots, detection pseudocode v3
```
