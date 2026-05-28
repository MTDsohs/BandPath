import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static String percent(num value) => '${(value * 100).round()}%';

  static String date(DateTime value, {String pattern = 'dd/MM/yyyy'}) {
    return DateFormat(pattern).format(value);
  }
}
