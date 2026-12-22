import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/icons.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// Space to leave above page content: the status bar, or a sensible margin
/// where there is none.
double topInset(BuildContext context) => math.max(MediaQuery.paddingOf(context).top, 20);

double bottomInset(BuildContext context) => MediaQuery.paddingOf(context).bottom;

extension Navigation on BuildContext {
  Future<void> open(Widget page) =>
      Navigator.of(this).push(MaterialPageRoute<void>(builder: (_) => page));

  /// Shown by the few controls that have no screen in this sample.
  void notInSample(String what) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$what belum tersedia di versi contoh ini.')));
}

/// Small secondary text.
class Sub extends StatelessWidget {
  const Sub(this.text, {super.key, this.color, this.align});

  final String text;
  final Color? color;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    style: Type.body(13, color: color ?? context.palette.ink2),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final title = Semantics(header: true, child: Text(text, style: Type.section));
    if (trailing == null) return title;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 12,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: title),
        Flexible(child: trailing!),
      ],
    );
  }
}

class CardBox extends StatelessWidget {
  const CardBox({super.key, required this.child, this.onTap, this.padding = 16});

  final Widget child;
  final VoidCallback? onTap;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
    return onTap == null ? box : Pressable(onTap: onTap, radius: 20, child: box);
  }
}

/// The red pill. One per screen, for the thing the screen is about.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.text, {super.key, required this.onTap, this.icon, this.height = 56});

  final String text;
  final VoidCallback onTap;
  final IconShape? icon;
  final double height;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    radius: height / 2,
    child: Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: context.palette.cta,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          if (icon != null) AppIcon(icon!, size: 20, color: Palette.onStrong),
          Flexible(
            child: Text(text, style: Type.body(16, weight: 700, color: Palette.onStrong)),
          ),
        ],
      ),
    ),
  );
}

/// The compact red start button with only a play mark.
class StartButton extends StatelessWidget {
  const StartButton({
    super.key,
    required this.label,
    required this.onTap,
    this.width = 64,
    this.height = 48,
  });

  final String label;
  final VoidCallback onTap;
  final double width, height;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: label,
    radius: height / 2,
    child: Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.palette.cta,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: const AppIcon(AppIcons.play, size: 20, color: Palette.onStrong),
    ),
  );
}

/// A round button with an icon, at least 44 points across.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 44,
    this.iconSize = 22,
    this.stroke = 2,
    this.background,
    this.color,
  });

  final IconShape icon;
  final String label;
  final VoidCallback? onTap;
  final double size, iconSize, stroke;
  final Color? background, color;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: label,
    radius: size / 2,
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: AppIcon(icon, size: iconSize, stroke: stroke, color: color),
    ),
  );
}

/// Two or three options in a pill, one of them raised.
class Segmented extends StatelessWidget {
  const Segmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: p.fill, borderRadius: BorderRadius.circular(26)),
      child: Row(
        children: [
          for (final (i, option) in options.indexed)
            Expanded(
              child: Pressable(
                onTap: () => onSelect(i),
                selected: i == selected,
                radius: 22,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selected ? p.card : p.card.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(
                    option,
                    textAlign: TextAlign.center,
                    style: Type.body(14, weight: i == selected ? 650 : 400),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A horizontal measure: a filled bar on a quiet track.
class Meter extends StatelessWidget {
  const Meter({
    super.key,
    required this.value,
    required this.color,
    this.height = 14,
    this.delay = 0,
    this.track = true,
  });

  final double value;
  final Color color;
  final double height;
  final int delay;

  /// Off for comparisons between rows, where the bar length is the message.
  final bool track;

  @override
  Widget build(BuildContext context) {
    final bar = TweenAnimationBuilder(
      tween: Tween<double>(end: value.clamp(0, 1)),
      duration: const Duration(milliseconds: 500),
      curve: kEase,
      builder: (context, width, _) => Play(
        ms: delay + 700,
        builder: (context, clock, _) => FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: width * clock.at(delay, 700),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
            ),
          ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: Container(
        height: height,
        clipBehavior: track ? Clip.antiAlias : Clip.none,
        decoration: BoxDecoration(
          color: track ? context.palette.fill : null,
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: SizedBox.expand(child: bar),
      ),
    );
  }
}

/// Icon or name, bar, value. Used for sports and heart rate zones.
class MeterRow extends StatelessWidget {
  const MeterRow({
    super.key,
    required this.name,
    required this.value,
    required this.text,
    required this.color,
    this.icon,
  });

  final String name;
  final double value;
  final String text;
  final Color color;
  final IconShape? icon;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      spacing: 10,
      children: [
        if (icon != null) AppIcon(icon!, size: 20, color: context.palette.ink2),
        SizedBox(
          width: icon == null ? 88 : 80,
          child: Text(name, style: Type.body(14)),
        ),
        Expanded(
          child: Meter(value: value, color: color, track: false),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 58),
          child: Text(text, textAlign: TextAlign.right, style: Type.figure(18)),
        ),
      ],
    ),
  );
}

/// A row with a hairline under it, at least [minHeight] tall.
class LineRow extends StatelessWidget {
  const LineRow({
    super.key,
    required this.children,
    this.onTap,
    this.minHeight = 60,
    this.last = false,
    this.spacing = 14,
  });

  final List<Widget> children;
  final VoidCallback? onTap;
  final double minHeight;
  final bool last;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final row = Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: last
          ? null
          : BoxDecoration(
              border: Border(bottom: BorderSide(color: context.palette.line)),
            ),
      child: Row(spacing: spacing, children: children),
    );
    return onTap == null
        ? MergeSemantics(child: row)
        : Pressable(onTap: onTap, radius: 8, child: row);
  }
}

/// A name over a quiet second line.
class TwoLines extends StatelessWidget {
  const TwoLines(this.title, this.detail, {super.key, this.weight = 600});

  final String title, detail;
  final double weight;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 1,
    children: [
      Text(title, style: Type.body(15, weight: weight)),
      Sub(detail),
    ],
  );
}

/// A big number over its caption.
class StatBlock extends StatelessWidget {
  const StatBlock(this.value, this.label, {super.key, this.size = 26, this.captionColor});

  final String value, label;
  final double size;
  final Color? captionColor;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        // A number never breaks over two lines; it shrinks instead.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: Type.figure(size)),
        ),
        Sub(label, color: captionColor),
      ],
    ),
  );
}

/// Three numbers side by side in one card.
class StatCard extends StatelessWidget {
  const StatCard(this.stats, {super.key, this.size = 26});

  final List<(String, String)> stats;
  final double size;

  @override
  Widget build(BuildContext context) => CardBox(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        for (final (value, label) in stats)
          Expanded(child: StatBlock(value, label, size: size)),
      ],
    ),
  );
}

/// Colour key under a chart.
class LegendDot extends StatelessWidget {
  const LegendDot(
    this.text, {
    super.key,
    required this.color,
    this.square = false,
    this.outline,
  });

  final String text;
  final Color color;
  final bool square;
  final Color? outline;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          border: outline == null ? null : Border.all(color: outline!),
          borderRadius: BorderRadius.circular(square ? 3 : 5),
        ),
      ),
      Text(text, style: Type.body(12, color: context.palette.ink2)),
    ],
  );
}

/// Matches the status bar icons to what is behind them.
class StatusBar extends StatelessWidget {
  const StatusBar({super.key, this.onDark, required this.child});

  /// Null follows the theme.
  final bool? onDark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = onDark ?? Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: const Color(0x00000000),
      ),
      child: child,
    );
  }
}

/// A page opened from another one: back button, title, scrolling content.
class SubPage extends StatelessWidget {
  const SubPage({
    super.key,
    required this.title,
    required this.children,
    this.spacing = 14,
    this.footer,
  });

  final String title;
  final List<Widget> children;
  final double spacing;

  /// Stays at the bottom while the content scrolls.
  final Widget? footer;

  @override
  Widget build(BuildContext context) => StatusBar(
    child: Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(10, topInset(context) + 4, 20, 8),
            child: Row(
              spacing: 8,
              children: [
                RoundButton(
                  icon: AppIcons.back,
                  iconSize: 24,
                  label: 'Kembali',
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Semantics(header: true, child: Text(title, style: Type.title(28))),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                footer == null ? 32 + bottomInset(context) : 24,
              ),
              itemCount: children.length,
              separatorBuilder: (_, _) => SizedBox(height: spacing),
              itemBuilder: (_, i) => children[i],
            ),
          ),
          if (footer != null)
            Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottomInset(context)),
              child: footer,
            ),
        ],
      ),
    ),
  );
}
