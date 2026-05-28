# BandPath

BandPath is a Flutter graduation-project app for IELTS practice. The current
demo target is Android debug/emulator for learners, Flutter web for the admin
dashboard, and one Firebase project for Auth + Firestore.

## Tech Stack

- Flutter + Dart
- GetX for routing, dependency injection, and controller state
- Firebase Auth for email/password login
- Cloud Firestore for users, learning content, practice sessions, answers, and progress

## Main Structure

```text
lib/
  app/                 app setup, routes, initial bindings
  core/                shared constants, theme, widgets, helpers
  data/
    models/            Firestore/domain models
    repositories/      data access used by controllers
    services/firebase/ Firebase Auth and Firestore wrappers
  modules/
    admin/             web admin dashboard
    auth/              login/register/reset password
    home/learn/        learner home and lessons
    practice/review/   practice session and result review
    progress/settings/ learner progress and settings
```

## Firebase Setup

1. Create or select a Firebase project.
2. Enable Email/Password in Firebase Auth.
3. Create Android and Web apps in the Firebase project.
4. Put Android config in `android/app/google-services.json`.
5. Update `lib/firebase_options.dart` with the correct Web app config.

The web config must use a Web app id like `1:<project-number>:web:<hash>`.
The current repo only contains the Android app id, so update the `web` block
before demoing the admin dashboard against Firebase.

You can generate config with:

```powershell
flutterfire configure
```

or copy it from Firebase Console -> Project settings -> Your apps -> Web app.

## Firestore Collections Used In The Demo

- `users/{uid}`: Firebase user profile, role, status, onboarding goal.
- `task_types/{taskTypeId}`: IELTS task type metadata.
- `lessons/{lessonId}`: lesson cards linked to task types.
- `lesson_resources/{resourceId}`: task-type strategy, common trap, and
  worked-example content. The collection name is legacy; `task_type_id` is the
  canonical relationship and `lesson_id` is optional legacy metadata. Worked
  examples use `content` as the passage/transcript excerpt and
  `example_question` as the displayed question.
- `practice_sets/{practiceSetId}`: published exercise sets. Use `set_type`
  to separate `mini_drill`, `part_practice`, and `full_test`.
- `practice_set_question_links/{linkId}`: ordered mapping from practice set to questions.
- `question_bank/{questionId}`: question text, options, correct answer,
  optional `acceptable_answers`/`word_limit` for short answers, hints,
  `clue_phrase`, passage evidence in `clue`, and review explanation.
- `practice_passages/{passageId}`: reading passage content for a practice set.
- `listening_sections/{sectionId}`: listening transcript/audio content for a practice set.
- `sessions/{sessionId}`: learner attempts created by the mobile app. New
  sessions store `set_type` so Home Need attention and Progress History can
  distinguish Mini Drill, Part Practice, and Full Test attempts.
- `sessions/{sessionId}/answers/{questionId}`: submitted answers and correctness.
- `user_progress/{uid}`: lightweight progress summary for learner and admin views.
  Skill mastery is stored as cumulative correctness:
  `reading_total_correct / reading_total_questions` and
  `listening_total_correct / listening_total_questions`; `overall_mastery`
  is derived from the combined Reading and Listening totals.
- `user_progress/{uid}/task_mastery/{taskTypeId}`: per-learner mastery totals
  for each task type, updated from submitted attempts.

Use `user_id` as the canonical user field in session documents. Some admin
queries still support `userId` and `uid` as temporary fallback for older demo data.

### Practice Set Contract

- Learn uses only `practice_sets` where `set_type = mini_drill`.
- Learn lessons link to a specific mini drill with `lessons.exercise_id`.
- Practice Part practice uses `set_type = part_practice`, `part`, and
  `mode_default`.
- Practice Full test uses `set_type = full_test`, `part = null`, and
  `mode_default = exam`.
- Valid `part` values are `passage_1`, `passage_2`, `passage_3` for Reading
  and `part_1`, `part_2`, `part_3`, `part_4` for Listening.
- Valid `mode_default` values are `guided`, `timed`, and `exam`.
- Reading passage text belongs in `practice_passages`, linked by
  `practice_set_id`.
- Listening transcript/audio belongs in `listening_sections`, linked by
  `practice_set_id`.
- `practice_sets.description` is only a short summary and legacy fallback. Do
  not use it as the main passage or transcript body.

## Demo Flow

1. Register or log in as a learner on Android/emulator.
2. Complete onboarding goal setup.
3. Open Learn, choose a task type and lesson, answer a mini drill, and submit.
4. Open Practice, choose skill/scope/part/mode, start a practice set, answer,
   and submit.
5. The app writes `sessions`, `sessions/{id}/answers`, `user_progress`, and
   per-task-type mastery under `user_progress/{uid}/task_mastery`.
   Home Need attention reads completed Mini Drill sessions and Progress History
   reads the latest user sessions.
6. Log in to the web admin dashboard with an active admin user.
7. Open Users or Monitoring to view the learner session and submitted answers.

## Useful Commands

```powershell
flutter analyze
flutter test
flutter build web --release
flutter build apk --debug
```

This project does not currently target production release signing, app store
publishing, CI/CD, or multi-environment deployment.

This project uses Firebase. Before running the app, please create your own Firebase project and place your google-services.json inside the android/app/ directory.
