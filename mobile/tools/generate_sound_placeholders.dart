// Genera WAV placeholder (tonos simples). MP3 si hay ffmpeg en PATH.
// Ejecutar: dart run tools/generate_sound_placeholders.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

void main() {
  final out = Directory('assets/sounds/default');
  out.createSync(recursive: true);

  const presets = <(String, double, List<(double, double)>, String)>[
    ('quest_accept', 0.45, [(440, 0.0), (660, 0.12), (880, 0.22)], 'sword'),
    ('quest_approved', 0.9, [(523, 0.0), (659, 0.15), (784, 0.3), (1047, 0.5)], 'fanfare'),
    ('redemption_request', 0.35, [(880, 0.0), (1100, 0.08), (880, 0.16)], 'coins'),
    ('redemption_fulfilled', 0.7, [(392, 0.0), (494, 0.2), (587, 0.4), (784, 0.55)], 'gift'),
    ('achievement_unlock', 1.0, [(330, 0.0), (415, 0.2), (523, 0.4), (659, 0.6), (880, 0.75)], 'trophy'),
    ('button_tap', 0.12, [(1200, 0.0)], 'click'),
  ];

  stdout.writeln('Generando sonidos en ${out.path}');
  final hasFfmpeg = _which('ffmpeg') != null;

  for (final (name, duration, freqs, style) in presets) {
    final samples = _generateTone(duration, freqs, style);
    final wav = File('${out.path}/$name.wav');
    wav.writeAsBytesSync(_encodeWav(samples));
    stdout.writeln('  + ${wav.uri.pathSegments.last}');
    final mp3 = File('${out.path}/$name.mp3');
    if (_toMp3(wav, mp3)) {
      stdout.writeln('  + ${mp3.uri.pathSegments.last} (ffmpeg)');
    } else if (!hasFfmpeg) {
      stdout.writeln('    (sin ffmpeg: solo WAV; la app también acepta .wav)');
    }
  }

  File('${out.path}/README_SONIDOS.txt').writeAsStringSync('''
Placeholders generados por tools/generate_sound_placeholders.dart
Licencia: dominio público / uso libre en el proyecto.
Reemplaza con MP3 de tu diseñador (mismo nombre).
Crédito opcional si usas pack Kenney: kenney.nl (CC0)
''');

  stdout.writeln('Listo.');
}

const _sampleRate = 44100;

List<double> _generateTone(
  double duration,
  List<(double freq, double start)> freqs,
  String style,
) {
  final n = (duration * _sampleRate).round();
  final samples = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    final t = i / _sampleRate;
    final env = _envelope(t, duration, style);
    var val = 0.0;
    for (final (freq, start) in freqs) {
      if (t >= start) {
        final phase = 2 * math.pi * freq * (t - start);
        if (style == 'coins') {
          val += 0.35 * math.sin(phase) * (0.7 + 0.3 * math.sin(phase * 0.5));
        } else if (style == 'click') {
          val += 0.5 * math.sin(phase) * math.exp(-(t - start) * 40);
        } else {
          val += 0.28 * math.sin(phase);
        }
      }
    }
    if (style == 'sword') {
      val += 0.08 * math.sin(2 * math.pi * 1800 * t) * math.exp(-t * 8);
    }
    samples[i] = val.clamp(-1.0, 1.0) * env;
  }
  return samples;
}

double _envelope(double t, double duration, String style) {
  if (t >= duration) return 0;
  const attack = 0.02;
  final release = style == 'click' ? 0.04 : 0.15;
  if (t < attack) return t / attack;
  if (t > duration - release) return math.max(0, (duration - t) / release);
  return 1;
}

Uint8List _encodeWav(List<double> samples) {
  final dataLen = samples.length * 2;
  final buf = ByteData(44 + dataLen);
  void writeStr(int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      buf.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  writeStr(0, 'RIFF');
  buf.setUint32(4, 36 + dataLen, Endian.little);
  writeStr(8, 'WAVE');
  writeStr(12, 'fmt ');
  buf.setUint32(16, 16, Endian.little);
  buf.setUint16(20, 1, Endian.little);
  buf.setUint16(22, 1, Endian.little);
  buf.setUint32(24, _sampleRate, Endian.little);
  buf.setUint32(28, _sampleRate * 2, Endian.little);
  buf.setUint16(32, 2, Endian.little);
  buf.setUint16(34, 16, Endian.little);
  writeStr(36, 'data');
  buf.setUint32(40, dataLen, Endian.little);

  var o = 44;
  for (final s in samples) {
    buf.setInt16(o, (s * 32767 * 0.85).round().clamp(-32768, 32767), Endian.little);
    o += 2;
  }
  return buf.buffer.asUint8List();
}

String? _which(String cmd) {
  final path = Platform.environment['PATH'] ?? '';
  final sep = Platform.isWindows ? ';' : ':';
  for (final dir in path.split(sep)) {
    final file = File('$dir${Platform.pathSeparator}$cmd${Platform.isWindows ? '.exe' : ''}');
    if (file.existsSync()) return file.path;
  }
  return null;
}

bool _toMp3(File wav, File mp3) {
  final ffmpeg = _which('ffmpeg');
  if (ffmpeg == null) return false;
  try {
    final result = Process.runSync(ffmpeg, [
      '-y',
      '-i',
      wav.path,
      '-codec:a',
      'libmp3lame',
      '-qscale:a',
      '4',
      mp3.path,
    ]);
    return result.exitCode == 0 && mp3.existsSync();
  } catch (_) {
    return false;
  }
}
