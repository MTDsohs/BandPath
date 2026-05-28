import 'firestore_collections.dart';

class FirestorePaths {
  FirestorePaths._();

  static String user(String uid) => '${FirestoreCollections.users}/$uid';

  static String session(String sessionId) =>
      '${FirestoreCollections.sessions}/$sessionId';

  static String sessionAnswers(String sessionId) =>
      '${session(sessionId)}/answers';

  static String userProgress(String uid) =>
      '${FirestoreCollections.userProgress}/$uid';

  static String userTaskMastery(String uid, String taskTypeId) =>
      '${userProgress(uid)}/${FirestoreCollections.taskMastery}/$taskTypeId';

  static String learningGoal(String uid) =>
      '${FirestoreCollections.learningGoals}/$uid';

  static String taskType(String taskTypeId) =>
      '${FirestoreCollections.taskTypes}/$taskTypeId';

  static String lesson(String lessonId) =>
      '${FirestoreCollections.lessons}/$lessonId';

  static String lessonResource(String resourceId) =>
      '${FirestoreCollections.lessonResources}/$resourceId';

  static String question(String questionId) =>
      '${FirestoreCollections.questionBank}/$questionId';

  static String practiceSet(String setId) =>
      '${FirestoreCollections.practiceSets}/$setId';

  static String practicePassage(String passageId) =>
      '${FirestoreCollections.practicePassages}/$passageId';

  static String listeningSection(String sectionId) =>
      '${FirestoreCollections.listeningSections}/$sectionId';

  static String timerConfig(String configId) =>
      '${FirestoreCollections.timerConfigs}/$configId';
}
