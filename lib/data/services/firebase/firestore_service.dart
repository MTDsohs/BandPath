import 'package:cloud_firestore/cloud_firestore.dart';

enum FirestoreBatchOperationType { set, update, delete }

class FirestoreDocument {
  const FirestoreDocument({
    required this.id,
    required this.path,
    required this.data,
  });

  final String id;
  final String path;
  final Map<String, dynamic> data;
}

class FirestoreQueryFilter {
  const FirestoreQueryFilter({
    required this.field,
    this.isEqualTo,
    this.isNotEqualTo,
    this.isLessThan,
    this.isLessThanOrEqualTo,
    this.isGreaterThan,
    this.isGreaterThanOrEqualTo,
    this.arrayContains,
    this.arrayContainsAny,
    this.whereIn,
    this.whereNotIn,
    this.isNull,
  });

  final String field;
  final Object? isEqualTo;
  final Object? isNotEqualTo;
  final Object? isLessThan;
  final Object? isLessThanOrEqualTo;
  final Object? isGreaterThan;
  final Object? isGreaterThanOrEqualTo;
  final Object? arrayContains;
  final Iterable<Object?>? arrayContainsAny;
  final Iterable<Object?>? whereIn;
  final Iterable<Object?>? whereNotIn;
  final bool? isNull;
}

class FirestoreOrderBy {
  const FirestoreOrderBy(this.field, {this.descending = false});

  final String field;
  final bool descending;
}

class FirestoreBatchOperation {
  const FirestoreBatchOperation.set({
    required this.collection,
    required this.id,
    required this.data,
    this.merge = true,
  }) : type = FirestoreBatchOperationType.set,
       path = null;

  const FirestoreBatchOperation.setPath({
    required this.path,
    required this.data,
    this.merge = true,
  }) : type = FirestoreBatchOperationType.set,
       collection = null,
       id = null;

  const FirestoreBatchOperation.update({
    required this.collection,
    required this.id,
    required this.data,
  }) : type = FirestoreBatchOperationType.update,
       merge = true,
       path = null;

  const FirestoreBatchOperation.updatePath({
    required this.path,
    required this.data,
  }) : type = FirestoreBatchOperationType.update,
       collection = null,
       id = null,
       merge = true;

  const FirestoreBatchOperation.delete({
    required this.collection,
    required this.id,
  }) : type = FirestoreBatchOperationType.delete,
       data = null,
       merge = true,
       path = null;

  const FirestoreBatchOperation.deletePath({required this.path})
    : type = FirestoreBatchOperationType.delete,
      collection = null,
      id = null,
      data = null,
      merge = true;

  final FirestoreBatchOperationType type;
  final String? collection;
  final String? id;
  final String? path;
  final Map<String, dynamic>? data;
  final bool merge;
}

class FirestoreService {
  FirestoreService() : _db = FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Object serverTimestamp() => FieldValue.serverTimestamp();

  Future<void> setDocument({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
    bool merge = true,
  }) {
    return _db
        .collection(collection)
        .doc(id)
        .set(data, SetOptions(merge: merge));
  }

  Future<Map<String, dynamic>?> getDocument({
    required String collection,
    required String id,
  }) async {
    final snapshot = await _db.collection(collection).doc(id).get();
    return snapshot.data();
  }

  Future<void> updateDocument({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
  }) {
    return _db.collection(collection).doc(id).update(data);
  }

  Future<void> deleteDocument({
    required String collection,
    required String id,
  }) {
    return _db.collection(collection).doc(id).delete();
  }

  Future<void> saveBase64FileDocument({
    required String collection,
    required String id,
    required Map<String, dynamic> fileData,
    Map<String, dynamic> additionalData = const {},
    bool merge = true,
  }) {
    return setDocument(
      collection: collection,
      id: id,
      data: {...additionalData, ...fileData},
      merge: merge,
    );
  }

  Future<Map<String, dynamic>?> getBase64FileDocument({
    required String collection,
    required String id,
  }) {
    return getDocument(collection: collection, id: id);
  }

  Future<void> setDocumentByPath({
    required String path,
    required Map<String, dynamic> data,
    bool merge = true,
  }) {
    return _db.doc(path).set(data, SetOptions(merge: merge));
  }

  Future<Map<String, dynamic>?> getDocumentByPath(String path) async {
    final snapshot = await _db.doc(path).get();
    return snapshot.data();
  }

  Future<void> updateDocumentByPath({
    required String path,
    required Map<String, dynamic> data,
  }) {
    return _db.doc(path).update(data);
  }

  Future<void> deleteDocumentByPath(String path) {
    return _db.doc(path).delete();
  }

  Future<List<Map<String, dynamic>>> getCollection(
    String collection, {
    List<FirestoreQueryFilter> filters = const [],
    List<FirestoreOrderBy> orderBy = const [],
    int? limit,
  }) async {
    final snapshot =
        await _buildQuery(
          collection: collection,
          filters: filters,
          orderBy: orderBy,
          limit: limit,
        ).get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  Future<List<FirestoreDocument>> queryDocuments(
    String collection, {
    List<FirestoreQueryFilter> filters = const [],
    List<FirestoreOrderBy> orderBy = const [],
    int? limit,
  }) async {
    final snapshot =
        await _buildQuery(
          collection: collection,
          filters: filters,
          orderBy: orderBy,
          limit: limit,
        ).get();

    return snapshot.docs.map(_toFirestoreDocument).toList();
  }

  Stream<List<Map<String, dynamic>>> streamCollection(
    String collection, {
    List<FirestoreQueryFilter> filters = const [],
    List<FirestoreOrderBy> orderBy = const [],
    int? limit,
  }) {
    return _buildQuery(
      collection: collection,
      filters: filters,
      orderBy: orderBy,
      limit: limit,
    ).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => doc.data()).toList(),
    );
  }

  Stream<List<FirestoreDocument>> streamDocuments(
    String collection, {
    List<FirestoreQueryFilter> filters = const [],
    List<FirestoreOrderBy> orderBy = const [],
    int? limit,
  }) {
    return _buildQuery(
      collection: collection,
      filters: filters,
      orderBy: orderBy,
      limit: limit,
    ).snapshots().map(
      (snapshot) => snapshot.docs.map(_toFirestoreDocument).toList(),
    );
  }

  Future<void> commitBatch(List<FirestoreBatchOperation> operations) async {
    final batch = _db.batch();

    for (final operation in operations) {
      final docRef = _documentReferenceFor(operation);

      switch (operation.type) {
        case FirestoreBatchOperationType.set:
          batch.set(
            docRef,
            operation.data ?? <String, dynamic>{},
            SetOptions(merge: operation.merge),
          );
          break;
        case FirestoreBatchOperationType.update:
          batch.update(docRef, operation.data ?? <String, dynamic>{});
          break;
        case FirestoreBatchOperationType.delete:
          batch.delete(docRef);
          break;
      }
    }

    await batch.commit();
  }

  Future<T> runTransaction<T>(
    Future<T> Function(FirestoreTransactionContext transaction) action,
  ) {
    return _db.runTransaction((transaction) {
      return action(FirestoreTransactionContext._(_db, transaction));
    });
  }

  Query<Map<String, dynamic>> _buildQuery({
    required String collection,
    required List<FirestoreQueryFilter> filters,
    required List<FirestoreOrderBy> orderBy,
    required int? limit,
  }) {
    Query<Map<String, dynamic>> query = _db.collection(collection);

    for (final filter in filters) {
      query = query.where(
        filter.field,
        isEqualTo: filter.isEqualTo,
        isNotEqualTo: filter.isNotEqualTo,
        isLessThan: filter.isLessThan,
        isLessThanOrEqualTo: filter.isLessThanOrEqualTo,
        isGreaterThan: filter.isGreaterThan,
        isGreaterThanOrEqualTo: filter.isGreaterThanOrEqualTo,
        arrayContains: filter.arrayContains,
        arrayContainsAny: filter.arrayContainsAny,
        whereIn: filter.whereIn,
        whereNotIn: filter.whereNotIn,
        isNull: filter.isNull,
      );
    }

    for (final order in orderBy) {
      query = query.orderBy(order.field, descending: order.descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return query;
  }

  DocumentReference<Map<String, dynamic>> _documentReferenceFor(
    FirestoreBatchOperation operation,
  ) {
    if (operation.path != null) return _db.doc(operation.path!);
    return _db.collection(operation.collection!).doc(operation.id!);
  }

  FirestoreDocument _toFirestoreDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return FirestoreDocument(
      id: doc.id,
      path: doc.reference.path,
      data: doc.data(),
    );
  }
}

class FirestoreTransactionContext {
  FirestoreTransactionContext._(this._db, this._transaction);

  final FirebaseFirestore _db;
  final Transaction _transaction;

  Future<Map<String, dynamic>?> getDocument({
    required String collection,
    required String id,
  }) async {
    final snapshot = await _transaction.get(_db.collection(collection).doc(id));
    return snapshot.data();
  }

  Future<Map<String, dynamic>?> getDocumentByPath(String path) async {
    final snapshot = await _transaction.get(_db.doc(path));
    return snapshot.data();
  }

  void setDocument({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
    bool merge = true,
  }) {
    _transaction.set(
      _db.collection(collection).doc(id),
      data,
      SetOptions(merge: merge),
    );
  }

  void setDocumentByPath({
    required String path,
    required Map<String, dynamic> data,
    bool merge = true,
  }) {
    _transaction.set(_db.doc(path), data, SetOptions(merge: merge));
  }

  void updateDocument({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
  }) {
    _transaction.update(_db.collection(collection).doc(id), data);
  }

  void updateDocumentByPath({
    required String path,
    required Map<String, dynamic> data,
  }) {
    _transaction.update(_db.doc(path), data);
  }

  void deleteDocument({required String collection, required String id}) {
    _transaction.delete(_db.collection(collection).doc(id));
  }

  void deleteDocumentByPath(String path) {
    _transaction.delete(_db.doc(path));
  }
}
