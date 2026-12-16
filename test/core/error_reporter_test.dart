import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/core/services/analytics_service.dart';
import 'package:nosmoke/core/services/error_reporter.dart';

class _Spy extends NoAnalytics {
  final events = <(String, Map<String, Object>)>[];

  @override
  void log(String event, [Map<String, Object> params = const {}]) =>
      events.add((event, params));
}

void main() {
  test('sends the type and the place, never the message', () {
    final spy = _Spy();
    ErrorReporter(spy).report(
      const FormatException('секрет из дневника'),
      StackTrace.fromString(
        '#0 foo (dart:core)\n#1 load (package:nosmoke/a.dart:10:3)',
      ),
    );
    final (event, params) = spy.events.single;
    expect(event, Ev.appError);
    expect(params['type'], 'FormatException');
    expect(params['at'], 'load (package:nosmoke/a.dart:10:3)');
    expect(params.toString(), isNot(contains('секрет')));
  });

  test('stops after a few errors per launch', () {
    final spy = _Spy();
    final r = ErrorReporter(spy);
    for (var i = 0; i < 50; i++) {
      r.report(StateError('x'), null);
    }
    expect(spy.events, hasLength(ErrorReporter.maxPerLaunch));
  });
}
