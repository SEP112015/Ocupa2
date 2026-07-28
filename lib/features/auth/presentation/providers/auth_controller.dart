import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/core/storage/token_storage.dart';
import 'package:ocupa2_app/features/auth/data/models/auth_session.dart';
import 'package:ocupa2_app/features/auth/data/services/auth_service.dart';
import 'package:ocupa2_app/features/auth/presentation/providers/auth_state.dart';

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthState> {
  late final AuthService _authService;
  late final TokenStorage _tokenStorage;

  @override
  AuthState build() {
    _authService = AuthService();
    _tokenStorage = TokenStorage();
    return const AuthState();
  }

  Future<void> bootstrap() async {
    state = const AuthState(status: AuthStatus.loading);

    final token = await _tokenStorage.readToken();

    if (token == null || token.isEmpty) {
      state = const AuthState(status: AuthStatus.unauthenticated);
      return;
    }

    try {
      final user = await _authService.getCurrentUser();

      state = AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(token: token, tokenType: 'Bearer', user: user),
      );
    } catch (_) {
      await _tokenStorage.deleteToken();
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login({required String email, required String password}) async {
    state = const AuthState(status: AuthStatus.loading);

    try {
      final session = await _authService.login(
        email: email,
        password: password,
      );

      await _tokenStorage.saveToken(session.token);

      state = AuthState(status: AuthStatus.authenticated, session: session);

      return true;
    } on ApiException catch (error) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: error.message,
      );
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String firstName,
    required String lastName,
    required String password,
    required String referralMatricula,
  }) async {
    state = const AuthState(status: AuthStatus.loading);

    try {
      final session = await _authService.register(
        email: email,
        firstName: firstName,
        lastName: lastName,
        password: password,
        referralMatricula: referralMatricula,
      );

      await _tokenStorage.saveToken(session.token);

      state = AuthState(status: AuthStatus.authenticated, session: session);

      return true;
    } on ApiException catch (error) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: error.message,
      );
      return false;
    }
  }

  Future<bool> requestTemporaryPassword({
    required String email,
    required String referralMatricula,
  }) async {
    state = const AuthState(status: AuthStatus.loading);

    try {
      await _authService.forgotPassword(
        email: email,
        referralMatricula: referralMatricula,
      );

      state = const AuthState(status: AuthStatus.unauthenticated);
      return true;
    } on ApiException catch (error) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: error.message,
      );
      return false;
    }
  }

  Future<bool> completeProfile({
    required String firstName,
    required String lastName,
    required String cedula,
    required String gender,
    required String birthDate,
  }) async {
    final currentSession = state.session;

    if (currentSession == null) {
      state = const AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: 'La sesión no está disponible.',
      );
      return false;
    }

    state = AuthState(status: AuthStatus.loading, session: currentSession);

    try {
      final user = await _authService.updateProfile(
        firstName: firstName,
        lastName: lastName,
        cedula: cedula,
        gender: gender,
        birthDate: birthDate,
      );

      state = AuthState(
        status: AuthStatus.authenticated,
        session: currentSession.copyWith(user: user),
      );

      return true;
    } on ApiException catch (error) {
      state = AuthState(
        status: AuthStatus.authenticated,
        session: currentSession,
        errorMessage: error.message,
      );
      return false;
    }
  }

  Future<bool> changePassword(String password) async {
    final currentSession = state.session;

    if (currentSession == null) {
      return false;
    }

    state = AuthState(status: AuthStatus.loading, session: currentSession);

    try {
      await _authService.changePassword(password: password);

      state = AuthState(
        status: AuthStatus.authenticated,
        session: currentSession,
      );
      return true;
    } on ApiException catch (error) {
      state = AuthState(
        status: AuthStatus.authenticated,
        session: currentSession,
        errorMessage: error.message,
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _tokenStorage.deleteToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
