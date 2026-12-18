import '../../l10n/generated/app_strings.dart';

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  AuthService(this.s);
  final AppStrings s;

  /// Временная имитация входа до подключения backend.
  /// Сценарии для демонстрации:
  /// - error@...       -> "Извините, сервис сейчас недоступен"
  /// - notUnique@...   -> "Такая почта уже существует"
  /// - Любой другой корректный email и валидный пароль -> успешный вход
  Future<void> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(seconds: 2));

    final normalized = email.trim().toLowerCase();

    if (normalized.startsWith('error@')) {
      throw AuthException(s.authUnavailable);
    }

    if (normalized.startsWith('notunique@')) {
      throw AuthException(s.authDuplicate);
    }
  }

  /// Временная имитация регистрации до подключения backend.
  Future<void> register({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 2));

    final normalized = email.trim().toLowerCase();

    if (normalized.startsWith('error@')) {
      throw AuthException(s.authUnavailable);
    }

    if (normalized.startsWith('notunique@')) {
      throw AuthException(s.authDuplicate);
    }
  }
}

class AuthValidators {
  /// Проверка email (как в стандартных формах Google)
  static String? validateEmail(String? value, AppStrings s) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return s.authEmailRequired;
    }
    if (trimmed.contains(' ')) {
      return s.authEmailSpace;
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(trimmed)) {
      return s.onboardingInvalidEmail;
    }
    return null;
  }

  /// Проверка пароля в стиле Google:
  /// минимум 8 символов, хотя бы 1 заглавная, 1 строчная, 1 цифра и 1 спецсимвол
  static String? validatePassword(String? value, AppStrings s) {
    if (value == null || value.isEmpty) {
      return s.authPasswordRequired;
    }
    if (value.length < 8) {
      return s.authLength;
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return s.authUpper;
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return s.authLower;
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return s.authDigit;
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\\[\]]').hasMatch(value)) {
      return s.authSymbol;
    }
    return null;
  }
}
