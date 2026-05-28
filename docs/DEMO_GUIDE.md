# BandPath Final Demo Guide

Use this guide for the final graduation demo. It is intentionally short and
focused on a stable end-to-end path, not production release readiness.

## 1. Final Checks

Run these before the demo:

```powershell
flutter analyze
flutter test
flutter build web --release
flutter build apk --debug
```

Expected result:

- Analyze has no issues.
- Tests pass.
- Web release build succeeds.
- Debug APK build succeeds. A Kotlin support warning is acceptable for this
  graduation demo.

## 2. Secret Handling

Do not commit real API keys. For local AI review testing, pass the key at run
time:

```powershell
flutter run --dart-define=DEV_AI_API_KEY=your_key
```

If a real key was ever committed or shared, rotate it before submission.

## 3. Firebase Auth And Seed Data

Before the demo, confirm the Firebase Auth users match Firestore profiles:

- Admin Auth UID must have `users/{uid}.role = admin`.
- Admin profile must have `status = active`.
- Learner Auth UID must have a matching `users/{uid}` profile.
- If you want pre-seeded learner history to appear, the learner UID must match
  the seeded learner UID, or the seeded progress/sessions must be copied to the
  real learner UID.

If admin login reaches a permission screen, check the admin user document first.
If learner history is empty, run a fresh learner submit flow during the demo.

## 4. Recommended Demo Script

1. Admin logs in on web.
2. Open dashboard and briefly show real Firestore-backed counts.
3. Open Task Types, Lessons, Resources, Questions, Practice Sets.
4. Show one lesson linked to a Learn mini drill through `lessons.exercise_id`.
5. Show Practice Sets with canonical fields: `set_type`, `part`,
   `mode_default`, `status`.
6. Learner logs in on mobile/debug app.
7. Open Home and show Need Attention if data is present.
8. Open Learn, choose a Task Type, open a Lesson, start its mini drill.
9. Answer questions, use inline hint, submit.
10. Check Firestore has:
    - `sessions/{sessionId}`
    - `sessions/{sessionId}/answers`
    - `user_progress/{uid}`
11. Open Progress, History, and Review.
12. Return to Admin, open Users and Sessions Monitoring, and show the new
    session.
13. Open Practice and demo only:
    - Reading Part Practice: Passage 1
    - Listening Part Practice: Part 1
    - Full Test: basic exam-mode demo

## 5. Do Not Demo Unless Already Verified

- Practice filters for Reading Passage 2/3 or Listening Part 2/3/4, unless
  those sets have been seeded and published.
- Settings Report Issue, unless Firestore rules for `qa_issues` have been
  adjusted and tested.
- Unsupported question types such as matching, multiple-select, or essay as a
  learner flow.

## 6. Backup Plan

- Missing Firestore index: use the index link from Firebase, create the index,
  and continue with Learn or Admin content while it builds.
- Empty Practice result: switch to Reading Passage 1 or Listening Part 1.
- Admin access denied: set `role = admin` and `status = active` on the logged
  in admin UID.
- Learner progress missing: complete a new mini drill or practice set and show
  the newly created session instead of relying on seeded history.

## 7. Accepted Future Improvements

- Release signing and store publishing.
- CI/CD.
- Production-grade Firestore rules.
- Cloud Functions scoring.
- Full IELTS exam engine.
- Advanced question types.
- Production analytics and monitoring.
