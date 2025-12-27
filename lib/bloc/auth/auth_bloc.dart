import 'package:e_commercee_app/bloc/auth/auth_event.dart';
import 'package:e_commercee_app/bloc/auth/auth_state.dart';
import 'package:e_commercee_app/services/storage_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LoginRequested>(_onLoginRequested);
    on<SignupRequested>(_onSignupRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<UpdateProfile>(_onUpdateProfile);
  }

  void _onCheckAuthStatus(CheckAuthStatus event, Emitter<AuthState> emit) {
    final isLoggedIn = StorageService.isLoggedIn();
    if (isLoggedIn) {
      final user = StorageService.getCurrentUser();
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(Unauthenticated());
      }
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final user = StorageService.getUserByEmail(event.email);

      if (user == null) {
        emit(const AuthError('No account found with this email'));
        return;
      }

      if (!StorageService.checkPassword(event.email, event.password)) {
        emit(const AuthError('Incorrect password'));
        return;
      }

      await StorageService.updateUserLoginTime(event.email);
      final updatedUser = StorageService.getUserByEmail(event.email);

      if (updatedUser != null) {
        await StorageService.saveUser(updatedUser);
        emit(Authenticated(updatedUser));
      }
    } catch (e) {
      emit(AuthError('Login failed: ${e.toString()}'));
    }
  }

  Future<void> _onSignupRequested(
    SignupRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final success = await StorageService.registerUser(
        event.name,
        event.email,
        event.password,
      );

      if (!success) {
        emit(const AuthError('User with this email already exists'));
        return;
      }

      final user = StorageService.getUserByEmail(event.email);
      if (user != null) {
        await StorageService.saveUser(user);
        emit(Authenticated(user));
      }
    } catch (e) {
      emit(AuthError('Signup failed: ${e.toString()}'));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await StorageService.logout();
    emit(Unauthenticated());
  }

  Future<void> _onUpdateProfile(
    UpdateProfile event,
    Emitter<AuthState> emit,
  ) async {
    if (state is Authenticated) {
      try {
        final currentUser = (state as Authenticated).user;
        final updatedUser = currentUser.copyWith(
          name: event.name,
          phone: event.phone,
          address: event.address,
        );

        await StorageService.updateUser(updatedUser);
        await StorageService.saveUser(updatedUser);
        emit(Authenticated(updatedUser));
      } catch (e) {
        emit(AuthError('Failed to update profile: ${e.toString()}'));
      }
    }
  }
}
