// lib/utils/call_duration_formatter.dart
class CallDurationFormatter {
  CallDurationFormatter._();

  static String format(Duration duration) {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  static String fromSeconds(int totalSeconds) {
    return format(Duration(seconds: totalSeconds));
  }
}

