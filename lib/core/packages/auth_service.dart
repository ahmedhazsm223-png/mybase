// The ONLY file that imports firebase_auth.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mybase/core/result/result.dart';

/// The signed-in user, without Firebase types.
typedef AppUser = ({String id, String? email, String? name, String? photoUrl});

/// Sign in / sign up / sign out.
abstract interface class AuthService {
  AppUser? get currentUser;

  /// Emits the user on sign-in and null on sign-out.
  Stream<AppUser?> get userChanges;

  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  });
  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
    String? name,
  });
  Future<Result<void>> resetPassword(String email);
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService([FirebaseAuth? auth])
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  static AppUser? _of(User? u) =>
      u == null
          ? null
          : (
            id: u.uid,
            email: u.email,
            name: u.displayName,
            photoUrl: u.photoURL,
          );

  @override
  AppUser? get currentUser => _of(_auth.currentUser);

  @override
  Stream<AppUser?> get userChanges => _auth.authStateChanges().map(_of);

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) => _guard(
    () async =>
        _of(
          (await _auth.signInWithEmailAndPassword(
            email: email.trim(),
            password: password,
          )).user,
        )!,
  );

  @override
  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
    String? name,
  }) => _guard(() async {
    final c = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (name != null) await c.user!.updateDisplayName(name);
    await c.user!.reload();
    return _of(_auth.currentUser)!;
  });

  @override
  Future<Result<void>> resetPassword(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> signOut() => _auth.signOut();

  static Future<Result<T>> _guard<T>(Future<T> Function() job) => Result.guard(
    job,
    onError:
        (e) => Failure(
          e is FirebaseAuthException
              ? _message(e.code)
              : 'Something went wrong.',
          error: e,
        ),
  );

  static String _message(String code) => switch (code) {
    'invalid-email' => 'This email is not valid.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Wrong email or password.',
    'email-already-in-use' => 'This email already has an account.',
    'weak-password' => 'The password is too weak (6+ characters).',
    'too-many-requests' => 'Too many tries. Wait a little and try again.',
    'network-request-failed' => 'No internet connection.',
    _ => 'Sign-in failed ($code).',
  };
}
