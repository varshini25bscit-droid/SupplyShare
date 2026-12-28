import 'package:flutter_test/flutter_test.dart';

import 'package:supplyshare/services/debouncer.dart';

void main() {
  test('Debouncer coalesces rapid calls into a single execution', () async {
    final debouncer = Debouncer(delay: const Duration(milliseconds: 50));
    var calls = 0;

    debouncer.run(() => calls++);
    debouncer.run(() => calls++);
    debouncer.run(() => calls++);

    expect(calls, 0);
    await Future<void>.delayed(const Duration(milliseconds: 90));
    expect(calls, 1);

    debouncer.dispose();
  });
}
