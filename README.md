# 🩸 Track Diabetes

> An Android diabetes tracking application built with Flutter and Firebase.
> Track glucose measurements, HbA1c results, insulin administration records,
> and personalized reminders through a compact, easy-to-use interface.

![Status](https://img.shields.io/badge/Status-Completed-brightgreen)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![Flutter](https://img.shields.io/badge/Framework-Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Language-Dart-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Backend-Firebase-DD2C00?logo=firebase&logoColor=white)

## 📌 Project Overview

Track Diabetes helps users organize their daily diabetes-related records
in one place.

The application combines fasting and post-meal glucose measurements,
laboratory HbA1c results, insulin administration records, and recurring
local reminders.

A compact dashboard presents recent records and measurement summaries.
An Android home-screen widget provides quick access to the latest glucose
measurement, today's average, and the next planned reminder.

The planned core feature set is complete and has been manually tested
on an Android emulator and a Samsung Galaxy A36 physical device.
Release-build validation and distribution preparation remain pending.
The distribution channel has not yet been decided.

## ✨ Features

### 🔐 Authentication and Account Management

- Email and password registration.
- Sign-in and password reset.
- Persistent authentication state.
- Profile display-name editing.
- Password changes with current-password verification.
- User-specific Firestore records.
- Sign-out with local notification cancellation and widget cleanup.
- Account deletion with password verification and explicit confirmation.
- Resumable deletion flow for interrupted operations.

Successful account deletion has been manually checked with a disposable
account, including Authentication removal, application-data cleanup,
widget cleanup, and cancellation of local notifications on the tested
device. Interrupted-deletion recovery remains a separate pending test.

### 🩸 Glucose Tracking

- Separate fasting and post-meal measurement types.
- Multiple measurements per day.
- Measurement date, time, and optional notes.
- Record editing and deletion.
- Date-range and measurement-type filters.
- Custom date-range entry in `DD/MM/YYYY` format with automatic slash insertion.
- Numeric keyboard input and an alternative calendar selection.
- Validation of calendar dates, permitted dates, and start/end ordering.
- Tabular records and measurement details.
- Automatic classification based on the measurement value and type.
- Green, orange, and red value, row, and status-label styling.
- Explicit labels for target-range, below-target, low, very low, high,
  and very high readings.
- Grouped measurement counts for the selected date range and type filter.
- Existing records classified automatically without rewriting Firestore data.
- Boundary-value tests for the classification rules.

Colors and labels use application reference thresholds. They are not
personalized treatment targets and may differ from targets set by a
healthcare professional. The classification is calculated centrally in
`GlucoseLevel.evaluate` in `glucose_reading.dart`.

Grouped counts describe the entered measurements. They do not represent
continuous glucose monitoring (CGM) time in range.

### 🧪 HbA1c Tracking

- Laboratory result entry with test date and optional notes.
- Result history with editing and deletion.
- Latest HbA1c result displayed on the dashboard.

### 💉 Insulin Records and Daily Tracking

- Insulin name, category, administered dose, date, and time.
- Preset insulin names and manual name entry.
- Optional notes.
- Record editing and deletion.
- Today's administration records displayed on the dashboard.
- Daily tracking of enabled insulin reminders.
- Separate completed, skipped, and unmarked states.
- Future plans displayed as awaiting their scheduled time.
- Completed status recorded only after saving an administration record.
- Cancellation of the entry form leaves the plan unmarked.
- Duplicate submissions for the same reminder occurrence are rejected.
- Skipped status can be undone.
- Deleting a linked administration record also removes its completion status.

Administration records and completion states are saved together using a
Firestore transaction. These linked operations require connectivity.

Today's unmarked plans are derived from the current enabled reminders.
Changing or disabling a reminder can change those unmarked plans.
Previously saved responses remain available for that date.

The current tracking screen displays today only. It does not maintain a
complete historical log of unanswered reminder occurrences.

### 📊 Dashboard

- Latest glucose measurement with its level color and status label.
- Daily, weekly, and monthly measurement summaries.
- Separate fasting and post-meal averages.
- Combined glucose average.
- Glucose chart with a measurement-average reference line.
- Measurement points colored and shaped by their classification group.
- Classification counts for the selected summary period.
- Latest HbA1c result.
- Next planned reminder with its date and time.
- Snoozed status when a valid snoozed notification is the next reminder.
- Today's insulin administration records.
- Quick navigation through dashboard cards.

Averages are calculated from user-entered records and retain neutral
styling. Individual reading classifications are not applied to averages,
since an average can hide both low and high measurements.

### 🔔 Reminders and Notifications

- Fasting glucose, post-meal glucose, and insulin reminders.
- Configurable time and repeat weekdays.
- Reminder creation, editing, deletion, and enable/disable controls.
- Reminder configurations stored in Firestore.
- Local notification scheduling on Android.
- Exact scheduling when the required access is available.
- Approximate scheduling fallback when exact scheduling is unavailable.
- A one-time notification-permission introduction after sign-in on each device.
- A "Not now" option without repeated prompts on subsequent sign-ins.
- A dedicated notification settings screen for notification and exact alarm access.
- Permission warnings in Reminders only when the relevant access is disabled.
- No test-notification controls in the user interface.
- Explicit 24-hour display for upcoming reminder times.
- Notification interactions open the corresponding glucose-entry form
  or insulin tracking screen.
- Account and current-reminder validation before record actions.
- Insulin notification buttons for completed, skipped, and snooze actions.
- Completed and skipped notification actions automatically select the plan
  without asking the user to choose its date.
- Completed actions open the administration-entry form directly;
  a completion is recorded only after the entry is saved.
- Leaving the administration-entry form without saving leaves the plan unmarked.
- Skipped actions record the selected plan as skipped without a second confirmation.
- Existing completed or skipped states do not create duplicate submissions.
- Ten-minute snoozing directly from the notification without selecting
  a plan date or providing a second confirmation.
- Snooze time calculated from when the scheduling operation runs.
- Existing valid insulin snoozes retain their scheduled time when
  the same pending operation is encountered again.
- Consumed Android notification interactions are not replayed after
  a Dart hot restart in the same Activity.
- Snoozing preserves the reminder's regular recurrence.

Notification interactions do not automatically create glucose or insulin
administration records.

Insulin notification actions use the encoded occurrence when available.
For notifications without an occurrence date, the application derives the
most recent matching plan using the reminder's weekday, time, and time zone.
The fallback rejects plans at least 24 hours old and plans that fail current
reminder validation, directing the user to insulin tracking instead.

Snoozing does not mark a plan as completed or skipped. Previously linked
snoozes preserve their occurrence association. Automatic selection applies
to the notification action buttons; opening the notification body can still
show the insulin tracking screen.

The dashboard and widget compare valid snoozes with normal recurrences and
show the earliest upcoming candidate. A snoozed reminder does not replace
an earlier reminder from another schedule.

### 🏠 Android Home-Screen Widget

- Compact three-column layout.
- Latest glucose measurement, type, measurement time, and level label.
- Latest-reading color derived from the same Dart classification used
  by the records and dashboard screens.
- Neutral daily-average styling.
- Today's combined glucose average and measurement count.
- Next planned reminder, including recognized snoozed reminders.
- Tap-to-open application behavior.
- Updates following observed record and reminder changes.
- Personal information cleared during sign-out.

The widget displays locally saved snapshots. It does not continuously
query Firestore independently while the application is closed.

Background refresh timing is controlled by Android. Relative-time labels
and displayed information may remain unchanged until the next refresh.

### ⚙️ Settings

- Current profile name and email display.
- Profile editing and password changes.
- A single entry point to notification settings.
- Notification and exact alarm access status with contextual permission buttons.
- Links to Android notification settings and status refresh on returning to the app.
- Home-screen widget instructions.
- Sign-out and account-deletion entry points.

### 🔤 Typography and Readability

- Centralized application text sizes and Material text styles in
  `lib/core/theme/app_typography.dart`.
- Theme integration for headings, body text, buttons, form decorations,
  navigation labels, and list tiles.
- Screen-specific font sizes reference shared typography constants.
- Larger captions, labels, card titles, and measurement values.
- Chart-axis text follows the device text-scaling setting.
- Main app-bar height adapts to its scaled title and subtitle.
- Native widget font sizes centralized separately in
  `android/app/src/main/res/values/widget_typography.xml`.

Android widgets use native layouts, so their font dimensions are managed
separately from Flutter's typography. Layouts have been checked on the tested
physical device; broader small-screen and large-text coverage remains pending.

## 🛠️ Technology Stack

| Area | Technology |
| --- | --- |
| Application | Flutter |
| Language | Dart |
| UI | Material 3 |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Notifications | flutter_local_notifications |
| Time zones | timezone and flutter_timezone |
| Home-screen widget integration | home_widget |
| Local permission-introduction preference | shared_preferences |
| Native widget | Kotlin and Android XML layouts |
| Charts | Flutter CustomPainter |
| Linked record operations | Firestore transactions |
| Access control | Firestore Security Rules |
| Development | VS Code and Android Studio |
| Version control | Git and GitHub |

## 🗂️ Project Structure

```text
lib/
├── main.dart
├── app.dart
├── firebase_options.dart
├── core/
│   ├── notifications/
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── app_typography.dart
│   └── widgets/
│       └── date_range_dialog.dart
└── features/
    ├── auth/
    ├── glucose/
    ├── hba1c/
    ├── home/
    ├── insulin/
    ├── reminders/
    └── settings/

android/app/src/main/
├── kotlin/
│   └── com/example/track_diabetes/
│       ├── MainActivity.kt
│       └── DiabetesWidgetProvider.kt
└── res/
    ├── drawable/
    ├── layout/
    │   └── diabetes_widget.xml
    ├── values/
    │   └── widget_typography.xml
    └── xml/

test/
firebase.json
firestore.rules
```

Feature modules separate presentation, data access, and domain models
where applicable.

## 🗄️ Data Organization

Application records are stored under paths scoped to the authenticated user:

```text
users/{userId}/
├── glucose_readings/
├── hba1c_results/
├── insulin_entries/
├── insulin_occurrences/
└── reminders/

account_deletions/{userId}
```

- `insulin_entries` stores recorded insulin administrations.
- `insulin_occurrences` stores completed or skipped reminder occurrences.
- Deterministic occurrence IDs distinguish each reminder's date and time.
- Linked completion and administration records are created atomically.
- Firestore rules restrict access to the matching authenticated user.
- Rules validate permitted fields, timestamps, and linked records.
- An account-deletion marker blocks new application-record writes.

Firebase Authentication stores the account and its basic profile.
Registration does not automatically create a Firestore `users/{userId}`
profile document. An account with no application records may therefore
appear in Authentication before its user path is visible in the Firestore
console. Subcollection records do not require fields on the parent document.

Reminder configurations are stored in Firestore, while notification
schedules are installed locally on each device. Reading classification is
computed from the measurement value and type rather than stored as a
separate Firestore field.

### Account Deletion

The current implementation works without deployed Cloud Functions.

After password verification and confirmation, the application:

1. Creates a persistent deletion marker.
2. Cancels notifications and clears widget data on the current device.
3. Deletes records from the five application collections in batches.
4. Verifies that those collections are empty.
5. Reauthenticates and deletes the Firebase Authentication account.

If interrupted, the operation can be resumed after reopening the
application and signing in. It does not continue while the application
is closed.

A minimal deletion marker containing a version and request timestamp is
retained under the former user ID to prevent further application-record
writes. It contains no name, email address, or health measurements.

Local notifications already scheduled on another device cannot be
cancelled remotely by this flow. That device performs cleanup when it
opens the application and detects the deletion marker.

New user-data collections must also be added to the deletion flow.

## 🚀 Getting Started

### Prerequisites

- Flutter SDK with a Dart version compatible with `pubspec.yaml`.
- Android Studio and the required Android SDK components.
- An Android emulator or a physical Android device.
- Any NDK or CMake versions requested by the Android build.
- A Firebase project with Authentication and Cloud Firestore enabled.
- Firebase CLI and FlutterFire CLI.

### 1. Clone the Repository

```bash
git clone https://github.com/codelyth/track-diabetes-app.git
cd track-diabetes-app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

Enable Email/Password authentication and create a Cloud Firestore database
in your Firebase project.

Sign in and activate the FlutterFire CLI:

```bash
firebase login
dart pub global activate flutterfire_cli
```

Configure the Android application:

```bash
dart pub global run flutterfire_cli:flutterfire configure --platforms=android
```

Use your own Firebase project configuration. Generated Firebase
configuration files are excluded from this repository.

### 4. Publish Firestore Rules

Publish the repository's rules to your own project:

```bash
firebase deploy --only firestore:rules --project YOUR_PROJECT_ID
```

Alternatively, copy `firestore.rules` into:

**Firebase Console → Firestore Database → Rules**

Publish the rules before using application data features.

### 5. Run the Application

```bash
flutter devices
flutter run -d YOUR_DEVICE_ID
```

### 6. Configure Notifications

After sign-in, a one-time introduction offers notification permission
when notifications are not already enabled. Users may choose **Not now**.
The introduction preference is stored locally on the device.

Permissions can subsequently be managed through
**Settings → Notification settings**. Enable notification permission and,
for more precise delivery, exact alarm access when available. Returning
from Android settings refreshes the displayed permission status.

Create a reminder a few minutes ahead and check its next planned date and
time. The application no longer exposes separate test-notification buttons.

### 7. Add the Home-Screen Widget

Long-press an empty area of the Android home screen, open the widget
selector, and add **Şeker Takibi**.

Resize the widget to suit the launcher's grid. Open the application
and sign in to populate its data.

## ✅ Development Checks

Format the source code:

```bash
dart format lib test
```

Run static analysis:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

Classification boundary tests can also be run independently:

```bash
flutter test test/glucose_level_test.dart
```

Changes to Kotlin code or Android resources require stopping and rebuilding
the application; a Flutter hot restart alone does not apply those changes.

### Manual Validation

Manual emulator checks have covered:

- Basic authentication and data-entry flows.
- Notification delivery and snoozing.
- Compact widget layout and data updates.
- Profile editing and password changes.
- In-app completed/skipped insulin tracking.
- Rejection of account deletion with an incorrect password.
- Successful account deletion using a disposable account.
- Authentication and application-data removal after deletion.
- Widget and current-device notification cleanup after deletion.
- Retention of the minimal account-deletion marker.
- Switching accounts without displaying the previous user's records.
- Consistent glucose classification across records, details, dashboard,
  and the home-screen widget.
- Classification updates after editing a measurement.
- Snoozed reminder display on the dashboard and widget.
- Preservation of a snooze time across hot restart.
- Settings navigation after correcting the ListTile Material surface.

### Physical-Device Validation

The real-device test round was completed on a **Samsung Galaxy A36**.
The test session covered the main application flows, notification and
snooze behavior, and home-screen widget behavior. During this round,
custom date input and insulin notification plan selection were refined.

Custom date entry now inserts slashes automatically, and the insulin
notification action buttons no longer require manual plan-date selection.

These are manual checks on the tested setups, not a complete device or
security test matrix. They do not establish support for every Android
version or manufacturer. Release-build validation remains separate.

Still pending:

- Interrupted account-deletion recovery.
- Additional Android devices and manufacturer-specific battery restrictions.
- Reboot, time-zone, and daylight-saving scenarios.
- Expanded automated Firestore rule and concurrency tests.

Passing static analysis or widget tests does not verify Android
notification delivery or all Firestore access-control behavior.

## 📱 Runtime Behavior and Limitations

- Reminder times follow the device's configured local time zone.
- Local notifications can run while the application is in the background.
- Approximate scheduling may deliver notifications later than requested.
- Permissions, battery restrictions, and Do Not Disturb settings can affect
  notification delivery and presentation.
- Force-stopping the application can prevent notification delivery.
- Remote reminder changes are synchronized when the application connects
  to Firestore; they are not instantly pushed to a closed application.
- Upcoming reminder cards show the earliest calculated recurrence or valid
  locally scheduled snooze, not proof of notification delivery.
- Snoozes and their displayed status are local to the device.
- Opening a record form from a notification requires connectivity to
  validate the current reminder.
- Initial account-access verification requires a server connection.
- Linked insulin completion and skip actions require connectivity.
- Widget updates may be delayed while the application is closed.
- Older widget snapshots without classification metadata retain neutral
  measurement styling until refreshed by the updated application.
- Account deletion is resumable but is not one atomic operation across
  Firebase Authentication and all Firestore collections.

## 🧭 Roadmap

- [x] Firebase authentication and password reset.
- [x] Glucose tracking and record management.
- [x] Centralized glucose classification and colored status labels.
- [x] Classification counts and colored chart points.
- [x] Latest-reading classification on the dashboard and Android widget.
- [x] Glucose classification boundary tests.
- [x] HbA1c tracking.
- [x] Insulin administration records.
- [x] Compact dashboard and glucose chart.
- [x] Recurring reminders and local notifications.
- [x] Upcoming reminder display.
- [x] Navigation from notifications to record-entry forms.
- [x] Direct ten-minute reminder snoozing without plan-date selection.
- [x] Snooze status on the dashboard and Android widget.
- [x] Protection against replaying consumed notification actions on hot restart.
- [x] Compact Android home-screen widget.
- [x] Profile editing and password changes.
- [x] Centralized notification permission settings.
- [x] One-time permission introduction after sign-in.
- [x] Removal of test-notification controls from the user interface.
- [x] In-app completed/skipped insulin reminder tracking.
- [x] Resumable account-deletion implementation.
- [x] Successful account-deletion validation with a disposable account.
- [x] Notification actions linked to insulin completion/skip tracking flows.
- [x] Centralized Flutter and native-widget typography.
- [x] Settings ListTile Material rendering fix.
- [x] Automatic slash formatting and validation for custom date ranges.
- [x] Automatic plan selection for completed/skipped insulin notification actions.
- [x] Manual physical-device test round on Samsung Galaxy A36.
- [ ] Interrupted account-deletion recovery validation.
- [ ] Historical tracking of unanswered insulin reminder occurrences.
- [ ] Additional notification and widget privacy controls.
- [ ] Additional-device coverage and explicit reboot, time-zone, and daylight-saving checks.
- [ ] Expanded automated tests, including Firestore access rules.
- [ ] Broader small-screen and large-text layout validation.
- [ ] Optional record export to CSV or PDF.
- [ ] Release-build validation and signing.
- [ ] Final application icon, branding, and version metadata.
- [ ] Privacy documentation and distribution preparation.
- [ ] Select a distribution channel; Google Play is optional.

## ℹ️ Scope

Track Diabetes is a personal tracking and reminder application.

It does not calculate insulin doses, recommend treatment, or provide
medical diagnoses. Measurement summaries are calculated from records
entered by the user. Colors and level labels are reference classifications,
not diagnoses or confirmation that a measurement is safe for a particular
individual.

Completed and skipped states reflect user-entered information; they do
not independently verify whether an injection occurred.

## 👩‍💻 Developer
Yaprak Cihantimur · [codelyth](https://github.com/codelyth).
