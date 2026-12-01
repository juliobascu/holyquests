// Genera PNG placeholder con zonas marcadas para el diseñador.
// Ejecutar: dart run tools/generate_skin_placeholders.dart
import 'dart:io';

import 'package:image/image.dart' as img;

void main() {
  final out = Directory('assets/skins/default');
  out.createSync(recursive: true);

  _fullScreen(
    out,
    'background.png',
    1080,
    1920,
    bg: _c(26, 15, 46),
    accent: _c(120, 80, 180),
    title: 'background.png',
    hint: 'Fondo Diario del Heroe',
  );
  _fullScreen(
    out,
    'background_parent.png',
    1080,
    1920,
    bg: _c(18, 22, 38),
    accent: _c(180, 140, 60),
    title: 'background_parent.png',
    hint: 'Fondo Salón Real (padre)',
  );
  _board(out, 'guild_board.png', 900, 700);
  _parchment(out, 'parchment.png', 800, 300, completed: false);
  _parchment(out, 'parchment_completed.png', 800, 300, completed: true);
  _parchment(out, 'parchment_detail.png', 900, 1100, completed: false, large: true);
  _pin(out, 'pin.png', 80, 80);
  _frame(out, 'hero_frame.png', 200, 260);
  _panel(out, 'hud_panel.png', 900, 220, 'hud_panel.png', 'Stats XP / monedas');
  _panel(out, 'parent_panel.png', 900, 1200, 'parent_panel.png', 'Panel principal padre');
  _button(out, 'button_primary.png', 600, 120, primary: true);
  _button(out, 'button_secondary.png', 600, 120, primary: false);

  stdout.writeln('Listo: ${out.path}');
}

img.Color _c(int r, int g, int b, [int a = 255]) => img.ColorRgba8(r, g, b, a);

void _label(img.Image image, String text, int x, int y, {bool small = false}) {
  img.drawString(
    image,
    text,
    font: small ? img.arial14 : img.arial24,
    x: x,
    y: y,
    color: _c(240, 220, 170),
  );
}

void _fullScreen(
  Directory dir,
  String name,
  int w,
  int h, {
  required img.Color bg,
  required img.Color accent,
  required String title,
  required String hint,
}) {
  final image = img.Image(width: w, height: h);
  img.fill(image, color: bg);
  for (var y = 0; y < h; y += 80) {
    img.drawLine(
      image,
      x1: 0,
      y1: y,
      x2: w,
      y2: y,
      color: img.ColorRgba8(
        accent.r.toInt(),
        accent.g.toInt(),
        accent.b.toInt(),
        18,
      ),
    );
  }
  final top = (h * 0.12).round();
  final bottom = (h * 0.88).round();
  img.drawRect(
    image,
    x1: 48,
    y1: top,
    x2: w - 48,
    y2: bottom,
    color: _c(255, 255, 255, 20),
  );
  _label(image, title, 60, 60);
  _label(image, hint, 60, 96, small: true);
  _label(image, 'ZONA DE CONTENIDO (UI encima)', 60, top + 16, small: true);
  _label(image, '${w}x$h px', 60, h - 50, small: true);
  _write(dir, name, image);
}

void _board(Directory dir, String name, int w, int h) {
  final image = img.Image(width: w, height: h);
  final wood = _c(61, 40, 23);
  img.fill(image, color: wood);
  for (var x = 0; x < w; x += 60) {
    img.drawLine(
      image,
      x1: x,
      y1: 0,
      x2: x,
      y2: h,
      color: _c(45, 28, 15),
    );
  }
  img.drawRect(image, x1: 8, y1: 8, x2: w - 8, y2: h - 8, color: _c(92, 64, 51));
  _label(image, name, 24, 20);
  _label(image, 'Tablón madera · contenido centrado', 24, 52, small: true);
  _write(dir, name, image);
}

void _parchment(
  Directory dir,
  String name,
  int w,
  int h, {
  required bool completed,
  bool large = false,
}) {
  final base = completed ? _c(210, 230, 210) : _c(248, 236, 210);
  final image = img.Image(width: w, height: h);
  img.fill(image, color: base);
  final margin = large ? 48 : 32;
  img.drawRect(
    image,
    x1: margin,
    y1: margin + 20,
    x2: w - margin,
    y2: h - margin,
    color: _c(120, 90, 40, 40),
  );
  _label(image, name, margin, 16, small: !large);
  _label(image, 'Texto título / descripción aquí', margin + 8, margin + 28, small: true);
  if (!large) {
    _label(image, 'Clavo (pin.png) va arriba centro', w ~/ 2 - 120, 4, small: true);
  }
  _write(dir, name, image);
}

void _pin(Directory dir, String name, int w, int h) {
  final image = img.Image(width: w, height: h);
  img.fill(image, color: _c(0, 0, 0, 0));
  final cx = w ~/ 2;
  img.fillCircle(image, x: cx, y: h ~/ 2 + 8, radius: 14, color: _c(120, 120, 130));
  img.fillCircle(image, x: cx, y: h ~/ 2 - 10, radius: 10, color: _c(139, 69, 19));
  _label(image, 'pin', 8, h - 20, small: true);
  _write(dir, name, image);
}

void _frame(Directory dir, String name, int w, int h) {
  final image = img.Image(width: w, height: h);
  img.fill(image, color: _c(0, 0, 0, 0));
  img.fillRect(image, x1: 0, y1: 0, x2: w, y2: h, color: _c(180, 140, 60));
  img.fillRect(image, x1: 12, y1: 12, x2: w - 12, y2: h - 12, color: _c(42, 29, 20));
  _label(image, 'AVATAR', w ~/ 2 - 36, h ~/ 2 - 8, small: true);
  _write(dir, name, image);
}

void _panel(
  Directory dir,
  String name,
  int w,
  int h,
  String title,
  String hint,
) {
  final image = img.Image(width: w, height: h);
  img.fill(image, color: _c(30, 26, 46));
  img.drawRect(image, x1: 4, y1: 4, x2: w - 4, y2: h - 4, color: _c(200, 170, 80));
  img.drawRect(
    image,
    x1: 20,
    y1: 20,
    x2: w - 20,
    y2: h - 20,
    color: _c(255, 255, 255, 15),
  );
  _label(image, title, 28, 24, small: true);
  _label(image, hint, 28, 48, small: true);
  _write(dir, name, image);
}

void _button(Directory dir, String name, int w, int h, {required bool primary}) {
  final image = img.Image(width: w, height: h);
  final fill = primary ? _c(212, 175, 55) : _c(35, 32, 48);
  img.fill(image, color: fill);
  img.drawRect(image, x1: 2, y1: 2, x2: w - 2, y2: h - 2, color: _c(160, 120, 40));
  _label(image, name, 20, h ~/ 2 - 8, small: true);
  _label(image, 'Texto botón centrado', 20, h ~/ 2 + 10, small: true);
  _write(dir, name, image);
}

void _write(Directory dir, String name, img.Image image) {
  File('${dir.path}/$name').writeAsBytesSync(img.encodePng(image));
  stdout.writeln('  + $name');
}
