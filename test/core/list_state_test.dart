import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';

void main() {
  test('ListState starts empty, not loading and without an error', () {
    const state = ListState<String>();

    expect(state.items, isEmpty);
    expect(state.isLoading, false);
    expect(state.error, null);
  });

  test('ListState keeps the values it is given', () {
    const state = ListState(items: ['a'], isLoading: true, error: 'Oops');

    expect(state.items, ['a']);
    expect(state.isLoading, true);
    expect(state.error, 'Oops');
  });
}
