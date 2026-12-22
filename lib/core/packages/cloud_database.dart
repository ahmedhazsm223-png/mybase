// The ONLY file that imports cloud_firestore.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mybase/core/result/result.dart';

/// A document: its id and its fields.
typedef CloudDoc = ({String id, Map<String, dynamic> data});

/// A filter for [CloudDatabase.list]: field, operator, value.
/// Operators: ==, !=, <, <=, >, >=, contains.
typedef CloudWhere = (String field, String op, Object? value);

/// A cloud database of collections and documents, used with paths like
/// "users/abc/orders".
abstract interface class CloudDatabase {
  Future<Result<CloudDoc?>> get(String collection, String id);
  Future<Result<List<CloudDoc>>> list(
    String collection, {
    List<CloudWhere> where,
    String? orderBy,
    bool descending,
    int? limit,
  });

  /// Creates with a new id and returns it.
  Future<Result<String>> add(String collection, Map<String, dynamic> data);

  /// Writes the document (merge = keep fields not in [data]).
  Future<Result<void>> set(
    String collection,
    String id,
    Map<String, dynamic> data, {
    bool merge,
  });
  Future<Result<void>> update(
    String collection,
    String id,
    Map<String, dynamic> data,
  );
  Future<Result<void>> delete(String collection, String id);

  /// Live updates of one document / a collection.
  Stream<CloudDoc?> watch(String collection, String id);
  Stream<List<CloudDoc>> watchList(
    String collection, {
    List<CloudWhere> where,
    String? orderBy,
    bool descending,
    int? limit,
  });

  /// Put in [data] to save the server's time.
  Object get serverTime;
}

class FirestoreDatabase implements CloudDatabase {
  FirestoreDatabase([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Object get serverTime => FieldValue.serverTimestamp();

  static CloudDoc _of(DocumentSnapshot<Map<String, dynamic>> d) => (
    id: d.id,
    data: d.data() ?? const {},
  );

  Query<Map<String, dynamic>> _query(
    String collection,
    List<CloudWhere> where,
    String? orderBy,
    bool descending,
    int? limit,
  ) {
    Query<Map<String, dynamic>> q = _db.collection(collection);
    for (final (field, op, value) in where) {
      q = switch (op) {
        '==' => q.where(field, isEqualTo: value),
        '!=' => q.where(field, isNotEqualTo: value),
        '<' => q.where(field, isLessThan: value),
        '<=' => q.where(field, isLessThanOrEqualTo: value),
        '>' => q.where(field, isGreaterThan: value),
        '>=' => q.where(field, isGreaterThanOrEqualTo: value),
        'contains' => q.where(field, arrayContains: value),
        _ => throw ArgumentError('Unknown operator $op'),
      };
    }
    if (orderBy != null) q = q.orderBy(orderBy, descending: descending);
    if (limit != null) q = q.limit(limit);
    return q;
  }

  @override
  Future<Result<CloudDoc?>> get(String collection, String id) =>
      Result.guard(() async {
        final d = await _db.collection(collection).doc(id).get();
        return d.exists ? _of(d) : null;
      });

  @override
  Future<Result<List<CloudDoc>>> list(
    String collection, {
    List<CloudWhere> where = const [],
    String? orderBy,
    bool descending = false,
    int? limit,
  }) => Result.guard(
    () async =>
        (await _query(collection, where, orderBy, descending, limit).get()).docs
            .map(_of)
            .toList(),
  );

  @override
  Future<Result<String>> add(String collection, Map<String, dynamic> data) =>
      Result.guard(() async => (await _db.collection(collection).add(data)).id);

  @override
  Future<Result<void>> set(
    String collection,
    String id,
    Map<String, dynamic> data, {
    bool merge = false,
  }) => Result.guard(
    () =>
        _db.collection(collection).doc(id).set(data, SetOptions(merge: merge)),
  );

  @override
  Future<Result<void>> update(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) => Result.guard(() => _db.collection(collection).doc(id).update(data));

  @override
  Future<Result<void>> delete(String collection, String id) =>
      Result.guard(() => _db.collection(collection).doc(id).delete());

  @override
  Stream<CloudDoc?> watch(String collection, String id) => _db
      .collection(collection)
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? _of(d) : null);

  @override
  Stream<List<CloudDoc>> watchList(
    String collection, {
    List<CloudWhere> where = const [],
    String? orderBy,
    bool descending = false,
    int? limit,
  }) => _query(
    collection,
    where,
    orderBy,
    descending,
    limit,
  ).snapshots().map((s) => s.docs.map(_of).toList());
}
