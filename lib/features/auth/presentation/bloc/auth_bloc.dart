import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../data/repositories/supabase_auth_repository.dart';

// ═══════════════════════════════════════════════════════════
//  EVENTS
// ═══════════════════════════════════════════════════════════

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String emailOrUsername;
  final String password;

  const AuthLoginRequested({
    required this.emailOrUsername,
    required this.password,
  });

  @override
  List<Object?> get props => [emailOrUsername, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String fullName;
  final String username;
  final String email;
  final String password;

  const AuthRegisterRequested({
    required this.fullName,
    required this.username,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [fullName, username, email, password];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthResetPasswordRequested extends AuthEvent {
  final String email;

  const AuthResetPasswordRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

// ═══════════════════════════════════════════════════════════
//  STATES
// ═══════════════════════════════════════════════════════════

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserEntity user;

  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthResetPasswordSuccess extends AuthState {}

// ═══════════════════════════════════════════════════════════
//  BLOC
// ═══════════════════════════════════════════════════════════

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;

  UserEntity? _currentUser;
  UserEntity? get currentUser => _currentUser;

  AuthBloc({
    GetCurrentUserUseCase? getCurrentUserUseCase,
    LoginUseCase? loginUseCase,
    RegisterUseCase? registerUseCase,
    LogoutUseCase? logoutUseCase,
    ResetPasswordUseCase? resetPasswordUseCase,
  })  : getCurrentUserUseCase = getCurrentUserUseCase ?? GetCurrentUserUseCase(SupabaseAuthRepository()),
        loginUseCase = loginUseCase ?? LoginUseCase(SupabaseAuthRepository()),
        registerUseCase = registerUseCase ?? RegisterUseCase(SupabaseAuthRepository()),
        logoutUseCase = logoutUseCase ?? LogoutUseCase(SupabaseAuthRepository()),
        resetPasswordUseCase = resetPasswordUseCase ?? ResetPasswordUseCase(SupabaseAuthRepository()),
        super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthResetPasswordRequested>(_onResetPasswordRequested);
  }

  /// Cek session persisten saat app dibuka
  /// Jika ada session valid di Supabase Auth → ambil profil → AuthAuthenticated
  /// Jika tidak ada session → AuthUnauthenticated
  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    // Beri waktu SDK menyelesaikan restore session
    await Future.delayed(const Duration(milliseconds: 500));

    final user = await getCurrentUserUseCase.call();
    if (user != null && user.isActive) {
      _currentUser = user;
      emit(AuthAuthenticated(user));
    } else {
      _currentUser = null;
      emit(AuthUnauthenticated());
    }
  }

  /// Login via Supabase Auth (mendukung email ATAU username)
  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final user = await loginUseCase.call(
      event.emailOrUsername,
      event.password,
    );

    if (user != null) {
      _currentUser = user;
      emit(AuthAuthenticated(user));
    } else {
      emit(const AuthError('Email/username atau password salah'));
      emit(AuthUnauthenticated());
    }
  }

  /// Register via Supabase Auth + simpan profil
  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final user = await registerUseCase.call(
      fullName: event.fullName,
      username: event.username,
      email: event.email,
      password: event.password,
    );

    if (user != null) {
      _currentUser = user;
      emit(AuthAuthenticated(user));
    } else {
      emit(const AuthError('Gagal mendaftar. Email atau username mungkin sudah digunakan.'));
      emit(AuthUnauthenticated());
    }
  }

  /// Logout via Supabase Auth
  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await logoutUseCase.call();
    _currentUser = null;
    emit(AuthUnauthenticated());
  }

  /// Reset Password via Supabase Auth (kirim email reset sungguhan)
  Future<void> _onResetPasswordRequested(
    AuthResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final success = await resetPasswordUseCase.call(event.email);

    if (success) {
      emit(AuthResetPasswordSuccess());
    } else {
      emit(const AuthError('Gagal mengirim email reset password'));
      emit(AuthUnauthenticated());
    }
  }
}
