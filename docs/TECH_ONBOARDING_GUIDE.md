# BandPath Flutter Tech Onboarding Guide

## 1. Product migration context

This repo is a clean Flutter rebuild of the original BandPath React source.

### Original source used as input
- React + TypeScript
- Firestore auth/data
- Screen flow:
  - Splash
  - Welcome/Auth
  - Goal setup
  - Diagnostic
  - Home
  - Learn
  - Practice
  - Result
  - Review
  - Progress
  - Settings

### Migration decisions
- **Frontend**: Flutter
- **State / DI / route**: GetX
- **Backend**: Firebase Auth + Firestore + Storage
- **Architecture**: module-first + repository pattern

---

## 2. High-level architecture

```text
UI (views/widgets)
  -> Controller (GetX)
    -> Repository
      -> Service
        -> Firebase / local device APIs
```

### Team rule
- View never calls Firebase directly
- Controller never imports `cloud_firestore` directly
- Service talks to SDK
- Repository combines data and hides backend details

---

## 3. Main folder structure

```text
lib/
  main.dart
  firebase_options.dart

  app/
    app.dart
    routes/
    bindings/

  core/
    constants/
    theme/
    utils/
    widgets/

  data/
    models/
    services/
      firebase/
      local/
    repositories/

  modules/
    splash/
    auth/
    onboarding/
    home/
    learn/
    practice/
    review/
    progress/
    settings/
```

---

## 4. How a new developer should work in this repo

### A. Add a new screen
1. Create module folder if it does not exist.
2. Add:
   - `bindings/`
   - `controllers/`
   - `views/`
   - `widgets/` if needed
3. Register route in `app_routes.dart` and `app_pages.dart`.

### B. Add a new API/data flow
1. Add or update model in `data/models`
2. Add service method in `data/services`
3. Add repository method in `data/repositories`
4. Call repository from controller
5. Bind UI to controller state

### C. Reusable UI
- Shared UI goes into `core/widgets`
- Feature-only UI stays inside `modules/<feature>/widgets`

---

## 5. Mapping from original React source

### Original route groups
- `/` -> splash
- `/auth/login` -> login
- `/auth/signup` -> register
- `/auth/forgot-password` -> forgot password
- `/onboarding/goal` -> goal setup
- `/home` -> home
- `/learn` -> learn
- `/practice` -> practice
- `/progress` -> progress
- `/report` -> report issue

### Flutter equivalents in this starter
- `AppRoutes.splash`
- `AppRoutes.login`
- `AppRoutes.register`
- `AppRoutes.forgotPassword`
- `AppRoutes.onboardingGoal`
- `AppRoutes.home`
- `AppRoutes.learn`
- `AppRoutes.practice`
- `AppRoutes.review`
- `AppRoutes.progress`
- `AppRoutes.settings`

---

## 6. Firebase collections used by the graduation demo

### `users/{uid}`
```json
{
  "uid": "abc123",
  "email": "user@email.com",
  "role": "user",
  "status": "active",
  "displayName": "Alex",
  "targetBand": 7.0,
  "focusSkill": "Reading",
  "studyMinutesPerDay": 45,
  "onboardingCompleted": true,
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### `task_types/{taskTypeId}`
Stores task type metadata such as reading/listening groups.

### `lessons/{lessonId}`
Stores lesson cards linked to `task_types`.

Use `exercise_id` to link a lesson to the Learn mini drill that should open
when the learner taps that lesson. The target document is a `practice_sets`
document with `set_type = mini_drill`.

### `lesson_resources/{resourceId}`
Stores strategy, common trap, and worked-example content for task types. The
collection name is legacy; the canonical relationship is
`lesson_resources.task_type_id -> task_types.id`. `lesson_id` is optional
legacy metadata and should not be required for new resources.

Worked examples use `content` for the passage/transcript excerpt,
`example_question` for the displayed question, `correct_answer` for the
answer, and `explanation` for the reasoning. Older data may have used `title`
as the question; the app keeps that as a fallback only.

### `practice_sets/{practiceSetId}`
Stores published exercise sets for both Learn and Practice. Keep these fields
consistent:

- `set_type`: `mini_drill`, `part_practice`, or `full_test`.
- `part`: `passage_1`, `passage_2`, `passage_3`, `part_1`, `part_2`,
  `part_3`, `part_4`, or null for full test/mini drill.
- `mode_default`: `guided`, `timed`, or `exam`.

Learn only queries `mini_drill`. Practice Part practice queries
`part_practice` with skill, part, and mode. Practice Full test queries
`full_test` with `mode_default = exam`.

`description` is a short admin/learner summary only. Reading passage text
belongs in `practice_passages`, and listening transcript/audio belongs in
`listening_sections`.

### `practice_set_question_links/{linkId}`
Stores ordered links from a practice set to `question_bank` documents.

### `question_bank/{questionId}`
Stores question text, options, answer, hint, review explanation, and clue
mapping fields. Short-answer questions may also set `acceptable_answers` and
`word_limit`. Use `clue_phrase` for the question phrase that should be noticed,
`clue` for the passage/audio evidence, and `explanation` for "why this was
wrong" in review. Do not duplicate `explanation` as a second clue explanation
in new data.

### `practice_passages/{passageId}`
Stores reading passage content for a practice set.

The relationship is `practice_passages.practice_set_id -> practice_sets.id`.
This applies to Learn mini drills, Part practice, and the basic full-test demo.

### `listening_sections/{sectionId}`
Stores listening transcript/audio content for a practice set.

The relationship is `listening_sections.practice_set_id -> practice_sets.id`.

### `sessions/{sessionId}`
Stores learner attempts created by the mobile app. Use `user_id` as the
canonical user field. Admin still supports `userId` and `uid` as temporary
fallback for older demo data. New sessions should include `set_type`
(`mini_drill`, `part_practice`, or `full_test`); Home Need attention filters
completed `mini_drill` sessions, and Progress History lists recent sessions by
`completed_at`, `updated_at`, or `started_at`.

### `sessions/{sessionId}/answers/{questionId}`
Stores submitted answer, correctness, question text, correct answer, and
feedback fields used by the admin session detail and learner Review screens.
Use `why_wrong`, `clue_phrase`, and `clue_evidence` for new review data.
`clue_mapping` is legacy compatibility.

### `user_progress/{uid}`
Stores lightweight aggregate metrics for learner progress and admin views.

---

## 7. Coding conventions

### Naming
- model: `user_model.dart`
- repository: `user_repository.dart`
- controller: `home_controller.dart`
- binding: `home_binding.dart`
- view: `home_view.dart`

### GetX conventions
- `RxBool isLoading = false.obs;`
- `Rxn<UserModel> user = Rxn<UserModel>();`
- side effects in controller methods only
- bindings own dependency wiring

### UI conventions
- use `ScreenHeader`
- use `AppBottomNav` via `BandPathShell`
- use `AppButton`, `AppTextField`, `AppCard`
- prefer `ListView.separated` over huge `Column` pages

---

## 8. Suggested ownership by phase

### Phase 1
- bootstrap
- Firebase config
- route map
- theme
- initial bindings

### Phase 2
- auth flow
- auth repository
- splash redirect
- logout

### Phase 3
- profile document creation
- onboarding goal setup
- onboarding completion flag

### Phase 4
- dashboard cards
- continue learning
- recommendation engine from repository

### Phase 5
- task type list
- lesson list
- lesson detail accordion sections

### Phase 6
- practice hub
- start session
- answer submission
- result summary

### Phase 7
- review mistakes
- error notebook
- history
- progress dashboard

### Phase 8
- profile
- goal edit
- notification settings
- report issue

---

## 9. What is starter code vs production code

### Starter code already does
- gives a consistent architecture
- provides demo controllers and views
- shows how to wire repositories and widgets
- provides mock-friendly screens for team onboarding

### Team still needs to complete
- real Firebase security rules
- Firestore query optimization
- audio streaming implementation
- notification integration
- analytics/crash reporting
- final UI polish and test coverage
