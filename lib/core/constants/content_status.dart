class ContentStatus {
  ContentStatus._();

  static const String draft = 'draft';
  static const String inReview = 'in_review';
  static const String ready = 'ready';
  static const String published = 'published';
  static const String archived = 'archived';

  static const List<String> values = [
    draft,
    inReview,
    ready,
    published,
    archived,
  ];
}
