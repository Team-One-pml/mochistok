import 'package:flutter/material.dart';
import 'package:mochi_stok/models/item.dart';

class IngredientIllustration extends StatelessWidget {
  const IngredientIllustration({
    super.key,
    this.item,
    this.itemName,
    this.categoryName = 'Bahan Utama',
    this.size = 38,
    this.illustrationKey,
  });

  final Item? item;
  final String? itemName;
  final String categoryName;
  final double size;
  final String? illustrationKey;

  @override
  Widget build(BuildContext context) {
    final name = (item?.name ?? itemName ?? '').toLowerCase();
    final category = categoryName.toLowerCase();
    final kind = _illustrationKind(name, category);

    final background = switch (kind) {
      _IllustrationKind.flour => const Color(0xFFFFF2DD),
      _IllustrationKind.sugar => const Color(0xFFFFF2DD),
      _IllustrationKind.cornstarch => const Color(0xFFFFF0D2),
      _IllustrationKind.chocolate => const Color(0xFFF7E5D9),
      _IllustrationKind.strawberryJam => const Color(0xFFFFE9E8),
      _IllustrationKind.nutSpread => const Color(0xFFFFF0DB),
      _IllustrationKind.mikaTray ||
      _IllustrationKind.plasticCup => const Color(0xFFE9F5F5),
      _IllustrationKind.package => const Color(0xFFFFF0D8),
      _IllustrationKind.generic => const Color(0xFFEAF3EA),
    };

    return Semantics(
      key: ValueKey(
        illustrationKey ??
            'ingredient-illustration-${item?.id ?? categoryName}',
      ),
      label: kind.label,
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(2),
        child: CustomPaint(painter: _IngredientPainter(kind)),
      ),
    );
  }
}

_IllustrationKind _illustrationKind(String name, String category) {
  if (name.contains('nutella') || name.contains('hazelnut')) {
    return _IllustrationKind.nutSpread;
  }
  if (name.contains('coklat') ||
      name.contains('cokelat') ||
      name.contains('chocolate')) {
    return _IllustrationKind.chocolate;
  }
  if (name.contains('strawberry') ||
      name.contains('stroberi') ||
      name.contains('selai')) {
    return _IllustrationKind.strawberryJam;
  }
  if (name.contains('gula') || name.contains('sugar')) {
    return _IllustrationKind.sugar;
  }
  if (name.contains('maizena') || name.contains('cornstarch')) {
    return _IllustrationKind.cornstarch;
  }
  if (name.contains('tepung') || name.contains('beras')) {
    return _IllustrationKind.flour;
  }
  if (name.contains('mika 6a') || name.contains('mika6a')) {
    return _IllustrationKind.mikaTray;
  }
  if (name.contains('cup')) return _IllustrationKind.plasticCup;
  if (name.contains('mika') ||
      name.contains('packaging') ||
      name.contains('kemasan') ||
      name.contains('box') ||
      name.contains('dus') ||
      name.contains('pack')) {
    return _IllustrationKind.package;
  }
  if (category.contains('bahan utama')) return _IllustrationKind.flour;
  if (category.contains('packaging') || category.contains('kemasan')) {
    return _IllustrationKind.package;
  }
  if (category.contains('isian') || category.contains('topping')) {
    return _IllustrationKind.chocolate;
  }
  return _IllustrationKind.generic;
}

enum _IllustrationKind {
  flour('Karung tepung'),
  sugar('Mangkuk gula pasir'),
  cornstarch('Tepung maizena'),
  chocolate('Isian cokelat'),
  strawberryJam('Selai strawberry'),
  nutSpread('Selai cokelat'),
  mikaTray('Wadah mika 6A'),
  plasticCup('Cup mika'),
  package('Kotak kemasan'),
  generic('Bahan baku');

  const _IllustrationKind(this.label);

  final String label;
}

class _IngredientPainter extends CustomPainter {
  const _IngredientPainter(this.kind);

  final _IllustrationKind kind;

  static const _outline = Color(0xFF55463A);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    switch (kind) {
      case _IllustrationKind.flour:
        _paintFlour(canvas);
        break;
      case _IllustrationKind.sugar:
        _paintSugarBowl(canvas);
        break;
      case _IllustrationKind.cornstarch:
        _paintCornstarch(canvas);
        break;
      case _IllustrationKind.chocolate:
        _paintChocolateBowl(canvas);
        break;
      case _IllustrationKind.strawberryJam:
        _paintJar(
          canvas,
          filling: const Color(0xFFCE4847),
          label: const Color(0xFFFFEEE5),
          lid: const Color(0xFFEFA19A),
        );
        break;
      case _IllustrationKind.nutSpread:
        _paintJar(
          canvas,
          filling: const Color(0xFF6D3826),
          label: const Color(0xFFFFE2A3),
          lid: const Color(0xFF87513B),
        );
        break;
      case _IllustrationKind.mikaTray:
        _paintMikaTray(canvas);
        break;
      case _IllustrationKind.plasticCup:
        _paintPlasticCup(canvas);
        break;
      case _IllustrationKind.package:
        _paintPackage(canvas);
        break;
      case _IllustrationKind.generic:
        _paintJar(
          canvas,
          filling: const Color(0xFF80A774),
          label: const Color(0xFFFFF5DF),
          lid: const Color(0xFFE9B978),
        );
        break;
    }
    canvas.restore();
  }

  void _paintFlour(Canvas canvas) {
    final bag = Path()
      ..moveTo(17, 7)
      ..lineTo(31, 7)
      ..lineTo(29, 13)
      ..lineTo(36, 17)
      ..lineTo(39, 38)
      ..quadraticBezierTo(38, 42, 34, 42)
      ..lineTo(14, 42)
      ..quadraticBezierTo(10, 42, 9, 38)
      ..lineTo(12, 17)
      ..lineTo(19, 13)
      ..close();
    _drawPath(canvas, bag, const Color(0xFFF0D7A5));
    _strokePath(canvas, bag);
    _drawPath(
      canvas,
      Path()
        ..moveTo(17, 7)
        ..lineTo(31, 7)
        ..lineTo(29, 13)
        ..lineTo(19, 13)
        ..close(),
      const Color(0xFFFFEBC4),
    );
    _strokePath(
      canvas,
      Path()
        ..moveTo(17, 7)
        ..lineTo(31, 7)
        ..lineTo(29, 13)
        ..lineTo(19, 13)
        ..close(),
    );
    _drawRRect(
      canvas,
      const Rect.fromLTWH(17, 24, 14, 11),
      3,
      const Color(0xFFFFF5DF),
    );
    _strokeRRect(canvas, const Rect.fromLTWH(17, 24, 14, 11), 3);
    _drawPath(
      canvas,
      Path()
        ..moveTo(24, 32)
        ..quadraticBezierTo(23, 28, 21, 26)
        ..moveTo(24, 31)
        ..quadraticBezierTo(26, 28, 28, 26),
      null,
      stroke: const Color(0xFF6D8B53),
      strokeWidth: 1.5,
    );
    for (final (x, y) in const [
      (21.5, 28.5),
      (26.5, 28.5),
      (22.0, 30.5),
      (26.0, 30.5),
    ]) {
      canvas.drawCircle(
        Offset(x, y),
        1.1,
        Paint()..color = const Color(0xFF6D8B53),
      );
    }
  }

  void _paintSugarBowl(Canvas canvas) {
    _paintBowl(
      canvas,
      filling: const Color(0xFFFFFDF4),
      body: const Color(0xFFF3C9C1),
      pieces: const [
        Offset(14, 17),
        Offset(19, 14),
        Offset(25, 16),
        Offset(31, 14),
        Offset(35, 18),
        Offset(21, 20),
        Offset(29, 21),
      ],
      pieceColor: const Color(0xFFE9E3D0),
    );
    for (final (x, y) in const [(16.0, 15.0), (24.0, 13.0), (33.0, 16.0)]) {
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y), width: 2, height: 2),
        Paint()..color = const Color(0xFFFFFFFF),
      );
    }
  }

  void _paintCornstarch(Canvas canvas) {
    _paintBowl(
      canvas,
      filling: const Color(0xFFFFF0C9),
      body: const Color(0xFFE8B86E),
      pieces: const [
        Offset(14, 17),
        Offset(20, 15),
        Offset(27, 16),
        Offset(34, 18),
        Offset(18, 20),
        Offset(25, 21),
        Offset(31, 20),
      ],
      pieceColor: const Color(0xFFE0C27F),
    );
    _strokePath(
      canvas,
      Path()
        ..moveTo(28, 16)
        ..lineTo(39, 8),
      width: 2.5,
    );
    canvas.drawCircle(
      const Offset(28, 16),
      2.5,
      Paint()..color = const Color(0xFFF8DFA5),
    );
  }

  void _paintChocolateBowl(Canvas canvas) {
    _paintBowl(
      canvas,
      filling: const Color(0xFF6D3826),
      body: const Color(0xFFD9A083),
      pieces: const [
        Offset(14, 17),
        Offset(20, 15),
        Offset(27, 16),
        Offset(34, 18),
        Offset(18, 21),
        Offset(25, 20),
        Offset(31, 21),
      ],
      pieceColor: const Color(0xFF8F5035),
    );
  }

  void _paintBowl(
    Canvas canvas, {
    required Color filling,
    required Color body,
    required List<Offset> pieces,
    required Color pieceColor,
  }) {
    _drawOval(canvas, const Rect.fromLTWH(6, 12, 36, 15), filling);
    _drawPath(
      canvas,
      Path()
        ..moveTo(8, 20)
        ..lineTo(13, 30)
        ..quadraticBezierTo(24, 40, 35, 30)
        ..lineTo(40, 20)
        ..close(),
      body,
    );
    _strokePath(
      canvas,
      Path()
        ..moveTo(8, 20)
        ..lineTo(13, 30)
        ..quadraticBezierTo(24, 40, 35, 30)
        ..lineTo(40, 20),
    );
    _strokePath(
      canvas,
      Path()
        ..moveTo(13, 30)
        ..quadraticBezierTo(24, 35, 35, 30),
    );
    for (final piece in pieces) {
      canvas.drawCircle(piece, 1.4, Paint()..color = pieceColor);
    }
    _strokePath(
      canvas,
      Path()
        ..moveTo(7, 19)
        ..quadraticBezierTo(24, 27, 41, 19),
    );
  }

  void _paintMikaTray(Canvas canvas) {
    final tray = RRect.fromRectAndRadius(
      const Rect.fromLTWH(5, 8, 38, 33),
      const Radius.circular(7),
    );
    canvas.drawRRect(tray, Paint()..color = const Color(0xFFD9EFF1));
    canvas.drawRRect(
      tray,
      Paint()
        ..color = const Color(0xFF6D9295)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    for (var row = 0; row < 2; row++) {
      for (var column = 0; column < 3; column++) {
        final rect = Rect.fromLTWH(9 + column * 11, 12 + row * 13, 9, 10);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          Paint()..color = const Color(0xFFF4FBFB),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          Paint()
            ..color = const Color(0xFF8EB9BC)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }
    _strokePath(
      canvas,
      Path()
        ..moveTo(8, 6)
        ..lineTo(40, 6),
      width: 1.5,
    );
  }

  void _paintPlasticCup(Canvas canvas) {
    final cup = Path()
      ..moveTo(10, 15)
      ..lineTo(38, 15)
      ..lineTo(33, 40)
      ..quadraticBezierTo(24, 44, 15, 40)
      ..close();
    _drawPath(canvas, cup, const Color(0xFFDBF0F1));
    _strokePath(canvas, cup);
    _drawOval(
      canvas,
      const Rect.fromLTWH(8, 10, 32, 10),
      const Color(0xFFEAF9F9),
    );
    _strokePath(
      canvas,
      Path()..addOval(const Rect.fromLTWH(8, 10, 32, 10)),
      width: 1.5,
    );
    _strokePath(
      canvas,
      Path()
        ..moveTo(13, 18)
        ..lineTo(35, 18),
      width: 1,
    );
    _strokePath(
      canvas,
      Path()
        ..moveTo(18, 22)
        ..lineTo(21, 37),
      width: 1,
    );
  }

  void _paintPackage(Canvas canvas) {
    _drawPath(
      canvas,
      Path()
        ..moveTo(7, 16)
        ..lineTo(23, 7)
        ..lineTo(41, 16)
        ..lineTo(25, 26)
        ..close(),
      const Color(0xFFFFE2AA),
    );
    _drawPath(
      canvas,
      Path()
        ..moveTo(7, 16)
        ..lineTo(25, 26)
        ..lineTo(25, 42)
        ..lineTo(7, 32)
        ..close(),
      const Color(0xFFE7B56D),
    );
    _drawPath(
      canvas,
      Path()
        ..moveTo(25, 26)
        ..lineTo(41, 16)
        ..lineTo(41, 32)
        ..lineTo(25, 42)
        ..close(),
      const Color(0xFFD99E51),
    );
    _strokePath(
      canvas,
      Path()
        ..moveTo(7, 16)
        ..lineTo(23, 7)
        ..lineTo(41, 16)
        ..lineTo(41, 32)
        ..lineTo(25, 42)
        ..lineTo(7, 32)
        ..close(),
    );
    _strokePath(
      canvas,
      Path()
        ..moveTo(25, 26)
        ..lineTo(25, 42),
    );
    _strokePath(
      canvas,
      Path()
        ..moveTo(7, 16)
        ..lineTo(25, 26)
        ..lineTo(41, 16),
    );
    _drawRRect(
      canvas,
      const Rect.fromLTWH(11, 23, 7, 5),
      1,
      const Color(0xFFFFF2D5),
    );
    _strokeRRect(canvas, const Rect.fromLTWH(11, 23, 7, 5), 1, width: 1);
    _strokePath(
      canvas,
      Path()
        ..moveTo(30, 21)
        ..lineTo(36, 18),
      width: 1.5,
    );
  }

  void _paintJar(
    Canvas canvas, {
    required Color filling,
    required Color label,
    required Color lid,
  }) {
    _drawRRect(
      canvas,
      const Rect.fromLTWH(13, 13, 22, 28),
      6,
      const Color(0xFFDDEBDD),
    );
    _drawRRect(canvas, const Rect.fromLTWH(15, 20, 18, 18), 4, filling);
    _strokeRRect(canvas, const Rect.fromLTWH(13, 13, 22, 28), 6);
    _drawRRect(canvas, const Rect.fromLTWH(15, 8, 18, 7), 2, lid);
    _strokeRRect(canvas, const Rect.fromLTWH(15, 8, 18, 7), 2);
    _drawRRect(canvas, const Rect.fromLTWH(17, 24, 14, 10), 3, label);
    _strokeRRect(canvas, const Rect.fromLTWH(17, 24, 14, 10), 3);
    canvas.drawCircle(const Offset(24, 29), 2.2, Paint()..color = filling);
  }

  void _drawPath(
    Canvas canvas,
    Path path,
    Color? color, {
    Color? stroke,
    double strokeWidth = 2,
  }) {
    if (color != null) canvas.drawPath(path, Paint()..color = color);
    if (stroke != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _strokePath(Canvas canvas, Path path, {double width = 2}) {
    canvas.drawPath(
      path,
      Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawRRect(Canvas canvas, Rect rect, double radius, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()..color = color,
    );
  }

  void _strokeRRect(
    Canvas canvas,
    Rect rect,
    double radius, {
    double width = 2,
  }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  void _drawOval(Canvas canvas, Rect rect, Color color) {
    canvas.drawOval(rect, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _IngredientPainter oldDelegate) =>
      oldDelegate.kind != kind;
}
