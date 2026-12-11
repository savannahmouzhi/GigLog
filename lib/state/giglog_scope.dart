import 'package:flutter/material.dart';
import 'giglog_state.dart';

/// Provides [GigLogState] down the widget tree using Flutter's built-in
/// [InheritedNotifier] with zero external package dependencies.
class GigLogScope extends InheritedNotifier<GigLogState> {
  const GigLogScope({
    super.key,
    required GigLogState state,
    required super.child,
  }) : super(notifier: state);

  static GigLogState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<GigLogScope>();
    assert(scope != null, 'No GigLogScope found in widget tree.');
    return scope!.notifier!;
  }

  static GigLogState read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<GigLogScope>();
    assert(element != null, 'No GigLogScope found in widget tree.');
    return (element!.widget as GigLogScope).notifier!;
  }
}
