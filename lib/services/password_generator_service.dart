import 'dart:math';

class PasswordGeneratorService {
  static String generatePassword({
    required int length,
    bool includeUppercase = true,
    bool includeLowercase = true,
    bool includeNumbers = true,
    bool includeSymbols = true,
  }) {
    const upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const lower = 'abcdefghijklmnopqrstuvwxyz';
    const numbers = '0123456789';
    const symbols = '!@#%^&*()_-+=<>?/[]{}|';

    final chars = StringBuffer();
    if (includeUppercase) chars.write(upper);
    if (includeLowercase) chars.write(lower);
    if (includeNumbers) chars.write(numbers);
    if (includeSymbols) chars.write(symbols);

    if (chars.isEmpty) {
      return '';
    }

    final random = Random();
    return List.generate(
      length,
      (_) => chars.toString()[random.nextInt(chars.length)],
    ).join();
  }
}
