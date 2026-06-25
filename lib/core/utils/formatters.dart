import 'package:intl/intl.dart';

class Formatters {
  static String date(DateTime value) {
    return DateFormat('dd MMM yyyy').format(value);
  }

  static String dateTime(DateTime value) {
    return DateFormat('dd MMM yyyy, HH:mm').format(value);
  }
}