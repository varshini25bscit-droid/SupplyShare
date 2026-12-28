import 'dart:async';

/// Coalesces rapid consecutive calls into a single delayed execution.
class Debouncer {
  Debouncer({this.delay = const Duration(milliseconds: 180)});

  final Duration delay;
  Timer? _timer;

  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
