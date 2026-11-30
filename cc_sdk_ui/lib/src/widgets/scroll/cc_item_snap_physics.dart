import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Lets a fling run as far as it would freely, then rests on a whole item of
/// [itemWidth].
///
/// ```dart
/// ListView(physics: const CcItemSnapPhysics(120), itemExtent: 120)
/// ```
class CcItemSnapPhysics extends ScrollPhysics {
  const CcItemSnapPhysics(this.itemWidth, {super.parent});

  final double itemWidth;

  /// Share of its speed a fling keeps after one second: higher runs further.
  static const double _drag = 0.135;

  /// Below this speed (logical px per second) it just springs into place.
  static const double _flingSpeed = 100;

  @override
  CcItemSnapPhysics applyTo(ScrollPhysics? ancestor) =>
      CcItemSnapPhysics(itemWidth, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    // Past an end: the parent brings it back.
    if (position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final free = FrictionSimulation(_drag, position.pixels, velocity).finalX;
    final target = ((free / itemWidth).round() * itemWidth).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final distance = target - position.pixels;
    if (distance.abs() < tolerance.distance) return null;
    if (velocity.abs() > _flingSpeed && velocity.sign == distance.sign) {
      return FrictionSimulation.through(
        position.pixels,
        target,
        velocity,
        velocity.sign * tolerance.velocity,
      );
    }
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}
