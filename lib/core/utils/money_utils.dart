class MoneyUtils {
  MoneyUtils._();

  static String formatPaise(int paise) {
    final isNegative = paise < 0;
    final absoluteValue = paise.abs();

    final rupees = absoluteValue ~/ 100;
    final decimal = absoluteValue % 100;

    final formattedRupees = _formatIndianNumber(rupees);

    return '${isNegative ? '-' : ''}₹$formattedRupees.${decimal.toString().padLeft(2, '0')}';
  }

  static String _formatIndianNumber(int value) {
    final number = value.toString();

    if (number.length <= 3) return number;

    final lastThree = number.substring(number.length - 3);
    final remaining = number.substring(0, number.length - 3);

    final groups = <String>[];

    for (int i = remaining.length; i > 0; i -= 2) {
      final start = i - 2 < 0 ? 0 : i - 2;
      groups.insert(0, remaining.substring(start, i));
    }

    return '${groups.join(',')},$lastThree';
  }
}
