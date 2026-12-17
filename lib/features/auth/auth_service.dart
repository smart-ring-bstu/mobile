class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  /// Временная имитация входа до подключения backend.
  /// Сценарии для демонстрации:
  /// - error@...       -> "Извините, сервис сейчас недоступен"
  /// - notUnique@...   -> "Такая почта уже существует"
  /// - Любой другой корректный email и валидный пароль -> успешный вход
  Future<void> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 2));

    final normalized = email.trim().toLowerCase();

    if (normalized.startsWith('error@')) {
      throw const AuthException(
        'Извините, сервис сейчас недоступен. Попробуйте позже.',
      );
    }

    if (normalized.startsWith('notunique@')) {
      throw const AuthException(
        'Такая почта уже существует в системе.',
      );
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
      throw const AuthException(
        'Извините, сервис сейчас недоступен. Попробуйте позже.',
      );
    }

    if (normalized.startsWith('notunique@')) {
      throw const AuthException(
        'Такая почта уже существует.',
      );
    }
  }
}

class AuthValidators {
  /// Проверка email (как в стандартных формах Google)
  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Введите адрес электронной почты';
    }
    if (trimmed.contains(' ')) {
      return 'Email не должен содержать пробелы';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Введите корректный email (например, name@gmail.com)';
    }
    return null;
  }

  /// Проверка пароля в стиле Google:
  /// минимум 8 символов, хотя бы 1 заглавная, 1 строчная, 1 цифра и 1 спецсимвол
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Введите пароль';
    }
    if (value.length < 8) {
      return 'Минимум 8 символов';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Добавьте хотя бы одну заглавную букву (A-Z)';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Добавьте хотя бы одну строчную букву (a-z)';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Добавьте хотя бы одну цифру (0-9)';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\\[\]]').hasMatch(value)) {
      return 'Добавьте хотя бы один спецсимвол (!@#\$%^&*)';
    }
    return null;
  }
}