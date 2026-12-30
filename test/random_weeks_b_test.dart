import 'package:flutter_test/flutter_test.dart';

import 'random_weeks.dart';

void main() {
  for (var seed = 4; seed < 8; seed++) {
    test('random weeks, seed $seed', () => randomWeeks(seed));
  }
}
