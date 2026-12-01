// Status stok dihitung otomatis dari jumlah stok dan batas minimum.
enum StockStatus {
  aman('Aman'),
  menipis('Menipis'),
  habis('Habis');

  const StockStatus(this.label);
  final String label;
}

/// Model Item Bahan Baku (dipetakan ke tabel `items` di database MySQL).
class Item {
  const Item({
    required this.id,
    this.sku = '',
    required this.name,
    this.categoryId = 1,
    this.categoryName = 'Bahan Utama',
    required this.unit,
    required this.stock,
    required this.minimum,
    this.expiryDate,
  });

  final int id;
  final String sku;
  final String name;
  final int categoryId;
  final String categoryName;
  final String unit;
  final double stock;
  final double minimum;
  // Opsional: null berarti bahan ini tidak punya tanggal kadaluarsa.
  final DateTime? expiryDate;

  // Dianggap "segera kadaluarsa" bila sisa hari sebanyak ini atau kurang.
  static const expiryWarningDays = 7;

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt',
    'Nov', 'Des',
  ];

  StockStatus get status {
    if (stock <= 0) return StockStatus.habis;
    if (stock < minimum) return StockStatus.menipis;
    return StockStatus.aman;
  }

  // Sisa hari sampai kadaluarsa (negatif = sudah lewat). Null bila tanpa tanggal.
  int? get daysToExpiry {
    final e = expiryDate;
    if (e == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(e.year, e.month, e.day).difference(today).inDays;
  }

  bool get kadaluarsa {
    final d = daysToExpiry;
    return d != null && d < 0;
  }

  bool get segeraKadaluarsa {
    final d = daysToExpiry;
    return d != null && d >= 0 && d <= expiryWarningDays;
  }

  /// "8 Des 2026", atau "-" bila tanpa tanggal.
  String get expiryLabel {
    final e = expiryDate;
    if (e == null) return '-';
    return '${e.day} ${_bulan[e.month - 1]} ${e.year}';
  }

  // Panjang bar: penuh bila stok sudah 2x batas minimum.
  double get progress {
    if (minimum <= 0) return 1;
    return (stock / (minimum * 2)).clamp(0.0, 1.0);
  }

  Item copyWith({
    String? sku,
    String? name,
    int? categoryId,
    String? categoryName,
    String? unit,
    double? stock,
    double? minimum,
    DateTime? expiryDate,
    bool clearExpiry = false, // true = hapus tanggal kadaluarsa
  }) {
    return Item(
      id: id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      unit: unit ?? this.unit,
      stock: stock ?? this.stock,
      minimum: minimum ?? this.minimum,
      expiryDate: clearExpiry ? null : (expiryDate ?? this.expiryDate),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sku': sku,
      'name': name,
      'kategori_id': categoryId,
      'category_name': categoryName,
      'unit': unit,
      'stock': stock,
      'minimum': minimum,
      'expiry_date': expiryDate?.toIso8601String(),
    };
  }

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: int.parse(json['id'].toString()),
      sku: json['sku'] as String? ?? '',
      name: json['name'] as String? ?? '',
      categoryId: int.tryParse(json['kategori_id']?.toString() ?? '1') ?? 1,
      categoryName: json['category_name'] as String? ?? 'Bahan Utama',
      unit: json['unit'] as String? ?? '',
      stock: double.tryParse(json['stock'].toString()) ?? 0.0,
      minimum: double.tryParse(json['minimum'].toString()) ?? 0.0,
      expiryDate: DateTime.tryParse(json['expiry_date']?.toString() ?? ''),
    );
  }
}