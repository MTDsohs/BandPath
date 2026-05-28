# BandPath Admin Web Demo Seed Data Plan

## 1. Seed Objective

Create a safe, rollback-friendly demo data set for the BandPath Admin Web panel without writing any seed script or writing to Firestore yet.

This plan is based only on the current Flutter source schema and the demo blueprint in the prompt. No external mock files, Excel files, Firebase Storage files, or outside seed documentation are assumed.

Primary goals:

- Cover Admin Web dashboard, user management, content management, practice and exam management, review and error analysis, learner progress monitoring, QA, publishing history, and activity logs.
- Use current collection names from `lib/core/constants/firestore_collections.dart`.
- Use current path rules from `lib/core/constants/firestore_paths.dart`.
- Use current role/status constants from `app_roles.dart` and `content_status.dart`.
- Use current `toMap()`/`toFirestore()` field names from models whenever those methods exist.
- Store tiny media placeholders as base64 fields in Firestore only.
- Avoid Firebase Storage and avoid indexing/querying base64 fields.
- Use `demo_` ID prefixes for every demo document and subdocument to support safe rollback.

Non-goals:

- Do not create a seed script in this step.
- Do not write actual Firestore data in this step.
- Do not change app logic, models, repositories, rules, or indexes in this step.
- Do not format code.

## Schema Decisions for Seed Script

These decisions resolve the previous open questions using the current Flutter/Firebase schema. The seed script should map demo data into the existing models instead of extending schema for the first demo seed.

1. Question types: use current `QuestionTypes` values. Map `tfng -> true_false`, `mcq -> multiple_choice`, and `fill -> short_answer`. Do not add new question type enum values for the seed.
2. Practice set mode: use current `PracticeSetModes`. Persist `guided`, `timed`, and `exam`; legacy `untimed` is read as `guided` only for old data.
3. Timer config fields: use current `TimerConfigModel` fields only. Do not seed `skill`, `warning_minutes`, or `danger_minutes`. Use `mode: countdown` for exam-style timers.
4. Lesson steps and mini drill: do not seed `steps` or `mini_drill_questions` into `lessons`. Represent task-type learning resources with `lesson_resources`; the collection name is legacy and `task_type_id` is the canonical relationship.
5. Practice set question links: do not seed `passage_id` or `section_id` in `practice_set_question_links`. Link reading passages and listening sections through shared `practice_set_id`.
6. Answer error label: do not seed `error_label` or `error_label_id` in session answers. Use `why_wrong`, `clue_phrase`, `clue_evidence`, `recommendation`, and `related_lesson_id` for review demos. Keep `clue_mapping` only as legacy compatibility.
7. Progress fields: first seed should include only fields the app/repository definitely reads: `overall_mastery`, `study_streak`, `minutes_this_week`, `completed_sessions`, and `averageAccuracy`. Do not include raw `weekly_progress`, `mastery_trend`, or `error_summary` in the first seed script.
8. Dashboard snapshot timestamp: seed `createdAt` because `AdminDashboardRepository` orders snapshots by `createdAt`. Seed `created_at` as compatible metadata only; do not change the repository for this seed.
9. Dashboard snapshot alias: do not seed `dashboard_snapshots/latest` for the first script. Seed `dashboard_snapshots/demo_dashboard_snapshot_today` with fresh `createdAt`; repository will pick it via `orderBy createdAt`.
10. Publishing record result/status: do not seed a `status` field. Use `validation_status: success` and `note` with current `PublishingRecordModel`.

## 2. Fixed Demo IDs

Users:

- `users/demo_admin_uid`
- `users/demo_learner_active_uid`
- `users/demo_learner_inactive_uid`

Task types:

- `task_types/demo_task_type_tfng`
- `task_types/demo_task_type_mh`
- `task_types/demo_task_type_mc`
- `task_types/demo_task_type_fc`
- `task_types/demo_task_type_lmc`
- `task_types/demo_task_type_ml`

Lessons:

- `lessons/demo_lesson_tfng_01`
- `lessons/demo_lesson_tfng_02`
- `lessons/demo_lesson_fc_01`

Task type resources (legacy `lesson_resources` collection):

- `lesson_resources/demo_resource_tfng_strategy_statement_first`
- `lesson_resources/demo_resource_tfng_strategy_locate_section`
- `lesson_resources/demo_resource_tfng_trap_false_not_given`
- `lesson_resources/demo_resource_tfng_trap_over_interpreting`
- `lesson_resources/demo_resource_tfng_worked_example_01`
- `lesson_resources/demo_resource_fc_strategy_preview_form`
- `lesson_resources/demo_resource_fc_trap_speaker_corrections`
- `lesson_resources/demo_resource_fc_worked_example_01`

Practice content:

- `practice_passages/demo_passage_urban_farming_<practiceSetId>`
- `question_bank/demo_question_rq1`
- `question_bank/demo_question_rq2`
- `question_bank/demo_question_rq3`
- `question_bank/demo_question_rq4`
- `question_bank/demo_question_invalid`
- `listening_sections/demo_listening_section_library_<practiceSetId>`
- `question_bank/demo_question_lq1`
- `question_bank/demo_question_lq2`
- `question_bank/demo_question_lq3`

Timers and practice sets:

- `timer_configs/demo_timer_reading_exam`
- `timer_configs/demo_timer_listening_exam`
- `practice_sets/demo_learn_drill_reading_tfng`
- `practice_sets/demo_practice_set_empty`
- `practice_sets/demo_learn_drill_listening_fc`
- `practice_sets/demo_practice_reading_passage_1_guided`
- `practice_sets/demo_practice_reading_passage_1_timed`
- `practice_sets/demo_practice_listening_part_1_guided`
- `practice_sets/demo_practice_listening_part_1_timed`
- `practice_sets/demo_full_test_reading_exam`
- `practice_sets/demo_full_test_listening_exam`
- `practice_set_question_links/demo_link_<setPrefix>_<questionId>`
- `practice_set_question_links/demo_link_lq2`
- `practice_set_question_links/demo_link_lq3`

Review and error analysis:

- `error_labels/demo_error_paraphrase_miss`
- `error_labels/demo_error_assumption`
- `error_labels/demo_error_distractor_picked`
- `error_labels/demo_error_spelling_error`
- `error_labels/demo_error_not_given_confusion`
- `error_labels/demo_error_speaker_correction_missed`
- `review_templates/demo_review_template_tfng`
- `review_templates/demo_review_template_listening`
- `error_lesson_mappings/demo_mapping_paraphrase_tfng`
- `error_lesson_mappings/demo_mapping_not_given_tfng`
- `error_lesson_mappings/demo_mapping_spelling_fc`

Sessions, answers, progress, and admin audit:

- `sessions/demo_session_completed`
- `sessions/demo_session_completed/answers/demo_answer_001`
- `sessions/demo_session_completed/answers/demo_answer_002`
- `sessions/demo_session_completed/answers/demo_answer_003`
- `sessions/demo_session_completed/answers/demo_answer_004`
- `sessions/demo_session_mini_drill_attention`
- `sessions/demo_session_mini_drill_attention/answers/demo_answer_mini_001`
- `sessions/demo_session_mini_drill_attention/answers/demo_answer_mini_002`
- `sessions/demo_session_saved`
- `user_progress/demo_learner_active_uid`
- `qa_issues/demo_qa_issue_question_missing_explanation`
- `publishing_records/demo_publish_task_type_tfng`
- `publishing_records/demo_archive_task_type_ml`
- `activity_logs/demo_activity_update_user_status`
- `activity_logs/demo_activity_create_question`
- `dashboard_snapshots/demo_dashboard_snapshot_today`

## 3. Collection Seed Plan

### `users`

Model source: `UserModel.toMap()` uses camelCase.

Seed 3 users:

- Admin demo user with role `admin`, status `active`.
- Active learner with onboarding and learning preferences.
- Inactive learner for admin status management demos.

Required fields:

- `uid`
- `email`
- `displayName`
- `role`
- `status`
- `targetBand`
- `focusSkill`
- `studyMinutesPerDay`
- `onboardingCompleted`
- `createdAt`
- `updatedAt`
- `lastActiveAt`

### `task_types`

Model source: `TaskTypeModel.toFirestore()` uses snake_case for counts/timestamps.

Seed 6 task types:

- Reading: TFNG, Matching Headings, Multiple Choice.
- Listening: Form / Note Completion, Listening Multiple Choice, Map / Plan Labelling.

Use fields:

- `id`
- `title`
- `skill`
- `level`
- `description`
- `lesson_count`
- `mastery`
- `status`
- `validation_status`
- `created_at`
- `updated_at`

Blueprint field `estimatedTime` is not in `TaskTypeModel`; do not seed it in the first seed script.

`mastery` is canonical as a decimal `0.0..1.0`. Legacy `0..100` values are
normalized by the app when read. `lesson_count` is retained as legacy/fallback
metadata; the Learn app should count published `lessons` by `task_type_id`.

### `lessons`

Model source: `LessonModel.toFirestore()`.

Seed 3 lessons linked to TFNG and Form Completion task types.

Use fields:

- `id`
- `task_type_id`
- `exercise_id`
- `title`
- `subtitle`
- `duration_label`
- `objective`
- `duration_minutes`
- `order_index`
- `status`
- `validation_status`
- `created_at`
- `updated_at`
- `progress`
- `completed`

`exercise_id` should point to a `practice_sets` document with
`set_type: mini_drill`. Blueprint fields `steps` and `mini_drill_questions`
are not in `LessonModel`; keep them out of the first seed unless schema is
intentionally extended.

### `lesson_resources`

Model source: `LessonResourceModel.toFirestore()`.

Seed strategy, trap, and worked example resources for `demo_task_type_tfng` and `demo_task_type_fc`. These resources are shared by all lessons under the same task type.

Use fields:

- `id`
- `task_type_id`
- `type`
- `title`
- `content`
- `example_question`
- `explanation`
- `correct_answer`
- `order_index`
- `status`
- `validation_status`
- `created_at`
- `updated_at`
- `image_base64`

For worked examples, use `content` for the passage/transcript excerpt and
`example_question` for the displayed question. Legacy data may still use
`title` as the question, but new seed data should keep `title` as a short
resource label.

`lesson_id` is legacy/optional metadata only. New demo resources should not depend on a lesson to publish or display in the app.

### `practice_passages`

Model source: `PracticePassageModel.toFirestore()`.

Seed reading passage documents for each Reading set that needs passage content,
including the Learn mini drill, Reading Part practice sets, and the Reading full
test demo. The relationship is always `practice_passages.practice_set_id ->
practice_sets.id`.

Use fields:

- `id`
- `practice_set_id`
- `title`
- `passage_text`
- `paragraphs`
- `status`
- `validation_status`
- `order_index`
- `image_base64`
- `image_mime_type`
- `image_file_name`
- `image_size_bytes`
- `created_at`
- `updated_at`

Use tiny PNG placeholder:

- `image_base64`: `iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII=`
- `image_mime_type`: `image/png`
- `image_file_name`: `demo-urban-farming.png`
- `image_size_bytes`: `68`

### `question_bank`

Model source: `QuestionModel.toFirestore()`.

Seed 5 reading questions and 3 listening questions.

Use fields:

- `id`
- `skill`
- `task_type_id`
- `question_type`
- `difficulty`
- `status`
- `validation_status`
- `text`
- `options`
- `correct_answer`
- `acceptable_answers`
- `word_limit`
- `hint`
- `clue_phrase`
- `clue`
- `explanation`
- `tags`
- `created_at`
- `updated_at`
- `audio_base64`
- `audio_mime_type`
- `audio_file_name`
- `audio_size_bytes`

Important schema mapping:

- Blueprint `tfng` should map to current enum-compatible `true_false`.
- Blueprint `mcq` should map to `multiple_choice`.
- Blueprint `fill` should map to `short_answer`.
- `acceptable_answers` and `word_limit` are optional and are used by
  learner short-answer scoring.
- `clue_phrase` is the question phrase shown in Review detail.
- `clue` is the passage/audio evidence shown in Review detail.
- `explanation` is used for "Why this was wrong"; do not repeat it as a second
  clue explanation in new data.
- `demo_question_invalid` should use `validation_status: failed`, `status: draft`, and empty `explanation` to drive QA issue demos.

### `listening_sections`

Model source: `ListeningSectionModel.toFirestore()`.

Seed listening section documents for each Listening set that needs
transcript/audio content, including the Learn mini drill, Listening Part
practice sets, and the Listening full test demo. The relationship is always
`listening_sections.practice_set_id -> practice_sets.id`.

Use fields:

- `id`
- `practice_set_id`
- `title`
- `transcript`
- `duration_seconds`
- `audio_base64`
- `audio_mime_type`
- `audio_file_name`
- `audio_size_bytes`
- `image_base64`
- `image_mime_type`
- `image_file_name`
- `image_size_bytes`
- `status`
- `validation_status`
- `order_index`
- `created_at`
- `updated_at`

Use tiny WAV placeholder:

- `audio_base64`: `UklGRiQAAABXQVZFZm10IBAAAAABAAEAESsAACJWAAACABAAZGF0YQAAAAA=`
- `audio_mime_type`: `audio/wav`
- `audio_file_name`: `demo-library-enquiry.wav`
- `audio_size_bytes`: `128`

### `timer_configs`

Model source: `TimerConfigModel.toFirestore()`.

Seed 2 timer configs.

Use fields:

- `id`
- `name`
- `duration_minutes`
- `duration_seconds`
- `mode`
- `is_active`
- `status`
- `created_at`
- `updated_at`

Important schema mapping:

- Blueprint `mode: exam` is not in `TimerModes`; current valid values are `countdown`, `countup`, `sectioned`.
- Use `mode: countdown` for exam-style timers.
- Blueprint `skill`, `warning_minutes`, and `danger_minutes` are not in `TimerConfigModel`; do not seed them in the first seed script.

### `practice_sets`

Model source: `PracticeSetModel.toFirestore()`.

Seed 3 practice sets.

Use fields:

- `id`
- `title`
- `skill`
- `set_type`
- `task_type_id`
- `part`
- `description`
- `status`
- `mode_default`
- `timer_config_id`
- `duration_seconds`
- `question_count`
- `image_base64`
- `created_at`
- `updated_at`

Important schema mapping:

- `set_type` must be one of `mini_drill`, `part_practice`, `full_test`.
- Learn demo sets use `set_type: mini_drill`.
- Practice part sets use `set_type: part_practice` with `part`.
- Full test sets use `set_type: full_test`, `part: null`, and `mode_default: exam`.
- Current valid `mode_default` values are `guided`, `timed`, `exam`; legacy
  `untimed` is read as `guided` only for old data.

### `practice_set_question_links`

Model source: `PracticeSetQuestionLinkModel.toFirestore()`.

Seed 7 links.

Use fields:

- `id`
- `practice_set_id`
- `question_id`
- `order_index`
- `question_text`
- `skill`
- `task_type_id`
- `created_at`
- `updated_at`

Blueprint fields `passageId` and `sectionId` are not in the current link model; do not seed them in the first seed script. The app currently resolves passages/sections separately by `practice_set_id`.

### `error_labels`

Model source: `ErrorLabelModel.toFirestore()`.

Seed 6 error labels.

Use fields:

- `id`
- `name`
- `description`
- `skill`
- `question_type`
- `severity`
- `is_active`
- `status`
- `created_at`
- `updated_at`

### `review_templates`

Model source: `ReviewTemplateModel.toFirestore()`.

Seed 2 review templates.

Use fields:

- `id`
- `title`
- `skill`
- `question_type`
- `prompt`
- `rubric`
- `feedback_format`
- `status`
- `created_at`
- `updated_at`

Blueprint `template` maps to current field `prompt`.

### `error_lesson_mappings`

Model source: `ErrorLessonMappingModel.toFirestore()`.

Seed 3 mappings.

Use fields:

- `id`
- `error_label_id`
- `lesson_id`
- `priority`
- `reason`
- `is_active`
- `status`
- `created_at`
- `updated_at`

### `sessions` and `sessions/{sessionId}/answers`

Model source: `SessionModel.fromMap()`, `PracticeRepository.createSession()`, `PracticeRepository.submitSession()`, `AnswerDetailModel.fromMap()`, and `AdminSessionRepository`.

Seed 3 sessions:

- Completed Reading session with 4 answers.
- Completed Learn Mini Drill session with 2 answers for Home Need attention.
- Saved Listening session with partial progress.

Use session fields:

- `id`
- `user_id`
- `practice_set_id`
- `task_type_id`
- `set_type`
- `skill`
- `mode`
- `scope`
- `title`
- `status`
- `total_questions`
- `answered_count`
- `correct_count`
- `accuracy`
- `time_spent_seconds`
- `started_at`
- `completed_at`
- `updated_at`
- `passage_title`
- `weakest_area`
- `weakest_area_accuracy`
- `was_auto_submitted`
- `progress`

Fields beyond the `SessionModel` parser are safe as raw Firestore metadata for Admin Web, but should be treated as schema extension fields until a write model is added.

Use answer fields:

- `question_id`
- `question_text`
- `user_answer`
- `correct_answer`
- `is_correct`
- `explanation`
- `why_wrong`
- `clue_phrase`
- `clue_evidence`
- `clue_mapping`
- `recommendation`
- `related_lesson_id`
- `flagged`
- `created_at`
- `updated_at`

Blueprint `errorLabel` has no `AnswerDetailModel` field; omit it from the first seed script.

### `user_progress`

Model/repository source: `ProgressRepository._progressFromMap()` reads `overall_mastery`, `study_streak`, `minutes_this_week`, `completed_sessions`, and Admin dashboard reads `averageAccuracy` camelCase only.

Seed `user_progress/demo_learner_active_uid` with fields currently read by `ProgressRepository` and `AdminDashboardRepository`:

- `uid`
- `overall_mastery`
- `study_streak`
- `minutes_this_week`
- `completed_sessions`
- `averageAccuracy`
- `updated_at`

Do not include `weekly_progress`, `mastery_trend`, or `error_summary` in the first seed script because `ProgressModel` does not formalize them and repository support is not present.

### `qa_issues`

Model source: `QaIssueModel.toFirestore()`.

Seed 1 QA issue for the invalid question.

Use fields:

- `id`
- `entity_type`
- `entity_id`
- `title`
- `description`
- `status`
- `severity`
- `validation_status`
- `created_by`
- `resolved_by`
- `created_at`
- `updated_at`
- `resolved_at`

Blueprint `message` maps to current field `description`.

### `publishing_records`

Model source: `PublishingRecordModel.toFirestore()`.

Seed 2 publishing records.

Use fields:

- `id`
- `entity_type`
- `entity_id`
- `action`
- `target_status`
- `previous_status`
- `validation_status`
- `actor_id`
- `actor_email`
- `note`
- `created_at`

Blueprint `status: success` and `createdBy` are not current fields. Capture success as `validation_status: success`, `actor_id: demo_admin_uid`, and a `note` if needed.

### `activity_logs`

Model source: `ActivityLogModel.toFirestore()`.

Seed 2 activity logs.

Use fields:

- `id`
- `actor_id`
- `actor_email`
- `action`
- `entity_type`
- `entity_id`
- `message`
- `metadata`
- `created_at`

Blueprint `description` maps to current field `message`.

### `dashboard_snapshots`

Repository source: `AdminDashboardRepository._summaryFromMap()`.

Seed `dashboard_snapshots/demo_dashboard_snapshot_today` only. Do not seed `dashboard_snapshots/latest` in the first seed script because the repository first queries latest snapshots by `createdAt`.

Use fields:

- `id`
- `total_users`
- `active_users`
- `completed_sessions`
- `average_accuracy`
- `open_qa_issues`
- `weakest_skill`
- `weakest_task_type`
- `createdAt`
- `created_at`

Important repository note: latest snapshot query orders by `createdAt`, while most admin models use `created_at`. Include `createdAt` for repository ordering and `created_at` as compatible metadata.

## 4. Document Examples

Use these examples as the canonical field naming style for the future seed script. Timestamps should be generated at seed execution time as ISO strings unless the eventual seed script uses Firestore server timestamps consistently.

### `users/demo_learner_active_uid`

```json
{
  "uid": "demo_learner_active_uid",
  "email": "learner@bandpath.demo",
  "displayName": "Alex Learner",
  "fullName": null,
  "role": "user",
  "status": "active",
  "targetBand": 7.0,
  "focusSkill": "Reading",
  "studyMinutesPerDay": 45,
  "onboardingCompleted": true,
  "createdAt": "<seed_now_iso>",
  "updatedAt": "<seed_now_iso>",
  "lastActiveAt": "<seed_now_iso>"
}
```

### `task_types/demo_task_type_tfng`

```json
{
  "id": "demo_task_type_tfng",
  "title": "True / False / Not Given",
  "skill": "Reading",
  "level": "Intermediate",
  "description": "Determine whether statements agree with, contradict, or are not mentioned in the passage.",
  "lesson_count": 12,
  "mastery": 0.42,
  "status": "published",
  "validation_status": null,
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `lessons/demo_lesson_tfng_01`

```json
{
  "id": "demo_lesson_tfng_01",
  "task_type_id": "demo_task_type_tfng",
  "title": "Understanding True vs. False",
  "subtitle": "Core concept",
  "duration_label": "8 min",
  "objective": "Distinguish between True and False with confidence.",
  "duration_minutes": 8,
  "order_index": 1,
  "status": "published",
  "validation_status": null,
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>",
  "progress": 0,
  "completed": false
}
```

### `lesson_resources/demo_resource_tfng_worked_example_01`

```json
{
  "id": "demo_resource_tfng_worked_example_01",
  "lesson_id": "",
  "task_type_id": "demo_task_type_tfng",
  "type": "worked_example",
  "title": "Exercise and stress",
  "content": "Research shows that moderate exercise three times a week significantly reduces stress levels.",
  "example_question": "Regular physical activity has no impact on stress.",
  "explanation": "The passage says exercise reduces stress, which contradicts no impact.",
  "correct_answer": "False",
  "order_index": 5,
  "status": "published",
  "validation_status": null,
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>",
  "image_base64": null
}
```

### `practice_passages/demo_passage_urban_farming`

```json
{
  "id": "demo_passage_urban_farming",
  "practice_set_id": "demo_practice_reading_passage_1_guided",
  "title": "The Future of Urban Farming",
  "passage_text": "Urban farming has evolved from a fringe concept to a mainstream movement reshaping how cities think about food production. Across the globe, rooftops, abandoned lots, and vertical structures are being transformed into productive agricultural spaces.\n\nThe economics of urban farming are compelling. Transportation costs drop dramatically when food is grown within city limits. A study by the Urban Agriculture Institute found that locally grown produce can reduce food miles by up to 96%, significantly cutting carbon emissions associated with food distribution.\n\nHowever, critics argue that urban farming cannot scale to feed entire cities. Professor Maria Chen notes that urban farms excel at supplementary production but are unlikely to replace rural farmland for staple crops.\n\nTechnology is changing these limitations. Vertical farming companies use controlled-environment agriculture to grow crops year-round, using 95% less water than conventional farming. LED lighting reduces energy costs by 40% compared to earlier systems.\n\nCommunity benefits extend beyond food production. Urban farms create green spaces, provide educational opportunities, and strengthen neighbourhood bonds.\n\nThe regulatory landscape remains complex. Some cities have begun updating planning frameworks to accommodate urban agriculture, but progress is uneven globally.",
  "paragraphs": [
    "Urban farming has evolved from a fringe concept to a mainstream movement reshaping how cities think about food production. Across the globe, rooftops, abandoned lots, and vertical structures are being transformed into productive agricultural spaces.",
    "The economics of urban farming are compelling. Transportation costs drop dramatically when food is grown within city limits. A study by the Urban Agriculture Institute found that locally grown produce can reduce food miles by up to 96%, significantly cutting carbon emissions associated with food distribution.",
    "However, critics argue that urban farming cannot scale to feed entire cities. Professor Maria Chen notes that urban farms excel at supplementary production but are unlikely to replace rural farmland for staple crops.",
    "Technology is changing these limitations. Vertical farming companies use controlled-environment agriculture to grow crops year-round, using 95% less water than conventional farming. LED lighting reduces energy costs by 40% compared to earlier systems.",
    "Community benefits extend beyond food production. Urban farms create green spaces, provide educational opportunities, and strengthen neighbourhood bonds.",
    "The regulatory landscape remains complex. Some cities have begun updating planning frameworks to accommodate urban agriculture, but progress is uneven globally."
  ],
  "status": "published",
  "validation_status": null,
  "order_index": 1,
  "image_base64": "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII=",
  "image_mime_type": "image/png",
  "image_file_name": "demo-urban-farming.png",
  "image_size_bytes": 68,
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `question_bank/demo_question_rq1`

```json
{
  "id": "demo_question_rq1",
  "skill": "Reading",
  "task_type_id": "demo_task_type_tfng",
  "question_type": "true_false",
  "difficulty": "medium",
  "status": "published",
  "validation_status": null,
  "text": "Urban farming is still considered a fringe concept by most cities.",
  "options": ["True", "False", "Not Given"],
  "correct_answer": "False",
  "hint": "Look at the opening sentence of the passage.",
  "clue_phrase": "still considered a fringe concept",
  "clue": "The first paragraph describes how urban farming has evolved.",
  "explanation": "The passage states urban farming has evolved from a fringe concept to a mainstream movement.",
  "tags": ["demo", "tfng", "urban_farming"],
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>",
  "audio_base64": null,
  "audio_mime_type": null,
  "audio_file_name": null,
  "audio_size_bytes": null
}
```

### `listening_sections/demo_listening_section_library`

```json
{
  "id": "demo_listening_section_library",
  "practice_set_id": "demo_practice_listening_part_1_guided",
  "title": "Section 1: Library Membership Enquiry",
  "transcript": "1. Librarian: Good morning, City Library. How can I help you?\n2. Caller: Hi, I'd like to enquire about getting a library membership.\n3. Librarian: Can I start with your name?\n4. Caller: Yes, it's Maria Fernandez. That's F-E-R-N-A-N-D-E-Z.\n5. Librarian: Our annual membership is 45 dollars.\n6. Caller: I can bring my driver's licence.",
  "duration_seconds": 222,
  "audio_base64": "UklGRiQAAABXQVZFZm10IBAAAAABAAEAESsAACJWAAACABAAZGF0YQAAAAA=",
  "audio_mime_type": "audio/wav",
  "audio_file_name": "demo-library-enquiry.wav",
  "audio_size_bytes": 128,
  "image_base64": null,
  "image_mime_type": null,
  "image_file_name": null,
  "image_size_bytes": null,
  "status": "published",
  "validation_status": null,
  "order_index": 1,
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `timer_configs/demo_timer_reading_exam`

```json
{
  "id": "demo_timer_reading_exam",
  "name": "Reading Exam Timer",
  "duration_minutes": 60,
  "duration_seconds": 0,
  "mode": "countdown",
  "is_active": true,
  "status": "published",
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `practice_sets/demo_practice_reading_passage_1_guided`

```json
{
  "id": "demo_practice_reading_passage_1_guided",
  "title": "Urban Farming Passage 1 Guided Practice",
  "skill": "Reading",
  "set_type": "part_practice",
  "task_type_id": "demo_task_type_tfng",
  "part": "passage_1",
  "description": "Guided Reading Passage 1 practice.",
  "status": "published",
  "mode_default": "guided",
  "timer_config_id": "",
  "duration_seconds": 0,
  "question_count": 4,
  "image_base64": null,
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `practice_set_question_links/demo_link_rq1`

```json
{
  "id": "demo_link_rq1",
  "practice_set_id": "demo_practice_reading_passage_1_guided",
  "question_id": "demo_question_rq1",
  "order_index": 1,
  "question_text": "Urban farming is still considered a fringe concept by most cities.",
  "skill": "Reading",
  "task_type_id": "demo_task_type_tfng",
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `error_labels/demo_error_paraphrase_miss`

```json
{
  "id": "demo_error_paraphrase_miss",
  "name": "Paraphrase miss",
  "description": "Learner missed a paraphrased equivalent in the passage or audio.",
  "skill": "Reading",
  "question_type": "true_false",
  "severity": "medium",
  "is_active": true,
  "status": "published",
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `review_templates/demo_review_template_tfng`

```json
{
  "id": "demo_review_template_tfng",
  "title": "TFNG Review Template",
  "skill": "Reading",
  "question_type": "true_false",
  "prompt": "Check whether the passage agrees, contradicts, or does not mention the statement.",
  "rubric": "Identify exact evidence, compare meaning, avoid outside knowledge.",
  "feedback_format": "Mistake type, evidence sentence, corrected reasoning, next lesson.",
  "status": "published",
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `error_lesson_mappings/demo_mapping_paraphrase_tfng`

```json
{
  "id": "demo_mapping_paraphrase_tfng",
  "error_label_id": "demo_error_paraphrase_miss",
  "lesson_id": "demo_lesson_tfng_01",
  "priority": 1,
  "reason": "TFNG paraphrase misses should route learners to the core True vs. False lesson.",
  "is_active": true,
  "status": "published",
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `sessions/demo_session_completed`

```json
{
  "id": "demo_session_completed",
  "user_id": "demo_learner_active_uid",
  "practice_set_id": "demo_practice_reading_passage_1_guided",
  "task_type_id": "demo_task_type_tfng",
  "set_type": "part_practice",
  "skill": "Reading",
  "mode": "guided",
  "scope": "Part practice",
  "title": "The Future of Urban Farming",
  "passage_title": "The Future of Urban Farming",
  "status": "completed",
  "total_questions": 4,
  "answered_count": 4,
  "correct_count": 1,
  "accuracy": 0.25,
  "time_spent_seconds": 872,
  "weakest_area": "True / False / Not Given",
  "weakest_area_accuracy": 33,
  "was_auto_submitted": false,
  "started_at": "<seed_started_iso>",
  "completed_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `sessions/demo_session_mini_drill_attention`

```json
{
  "id": "demo_session_mini_drill_attention",
  "user_id": "demo_learner_active_uid",
  "practice_set_id": "demo_learn_drill_reading_tfng",
  "task_type_id": "demo_task_type_tfng",
  "set_type": "mini_drill",
  "skill": "Reading",
  "mode": "guided",
  "scope": "Learn",
  "title": "TFNG Learn Mini Drill",
  "status": "completed",
  "total_questions": 2,
  "answered_count": 2,
  "correct_count": 0,
  "accuracy": 0.0,
  "time_spent_seconds": 240,
  "started_at": "<seed_started_iso>",
  "completed_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `sessions/demo_session_completed/answers/demo_answer_001`

```json
{
  "question_id": "demo_question_rq1",
  "question_text": "Urban farming is still considered a fringe concept by most cities.",
  "user_answer": "True",
  "correct_answer": "False",
  "is_correct": false,
  "explanation": "The passage states urban farming has evolved from a fringe concept to a mainstream movement.",
  "why_wrong": "The passage says urban farming has evolved from a fringe concept to a mainstream movement.",
  "clue_phrase": "still considered a fringe concept",
  "clue_evidence": "Urban farming has evolved from a fringe concept to a mainstream movement.",
  "clue_mapping": "evolved from a fringe concept means no longer fringe.",
  "recommendation": "Practice identifying time-shift language.",
  "related_lesson_id": "demo_lesson_tfng_01",
  "flagged": true,
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>"
}
```

### `user_progress/demo_learner_active_uid`

```json
{
  "uid": "demo_learner_active_uid",
  "overall_mastery": 0.52,
  "study_streak": 4,
  "minutes_this_week": 46,
  "completed_sessions": 3,
  "averageAccuracy": 72,
  "updated_at": "<seed_now_iso>"
}
```

### `qa_issues/demo_qa_issue_question_missing_explanation`

```json
{
  "id": "demo_qa_issue_question_missing_explanation",
  "entity_type": "question_bank",
  "entity_id": "demo_question_invalid",
  "title": "Question missing explanation",
  "description": "Demo invalid question is missing explanation.",
  "status": "open",
  "severity": "high",
  "validation_status": "failed",
  "created_by": "demo_admin_uid",
  "resolved_by": "",
  "created_at": "<seed_now_iso>",
  "updated_at": "<seed_now_iso>",
  "resolved_at": null
}
```

### `publishing_records/demo_publish_task_type_tfng`

```json
{
  "id": "demo_publish_task_type_tfng",
  "entity_type": "task_types",
  "entity_id": "demo_task_type_tfng",
  "action": "publish",
  "target_status": "published",
  "previous_status": "ready",
  "validation_status": "success",
  "actor_id": "demo_admin_uid",
  "actor_email": "admin@bandpath.demo",
  "note": "Published demo TFNG task type.",
  "created_at": "<seed_now_iso>"
}
```

### `activity_logs/demo_activity_update_user_status`

```json
{
  "id": "demo_activity_update_user_status",
  "actor_id": "demo_admin_uid",
  "actor_email": "admin@bandpath.demo",
  "action": "update_user_status",
  "entity_type": "users",
  "entity_id": "demo_learner_inactive_uid",
  "message": "Admin changed learner status for demo.",
  "metadata": {"from": "active", "to": "inactive"},
  "created_at": "<seed_now_iso>"
}
```

### `dashboard_snapshots/demo_dashboard_snapshot_today`

```json
{
  "id": "demo_dashboard_snapshot_today",
  "total_users": 2,
  "active_users": 1,
  "completed_sessions": 3,
  "average_accuracy": 72,
  "open_qa_issues": 1,
  "weakest_skill": "Listening",
  "weakest_task_type": "Map / Plan Labelling",
  "createdAt": "<seed_now_iso>",
  "created_at": "<seed_now_iso>"
}
```

## 5. Field Naming Notes

Use this naming matrix in the eventual seed script:

| Area | Current write naming | Notes |
| --- | --- | --- |
| `users` | camelCase | `UserModel.toMap()` writes `displayName`, `targetBand`, `studyMinutesPerDay`, `onboardingCompleted`, `createdAt`, `updatedAt`, `lastActiveAt`. |
| Content models | snake_case | `task_type_id`, `question_type`, `correct_answer`, `created_at`, `updated_at`. |
| Media fields | snake_case | Use `audio_base64`, `image_base64`, MIME/name/size snake_case where models provide them. |
| Dashboard snapshot timestamps | mixed required by repo | Repository orders by `createdAt` but summary reads snake/camel metric fields. Include `createdAt` and `created_at` or normalize repository before seeding. |
| Progress accuracy | camelCase for Admin dashboard | `AdminDashboardRepository._accuracyValue()` checks `averageAccuracy`, not `average_accuracy`. Include `averageAccuracy` in `user_progress`. |
| Review templates | `prompt` | Blueprint `template` maps to `prompt`; no `template` field in current model. |
| QA issue text | `description` | Blueprint `message` maps to `description`. |
| Publishing actor | `actor_id` | Blueprint `createdBy` maps to `actor_id`; no `created_by` in publishing model. |
| Activity text | `message` | Blueprint `description` maps to `message`. |

Do not mix camelCase and snake_case in the same document except for `users`, dashboard snapshot compatibility, or fields explicitly required by current repositories.

## 6. Dependency Order

Seed in this order when the script is later written:

1. `users`
2. `task_types`
3. `timer_configs`
4. `practice_sets`
5. `lessons`
6. `lesson_resources`
7. `practice_passages`
8. `listening_sections`
9. `question_bank`
10. `practice_set_question_links`
11. `error_labels`
12. `review_templates`
13. `error_lesson_mappings`
14. `sessions`
15. `sessions/demo_session_completed/answers`
16. `user_progress`
17. `qa_issues`
18. `publishing_records`
19. `activity_logs`
20. `dashboard_snapshots`

Dependency reasons:

- Users must exist before sessions, progress, audit actor records, QA creator fields, and admin role validation demos.
- Task types must exist before lessons, questions, practice sets, task-type resources, and publishing records.
- Practice sets must exist before passages, listening sections, and question links.
- Questions must exist before question links and answer detail records.
- Error labels and lessons must exist before error lesson mappings.
- Sessions must exist before answer subcollection documents.

## 7. Function Coverage From Seed

Admin Dashboard:

- Total learners and active learners from `users`.
- Completed sessions from `sessions`.
- Average accuracy from `user_progress.averageAccuracy`.
- Open QA issues from `qa_issues`.
- Optional snapshot from `dashboard_snapshots`.

User Management:

- Admin can view active and inactive learners.
- Role filtering covers `admin` and `user` only.
- Status demo covers `active` and `inactive`.

Content Management:

- Task type list covers Reading and Listening, multiple statuses, lesson counts, and mastery values.
- Lesson list covers published and draft states.
- Task type resources cover strategy, trap, and worked example resource types.

Practice & Exam:

- Reading practice set links a passage and 4 questions.
- Listening practice set links a listening section and 3 questions.
- Empty draft practice set drives validation/QA empty state.
- Timer configs cover Reading and Listening timed demo content, with current `countdown` mode.

Review & Error Analysis:

- Error labels cover Reading and Listening mistake categories.
- Review templates cover TFNG and listening completion feedback.
- Error lesson mappings connect error labels to recommended lessons.
- Completed session answers include correct, incorrect, flagged, and recommendation states.

Learner Progress Monitoring:

- `user_progress` covers current modeled mastery, streak, weekly minutes, completed sessions, and dashboard average accuracy.
- Completed and saved sessions cover history and in-progress state demos.

QA and Publishing:

- Invalid draft question plus QA issue covers missing explanation workflow.
- Publishing records cover publish and archive actions.
- Activity logs cover admin user status update and question creation audit events.

## 8. Validation Checklist After Seed

Use this checklist only after a future seed script is written and run in a demo Firestore project.

Pre-run validation:

- Confirm every document ID starts with `demo_`.
- Confirm no Firebase Storage import or upload is used.
- Confirm media fields are short base64 strings under `MediaLimits.firestoreBase64MaxBytes` / 716800 bytes.
- Confirm no query or index references base64 fields.
- Confirm `question_type` values match current model enum or intentionally documented Admin raw values.
- Confirm timer `mode` values match `TimerModes`.
- Confirm practice set `mode_default` values match `PracticeSetModes`.
- Confirm all timestamps use one consistent generated seed time per run.

Admin Web validation:

- Admin login user can access Admin Web routes with `role: admin` and `status: active`.
- Dashboard displays users, sessions completed, average accuracy, and open QA issues.
- User Management shows active learner and inactive learner.
- Content Management shows task types, lessons, and task-type resources with published/draft/archived statuses.
- Practice management shows Reading and Listening practice sets and linked questions.
- Reading passage renders without fetching Firebase Storage.
- Listening section renders transcript and can build a data URL from base64 audio.
- QA issue opens against `demo_question_invalid`.
- Publishing history shows publish/archive records.
- Activity log shows admin actions.
- Learner progress page displays `demo_learner_active_uid` modeled progress fields.

Firestore validation:

- Rules allow admin read/write to seeded admin collections.
- Published content is readable by signed-in learners where expected.
- Session answers are readable by admin and owning learner.
- Composite indexes in `firestore.indexes.json` support list queries for content, sessions, QA issues, publishing records, and activity logs.
- Field overrides disable indexing for base64 fields.

Rollback validation:

- Query each top-level collection for document IDs starting with `demo_`.
- Query `sessions/demo_session_completed/answers` and
  `sessions/demo_session_mini_drill_attention/answers` for answer IDs starting
  with `demo_`.
- Delete only matching demo documents.

## 9. Rollback Strategy

Rollback principle: delete only documents whose IDs begin with `demo_`.

Top-level rollback targets:

- `users`
- `task_types`
- `lessons`
- `lesson_resources`
- `question_bank`
- `practice_sets`
- `practice_passages`
- `listening_sections`
- `practice_set_question_links`
- `timer_configs`
- `sessions`
- `user_progress`
- `error_labels`
- `review_templates`
- `error_lesson_mappings`
- `publishing_records`
- `qa_issues`
- `activity_logs`
- `dashboard_snapshots`

Subcollection rollback targets:

- `sessions/demo_session_completed/answers/demo_answer_001`
- `sessions/demo_session_completed/answers/demo_answer_002`
- `sessions/demo_session_completed/answers/demo_answer_003`
- `sessions/demo_session_completed/answers/demo_answer_004`

Future rollback script should:

- Delete answer subcollections before deleting parent sessions.
- Never delete non-`demo_` user data.
- Never rely on title/email matching as the primary delete condition.
- Log every deleted path.
- Support dry-run mode.

## 10. Resolved Decisions

All previous open questions are resolved for the first seed script. The script should use current schema/model fields and the mappings in `Schema Decisions for Seed Script`.

Resolved outcomes:

1. Store question types as current enum values: `true_false`, `multiple_choice`, and `short_answer`.
2. Store guided practice sets as `mode_default: guided`.
3. Store exam-style timer configs as `mode: countdown` and omit unsupported timer fields.
4. Store task-type learning content as `lesson_resources`, not as unsupported `lessons.steps` fields; keep `lesson_id` empty for new resources.
5. Link questions, passages, and listening sections through `practice_set_id`; omit unsupported link-level `passage_id` and `section_id`.
6. Omit unsupported answer error label fields; use review explanation fields already parsed by `AnswerDetailModel`.
7. Seed only currently read progress fields for the first script.
8. Seed dashboard snapshots with `createdAt` for repository ordering and `created_at` as compatible metadata.
9. Do not seed `dashboard_snapshots/latest` for the first script.
10. Use `validation_status: success` and `note` for publishing results; do not seed unsupported `status`.

Current readiness conclusion:

`READY_TO_WRITE_SEED_SCRIPT`

Reason: there are no remaining blockers for a first demo seed script if it follows the model-compatible mappings documented in this plan. No schema expansion is required for the first seed.
