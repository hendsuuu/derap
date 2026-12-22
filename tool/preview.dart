import 'dart:io';

/// Joins the scenes of `preview_scenes_test.dart` into the preview video.
///
///     flutter test tool/preview_scenes_test.dart
///     dart run tool/preview.dart
///
/// Needs ffmpeg. Optional arguments: folder with the scenes, output folder.
Future<void> main(List<String> args) async {
  final scenes = args.isNotEmpty ? args[0] : 'build/preview';
  final out = args.length > 1 ? args[1] : 'docs/preview';
  const fade = .35;

  final clips = [
    for (final name in const ['1-splash', '2-home', '3-session', '4-analytics', '5-dark'])
      '$scenes/$name.mkv',
  ];

  // Every clip starts [fade] seconds before the one in front of it ends.
  final graph = StringBuffer();
  var last = '0:v';
  var length = await _seconds(clips.first);
  for (var i = 1; i < clips.length; i++) {
    graph.write(
      '[$last][$i:v]xfade=transition=fade:duration=$fade:offset=${length - fade}[x$i];',
    );
    last = 'x$i';
    length += await _seconds(clips[i]) - fade;
  }

  Directory(out).createSync(recursive: true);
  final video = '$out/derap-preview.mp4';
  await _ffmpeg([
    for (final clip in clips) ...['-i', clip],
    ...[
      '-filter_complex',
      '$graph[$last]scale=out_color_matrix=bt709:out_range=tv,format=yuv420p[v]',
    ],
    ...[
      '-map',
      '[v]',
      '-c:v',
      'libx264',
      '-preset',
      'veryslow',
      '-crf',
      '20',
      '-tune',
      'animation',
    ],
    ...['-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709'],
    ...['-movflags', '+faststart', video],
  ]);

  // GitHub plays a picture in a README, but no video from the repository.
  await _ffmpeg([
    ...['-i', video],
    ...['-vf', 'fps=24,scale=960:-2:flags=lanczos:in_color_matrix=bt709,format=bgra'],
    ...['-c:v', 'libwebp_anim', '-quality', '75', '-compression_level', '5', '-loop', '0'],
    '$out/derap-preview.webp',
  ]);

  for (final still in const ['cover', 'session', 'analytics', 'dark']) {
    await _ffmpeg(['-i', '$scenes/$still.png', '-quality', '88', '$out/$still.webp']);
  }
  stdout.writeln('${length.toStringAsFixed(1)} s in $out');
}

Future<double> _seconds(String clip) async {
  final result = await Process.run('ffprobe', [
    ...['-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', clip],
  ]);
  if (result.exitCode != 0) throw StateError('$clip: ${result.stderr}');
  return double.parse((result.stdout as String).trim());
}

Future<void> _ffmpeg(List<String> args) async {
  final process = await Process.start('ffmpeg', [
    ...['-y', '-loglevel', 'error', ...args],
  ], mode: ProcessStartMode.inheritStdio);
  if (await process.exitCode case final code when code != 0) {
    throw ProcessException('ffmpeg', args, 'failed', code);
  }
}
