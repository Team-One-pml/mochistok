// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:mochi_stok/features/home/home_page.dart';
import 'package:mochi_stok/features/auth/login_page.dart';
import 'package:mochi_stok/features/items/items_page.dart';
import 'package:mochi_stok/features/reports/reports_page.dart';
import 'package:mochi_stok/features/reports/report_chart.dart';
import 'package:mochi_stok/features/home/stock_condition_chart.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/features/stock/stock_page.dart';
import 'package:mochi_stok/models/item.dart';
import 'package:mochi_stok/models/stock_record.dart';
import 'package:mochi_stok/main.dart';
import 'package:mochi_stok/data/inventory_store.dart';
import 'package:mochi_stok/widgets/app_notice.dart';
import 'package:mochi_stok/widgets/main_shell.dart';
import 'package:mochi_stok/widgets/ingredient_illustration.dart';

void main() {
  testWidgets('shows Mochi Stock login page', (WidgetTester tester) async {
    await tester.pumpWidget(const MochiStokApp());
    await tester.pumpAndSettle();

    expect(find.text('Mochi Stock'), findsOneWidget);
    expect(find.text('Kelola stok bahan dan produksi mochi'), findsNothing);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Username')).style?.color,
      MochiTheme.ink,
    );
    expect(
      tester.widget<Text>(find.text('Password')).style?.color,
      MochiTheme.ink,
    );
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.byKey(const ValueKey('login-card-fade')), findsOneWidget);
    expect(find.byKey(const ValueKey('login-card-slide')), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).at(0)).textAlign,
      TextAlign.start,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).textAlign,
      TextAlign.start,
    );
    expect(
      tester.getCenter(find.byKey(const ValueKey('login-card-fade'))).dy,
      closeTo(tester.getCenter(find.byType(SafeArea).first).dy, 1),
    );
  });

  testWidgets('validates empty login fields', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Username wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
  });

  testWidgets('password visibility can be toggled', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    final passwordField = find.byType(TextField).at(1);
    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);

    await tester.enterText(passwordField, 'admin123');
    await tester.tap(find.byKey(const ValueKey('password-visibility-toggle')));
    await tester.pump();

    expect(tester.widget<TextField>(passwordField).obscureText, isFalse);
    expect(find.byTooltip('Sembunyikan password'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('password-visibility-toggle')));
    await tester.pump();

    expect(tester.widget<TextField>(passwordField).obscureText, isTrue);
    expect(find.byTooltip('Tampilkan password'), findsOneWidget);
  });

  testWidgets('shows which login credential is wrong', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.enterText(find.byType(TextFormField).at(0), 'user-salah');
    await tester.enterText(find.byType(TextFormField).at(1), 'admin123');
    await tester.tap(find.text('Masuk'));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Username salah.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'admin');
    await tester.enterText(find.byType(TextFormField).at(1), 'password-salah');
    await tester.tap(find.text('Masuk'));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Password salah.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('ingredient illustrations match each stocked item', (
    WidgetTester tester,
  ) async {
    final items = [
      sampleItem(1, 'Tepung Ketan Bola', 'Bahan Utama'),
      sampleItem(2, 'Gula Pasir', 'Bahan Utama'),
      sampleItem(3, 'Tepung Maizena', 'Bahan Utama'),
      sampleItem(4, 'Coklat Filling', 'Topping & Isian'),
      sampleItem(5, 'Selai Strawberry', 'Topping & Isian'),
      sampleItem(6, 'Nutella Jar 350g', 'Topping & Isian'),
      sampleItem(7, 'Mika 6A', 'Packaging'),
      sampleItem(8, 'Cup Mika 25ml', 'Packaging'),
    ];
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Wrap(
            children: [
              for (final item in items)
                IngredientIllustration(
                  item: item,
                  categoryName: item.categoryName,
                ),
            ],
          ),
        ),
      ),
    );

    for (final label in const [
      'Karung tepung',
      'Mangkuk gula pasir',
      'Tepung maizena',
      'Isian cokelat',
      'Selai strawberry',
      'Selai cokelat',
      'Wadah mika 6A',
      'Cup mika',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }

    semantics.dispose();
  });

  testWidgets('stock and report charts use muted colors', (
    WidgetTester tester,
  ) async {
    final date = DateTime(2026, 12, 8);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              const StockConditionChart(aman: 1, menipis: 1, kadaluarsa: 1),
              ReportChart(
                records: const [],
                range: DateTimeRange(
                  start: date,
                  end: date.add(const Duration(days: 1)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pieColors = tester
        .widget<PieChart>(find.byType(PieChart))
        .data
        .sections
        .map((section) => section.color);
    expect(
      pieColors,
      containsAll([
        MochiTheme.chartSafe,
        MochiTheme.chartLow,
        MochiTheme.chartExpired,
      ]),
    );

    final barColors = tester
        .widget<BarChart>(find.byType(BarChart))
        .data
        .barGroups
        .first
        .barRods
        .map((rod) => rod.color);
    expect(barColors, containsAll([MochiTheme.chartIn, MochiTheme.chartOut]));
  });

  testWidgets('report summary cards use neutral backgrounds', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      InventoryScope(
        store: InventoryStore(),
        child: const MaterialApp(home: Scaffold(body: ReportsPage())),
      ),
    );

    final incomingCard = find
        .ancestor(of: find.text('Stok masuk'), matching: find.byType(Container))
        .first;
    final container = tester.widget<Container>(incomingCard);
    expect((container.decoration! as BoxDecoration).color, Colors.white);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Container && widget.color == const Color(0xFFCDB9F3),
      ),
      findsNothing,
    );
  });

  testWidgets('shows home dashboard after login', (WidgetTester tester) async {
    await tester.pumpWidget(
      InventoryScope(
        store: InventoryStore(),
        child: const MaterialApp(home: LoginPage()),
      ),
    );
    await tester.enterText(find.byType(TextFormField).at(0), 'admin');
    await tester.enterText(find.byType(TextFormField).at(1), 'admin123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.byType(MainShell), findsOneWidget);
    expect(find.text('Halo, Admin'), findsOneWidget);
    expect(find.text('Pergerakan stok'), findsOneWidget);
    expect(find.text('Berhasil masuk!'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('app notices appear in the center of the screen', (
    WidgetTester tester,
  ) async {
    late BuildContext pageContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            pageContext = context;
            return const Scaffold();
          },
        ),
      ),
    );

    AppNotice.show(
      pageContext,
      'Pesan tengah',
      duration: const Duration(seconds: 1),
    );
    await tester.pump();

    expect(find.text('Pesan tengah'), findsOneWidget);
    expect(
      tester.getCenter(find.byKey(const ValueKey('app-notice'))).dy,
      closeTo(
        tester.view.physicalSize.height / tester.view.devicePixelRatio / 2,
        1,
      ),
    );

    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('home navigation switches to other tabs', (
    WidgetTester tester,
  ) async {
    final store = InventoryStore();
    await tester.pumpWidget(
      InventoryScope(
        store: store,
        child: const MaterialApp(home: MainShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byKey(const ValueKey('page-header-mochi-art')), findsOneWidget);
    store.addItem(
      name: 'Bahan uji',
      categoryId: 1,
      unit: 'kg',
      stock: 5,
      minimum: 2,
    );
    final testItem = store.items.last;
    store.recordStock(
      itemId: testItem.id,
      direction: StockDirection.masuk,
      quantity: 5,
    );
    store.recordStock(
      itemId: testItem.id,
      direction: StockDirection.keluar,
      quantity: 2,
    );
    await tester.pumpAndSettle();

    expect(find.text('Pergerakan stok'), findsOneWidget);
    expect(find.text('Bahan uji'), findsOneWidget);
    expect(
      find.byKey(ValueKey('ingredient-illustration-${testItem.id}')),
      findsOneWidget,
    );
    expect(find.byKey(ValueKey('movement-in-${testItem.id}')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(ValueKey('movement-in-${testItem.id}')))
          .data,
      '5',
    );
    expect(
      tester
          .widget<Text>(find.byKey(ValueKey('movement-out-${testItem.id}')))
          .data,
      '2',
    );

    await tester.tap(find.text('Bahan'));
    await tester.pumpAndSettle();

    expect(find.text('Bahan Baku'), findsOneWidget);
    expect(find.byType(StockConditionChart), findsOneWidget);
    expect(find.byKey(const ValueKey('page-header-mochi-art')), findsOneWidget);
    expect(
      find.byKey(ValueKey('ingredient-illustration-${testItem.id}')),
      findsOneWidget,
    );

    await tester.tap(find.text('Stok'));
    await tester.pumpAndSettle();
    expect(find.byType(StockPage), findsOneWidget);
    expect(find.text('Sekarang'), findsOneWidget);
    expect(find.text('Sesudah'), findsOneWidget);
    var directionSelector = tester.widget<SegmentedButton<StockDirection>>(
      find.byType(SegmentedButton<StockDirection>),
    );
    expect(directionSelector.selected, {StockDirection.masuk});
    expect(
      directionSelector.style?.backgroundColor?.resolve({WidgetState.selected}),
      MochiTheme.segmentSelectedPink,
    );
    for (final label in [
      'Bahan Baku',
      'Jumlah (${store.items.first.unit})',
      'Stok setelah',
      'Catatan',
    ]) {
      expect(
        tester.widget<Text>(find.text(label)).style?.color,
        MochiTheme.ink,
      );
    }
    await tester.tap(find.text('Stok keluar'));
    await tester.pumpAndSettle();
    directionSelector = tester.widget<SegmentedButton<StockDirection>>(
      find.byType(SegmentedButton<StockDirection>),
    );
    expect(directionSelector.selected, {StockDirection.keluar});
    expect(
      find.byKey(ValueKey('stock-selected-${store.items.first.id}')),
      findsOneWidget,
    );

    await tester.tap(find.text('Laporan'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('page-header-mochi-art')), findsOneWidget);
    final historyIllustration = find.byKey(
      ValueKey('history-illustration-${store.history.first.id}'),
    );
    await tester.scrollUntilVisible(
      historyIllustration,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(historyIllustration, findsOneWidget);
  });

  testWidgets('home shows all ingredients without leaving the home tab', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(480, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final store = InventoryStore();
    await tester.pumpWidget(
      InventoryScope(
        store: store,
        child: const MaterialApp(home: MainShell()),
      ),
    );
    await tester.pumpAndSettle();
    for (var index = 1; index <= 6; index++) {
      store.addItem(
        name: 'Bahan uji $index',
        categoryId: 1,
        unit: 'kg',
        stock: 5,
        minimum: 2,
      );
    }
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Semua bahan'));

    await tester.tap(find.text('Semua bahan'));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Bahan Baku'), findsNothing);
    expect(find.text('Bahan uji 6'), findsOneWidget);
    expect(find.text('Tampilkan lebih sedikit'), findsOneWidget);
  });

  testWidgets(
    'items have edit and delete actions for ingredients and packaging',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(480, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final store = InventoryStore();
      await tester.pumpWidget(
        InventoryScope(
          store: store,
          child: const MaterialApp(home: Scaffold(body: ItemsPage())),
        ),
      );
      await tester.pumpAndSettle();
      store.reset();
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('edit-item-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('delete-item-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('edit-item-7')), findsOneWidget);
      expect(find.byKey(const ValueKey('delete-item-7')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('edit-item-1')));
      await tester.tap(find.byKey(const ValueKey('edit-item-1')));
      await tester.pumpAndSettle();
      expect(find.text('Ubah Bahan Baku'), findsOneWidget);
      await tester.tap(find.text('Simpan perubahan'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('delete-item-1')));
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('delete-item-1')))
            .onPressed,
        isNotNull,
      );
      await tester.tap(find.byKey(const ValueKey('delete-item-1')));
      await tester.pumpAndSettle();
      expect(find.text('Hapus bahan?'), findsOneWidget);
      await tester.tap(find.text('Hapus').last);
      await tester.pumpAndSettle();
      expect(store.findById(1), isNull);
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets('report date filter opens a date range calendar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      InventoryScope(
        store: InventoryStore(),
        child: const MaterialApp(home: Scaffold(body: ReportsPage())),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('report-date-range-filter')));
    await tester.pumpAndSettle();

    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    expect(find.text('Pilih rentang tanggal'), findsOneWidget);
    expect(find.text('Terapkan'), findsOneWidget);
  });

  testWidgets('can open report export when filters return no records', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      InventoryScope(
        store: InventoryStore(),
        child: const MaterialApp(home: Scaffold(body: ReportsPage())),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'tidak-ada-hasil');
    await tester.pump();
    await tester.tap(find.text('Ekspor'));
    await tester.pumpAndSettle();

    expect(find.text('Ekspor laporan'), findsOneWidget);
    expect(find.text('0 pencatatan sesuai filter yang aktif'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
  });
}

Item sampleItem(int id, String name, String categoryName) => Item(
  id: id,
  name: name,
  categoryName: categoryName,
  categoryId: id,
  unit: 'kg',
  stock: 5,
  minimum: 2,
);
