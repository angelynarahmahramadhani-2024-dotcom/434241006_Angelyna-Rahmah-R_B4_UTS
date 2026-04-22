import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

class DateFormatter {
  static String format(DateTime date) {
    return DateFormat('dd MMM yyyy, HH:mm').format(date);
  }

  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  static String relative(DateTime date) {
    return timeago.format(date, locale: 'id');
  }

  static String formatFull(DateTime date) {
    return DateFormat('EEEE, dd MMMM yyyy HH:mm', 'id_ID').format(date);
  }
}
