import 'package:intl/intl.dart';

class TimeUtils {
  static String formatLocal(DateTime utc) {
    final local = utc.toLocal();
    final fmt = DateFormat('EEE, MMM d • HH:mm');
    return fmt.format(local);
  }

  static bool isUpcoming(DateTime utc) => utc.isAfter(DateTime.now().toUtc());
}
