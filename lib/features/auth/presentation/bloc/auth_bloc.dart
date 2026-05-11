import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository? repository;
  final LoginUseCase? loginUseCase;
  final RegisterUseCase? registerUseCase;
  final LogoutUseCase? logoutUseCase;

  AuthBloc({
    this.repository,
    this.loginUseCase,
    this.registerUseCase,
    this.logoutUseCase,
  }) : super(AuthInitial()) {
    on<AuthStateChecked>(_onAuthStateChecked);
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<ForgotPasswordRequested>(_onForgotPasswordRequested);
  }

  Future<void> _onAuthStateChecked(
    AuthStateChecked event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    if (repository == null) {
      emit(AuthUnauthenticated());
      return;
    }
    final result = await repository!.checkAuthState();
    result.fold(
      (failure) => emit(AuthUnauthenticated()),
      (user) {
        if (user != null) {
          emit(AuthAuthenticated(user));
        } else {
          emit(AuthUnauthenticated());
        }
      },
    );
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    if (loginUseCase == null) {
       emit(const AuthError("Authentication not properly initialized"));
       return;
    }
    final result = await loginUseCase!(event.email, event.password);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    if (registerUseCase == null) {
       emit(const AuthError("Authentication not properly initialized"));
       return;
    }
    final result = await registerUseCase!(
      name: event.name,
      email: event.email,
      specialty: event.specialty,
      institution: event.institution,
      password: event.password,
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    if (logoutUseCase == null) {
       emit(AuthUnauthenticated());
       return;
    }
    await logoutUseCase!();
    emit(AuthUnauthenticated());
  }

  Future<void> _onForgotPasswordRequested(
    ForgotPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    if (repository == null) {
       emit(const AuthError("Authentication not properly initialized"));
       return;
    }
    final result = await repository!.forgotPassword(event.email);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(PasswordResetEmailSent()),
    );
  }
}
