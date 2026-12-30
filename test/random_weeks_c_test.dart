import 'package:flutter_test/flutter_test.dart';

import 'random_weeks.dart';

void main() {
  for (var seed = 8; seed < 12; seed++) {
    test('random weeks, seed $seed', () => randomWeeks(seed));
  }
}
