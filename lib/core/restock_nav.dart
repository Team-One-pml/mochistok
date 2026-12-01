// Meminta MainShell membuka tab Catat Stok untuk bahan tertentu.
class RestockNav {
  static void Function(int itemId)? handler;

  static void open(int itemId) => handler?.call(itemId);
}
