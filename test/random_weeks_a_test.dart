import 'package:flutter_test/flutter_test.dart';

import 'random_weeks.dart';

void main() {
  for (var seed = 0; seed < 4; seed++) {
    test('random weeks, seed $seed', () => randomWeeks(seed));
  }
}
