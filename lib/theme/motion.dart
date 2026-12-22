import 'package:material_ui/material_ui.dart';

/// The one curve in the app: quick off the line, soft landing.
const kEase = Cubic(.22, .8, .3, 1);

/// Elapsed time of a chart entrance, read per element so that a single
/// controller can stagger many marks.
class Clock {
  const Clock(this.ms);

  /// Everything already in its final place.
  static const done = Clock(double.infinity);

  final double ms;

  /// Eased progress of an element that starts at [delay] and runs [duration].
  double at(num delay, num duration) =>
      ms.isInfinite ? 1 : kEase.transform(((ms - delay) / duration).clamp(0, 1).toDouble());
}

/// Plays an entrance once, when the widget first scrolls into view.
///
/// Changing [replay] runs it again. With reduced motion switched on in the
/// system settings the child appears in its final state.
class Play extends StatefulWidget {
  const Play({
    super.key,
    required this.ms,
    required this.builder,
    this.replay,
    this.child,
  });

  final int ms;
  final Object? replay;
  final Widget Function(BuildContext context, Clock clock, Widget? child) builder;
  final Widget? child;

  @override
  State<Play> createState() => _PlayState();
}

class _PlayState extends State<Play>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.ms),
  );
  ScrollPosition? _scroll;
  bool _started = false;
  bool _still = false;

  /// Keeps finished charts from replaying when they scroll back in.
  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_started || _still) return;
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll != _scroll) {
      _scroll?.removeListener(_checkSoon);
      _scroll = scroll?..addListener(_checkSoon);
    }
    _checkSoon();
  }

  /// A scroll position reports its change before the new layout, so the check
  /// waits for the frame that shows it.
  void _checkSoon() => WidgetsBinding.instance.addPostFrameCallback((_) => _startIfVisible());

  void _startIfVisible() {
    if (!mounted || _started) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    // Measured inside the app rather than the window, so that an app shown in
    // a frame behaves the same.
    final app = Navigator.maybeOf(context, rootNavigator: true)?.context.findRenderObject();
    final top = box.localToGlobal(Offset.zero, ancestor: app).dy;
    if (top > MediaQuery.sizeOf(context).height * .94) return;
    _started = true;
    _scroll?.removeListener(_checkSoon);
    _controller.forward();
  }

  @override
  void didUpdateWidget(Play old) {
    super.didUpdateWidget(old);
    if (old.replay != widget.replay && _started) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _scroll?.removeListener(_checkSoon);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_still) return widget.builder(context, Clock.done, widget.child);
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => widget.builder(
        context,
        _controller.isCompleted ? Clock.done : Clock(_controller.value * widget.ms),
        child,
      ),
    );
  }
}

/// Fades a card in while it settles ten pixels upwards.
class Rise extends StatelessWidget {
  const Rise({super.key, this.delay = 0, required this.child});

  final int delay;
  final Widget child;

  @override
  Widget build(BuildContext context) => Play(
    ms: delay + 380,
    child: child,
    builder: (context, clock, child) {
      final t = clock.at(delay, 380);
      return Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 10 * (1 - t)), child: child),
      );
    },
  );
}
