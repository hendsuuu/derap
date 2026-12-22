import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../charts/column_charts.dart';
import '../charts/line_chart.dart';
import '../charts/painting.dart';
import '../data/models.dart';
import '../data/sample_data.dart';
import '../theme/format.dart';
import '../theme/icons.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/common.dart';
import '../widgets/svg_path.dart';

/// One session in full. Runs get a route and a pace chart.
class ActivityPage extends StatefulWidget {
  const ActivityPage(this.activity, {super.key});

  final Activity activity;

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  late int _split = widget.activity.splits.length - 1;

  @override
  Widget build(BuildContext context) {
    final p = context.palette, a = widget.activity;
    void share() => context.notInSample('Bagikan');
    return StatusBar(
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            if (a.hasRoute)
              _RouteMap(onShare: share)
            else
              Padding(
                padding: EdgeInsets.fromLTRB(10, topInset(context) + 4, 10, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RoundButton(
                      icon: AppIcons.back,
                      iconSize: 24,
                      label: 'Kembali',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    RoundButton(
                      icon: AppIcons.share,
                      iconSize: 20,
                      label: 'Bagikan',
                      onTap: share,
                    ),
                  ],
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 32 + bottomInset(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Semantics(header: true, child: Text(a.title, style: Type.title(32))),
                      Sub(a.date),
                    ],
                  ),
                  _stats(a.stats),
                  if (a.splits.length > 1) _pace(a.splits),
                  _zones(p, a.zones),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      const SectionTitle('Catatan'),
                      Text(a.note, style: Type.body(15, color: p.ink2)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stats(List<Stat> stats) => Column(
    spacing: 20,
    children: [
      for (var i = 0; i < stats.length; i += 2)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            for (final stat in stats.skip(i).take(2))
              Expanded(child: StatBlock(stat.value, stat.label, size: 44)),
            if (i + 1 == stats.length) const Spacer(),
          ],
        ),
    ],
  );

  Widget _pace(List<int> splits) {
    final fast = splits.reduce(math.min), slow = splits.reduce(math.max);
    return CardBox(
      child: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const SectionTitle(
              'Pace per kilometer',
              trailing: Sub('makin atas makin cepat', align: TextAlign.right),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 8,
              children: [
                Text(pace(splits[_split]), style: Type.figure(30)),
                Sub('km ${_split + 1}'),
              ],
            ),
            LineChart(
              // Fewer seconds is faster, so the scale is flipped.
              values: [for (final s in splits) -s.toDouble()],
              low: -slow - 6,
              high: -fast + 5,
              grid: [-slow - 5, -(slow + fast) / 2, -fast + 4],
              height: 120,
              // Lines each point up with its label below.
              sidePadding: box.maxWidth / splits.length / 2,
              color: context.palette.graph,
              markerColor: context.palette.accent,
              selected: _split,
              onSelect: (i) => setState(() => _split = i),
              label: 'Pace per kilometer. Km ${_split + 1}, ${pace(splits[_split])}',
            ),
            ColumnLabels(
              [for (var i = 1; i <= splits.length; i++) '$i'],
              selected: _split,
            ),
          ],
        ),
      ),
    );
  }

  Widget _zones(Palette p, List<int> zones) {
    final longest = zones.reduce(math.max);
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          const SectionTitle('Zona detak jantung'),
          for (final (i, minutes) in zones.indexed)
            MeterRow(
              name: Sample.zoneNames[i],
              value: minutes / longest,
              text: '$minutes mnt',
              color: p.zones[i],
            ),
        ],
      ),
    );
  }
}

class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.onShare});

  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      height: 320,
      child: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: 'Peta rute lari mengelilingi kawasan GBK',
              child: Play(
                ms: 1100,
                builder: (context, clock, _) => CustomPaint(
                  painter: _RoutePainter(clock.at(0, 1100), p),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: topInset(context) + 8,
            child: RoundButton(
              icon: AppIcons.back,
              label: 'Kembali',
              background: p.card,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
          Positioned(
            right: 16,
            top: topInset(context) + 8,
            child: RoundButton(
              icon: AppIcons.share,
              iconSize: 20,
              label: 'Bagikan',
              background: p.card,
              onTap: onShare,
            ),
          ),
        ],
      ),
    );
  }
}

/// A drawn map, so that the sample needs no map service.
class _RoutePainter extends CustomPainter {
  _RoutePainter(this.t, this.palette);

  final double t;
  final Palette palette;

  static final _parks = parseSvgPath(
    'M-10 210 88 196 120 330H-10ZM258 -10H400V92L300 104ZM304 214 400 200V330H288Z',
  );
  static final _roads = parseSvgPath('M-10 64 400 20M70 -10 128 330M-10 286 400 250');
  static final _lanes = parseSvgPath(
    'M250 -10 310 330M-10 150 110 138M290 150 400 134M150 40 164 0M190 330 184 268',
  );
  static final _route = parseSvgPath(
    'M96 268C92 240 82 196 78 160 74 118 84 74 128 62 172 52 236 40 268 46 294 52 300 92 '
    '306 128 312 166 326 226 306 244 280 262 200 268 160 262 118 254 112 210 114 170 116 118 '
    '148 76 202 76 254 76 284 112 286 158 288 206 254 238 206 240 182 240 168 238 158 230',
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = palette.fill);
    // Drawn 390 wide; wider screens zoom in around the middle.
    final scale = math.max(size.width / 390, size.height / 320);
    canvas
      ..translate((size.width - 390 * scale) / 2, (size.height - 320 * scale) / 2)
      ..scale(scale);

    RRect block(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

    canvas
      ..drawPath(_parks, Paint()..color = palette.park)
      ..drawPath(_roads, strokePaint(palette.card, 12))
      ..drawPath(_lanes, strokePaint(palette.card, 7))
      ..drawRRect(block(138, 92, 126, 128, 63), Paint()..color = palette.card)
      ..drawRRect(block(160, 112, 82, 88, 41), Paint()..color = palette.heat[1])
      ..drawRRect(block(174, 128, 54, 56, 27), Paint()..color = palette.heat[0]);
    paintLabel(
      canvas,
      'GBK',
      const Offset(201, 156),
      Type.body(12, weight: 600, color: palette.ink, height: 1.2),
      align: 0,
      centerVertically: true,
    );

    canvas
      ..drawPath(partOf(_route, t), strokePaint(palette.accent, 5))
      ..drawCircle(const Offset(96, 268), 10, Paint()..color = palette.accent)
      ..drawCircle(const Offset(96, 268), 6, Paint()..color = palette.card);
    final arrived = ((t - .95) * 20).clamp(0.0, 1.0);
    canvas
      ..drawCircle(const Offset(158, 230), 9.5 * arrived, Paint()..color = palette.card)
      ..drawCircle(const Offset(158, 230), 6.5 * arrived, Paint()..color = palette.accent);
  }

  @override
  bool shouldRepaint(_RoutePainter old) => old.t != t || old.palette != palette;
}
