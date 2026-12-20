import '../data/models/menu_item.dart';
import '../data/models/order_model.dart';
import 'rupiah.dart';

export 'rupiah.dart';

String orderStatusMessage(
  OrderModel order, {
  required String stallName,
}) {
  final status = switch (order.status) {
    OrderStatus.menunggu => 'Menunggu',
    OrderStatus.diproses => 'Sedang diproses',
    OrderStatus.siap => 'Siap',
    OrderStatus.selesai => 'Selesai',
    OrderStatus.ditolak => 'Ditolak',
    _ => order.status,
  };
  final pickupLabel =
      order.pickupType == 'antar' ? 'Jam pengantaran' : 'Jam pengambilan';

  return 'Halo ${order.buyerName}, status pesanan Anda di $stallName: $status.\n'
      'Pesanan: ${order.summary}\n'
      'Total: Rp${order.total}\n'
      '$pickupLabel: ${order.pickupTime}';
}

String menuTodayMessage({
  required String stallName,
  required Iterable<MenuItem> menus,
}) {
  final activeMenus = menus.where((menu) => menu.active).toList();
  if (activeMenus.isEmpty) {
    return 'Menu hari ini di $stallName:\nBelum ada menu aktif.';
  }

  final menuLines = activeMenus.map((menu) {
    final remaining = menu.remaining < 0 ? 0 : menu.remaining;
    return '- ${menu.name}: Rp${menu.price} (sisa $remaining)';
  }).join('\n');
  return 'Menu hari ini di $stallName:\n$menuLines';
}

/// Pesan WhatsApp siap kirim untuk pembeli. Isinya menyesuaikan status
/// pesanan: konfirmasi (menunggu), sedang diproses, siap, selesai, ditolak.
/// Penjual tinggal menekan kirim tanpa mengetik ulang.
String orderWhatsAppMessage(
  OrderModel order, {
  required String stallName,
}) {
  final isDelivery = order.pickupType == 'antar';
  final timeLabel = isDelivery ? 'Jam pengantaran' : 'Jam pengambilan';

  final intro = switch (order.status) {
    OrderStatus.menunggu =>
      'pesanan Anda di *$stallName* sudah kami catat. Terima kasih! 🙏',
    OrderStatus.diproses =>
      'pesanan Anda di *$stallName* sudah kami terima dan sedang kami siapkan.',
    OrderStatus.siap => isDelivery
        ? 'pesanan Anda di *$stallName* sudah *siap* dan segera kami antar. 🛵'
        : 'pesanan Anda di *$stallName* sudah *siap diambil*. ✅',
    OrderStatus.selesai =>
      'terima kasih sudah memesan di *$stallName*. Semoga suka! 😊',
    OrderStatus.ditolak =>
      'mohon maaf, pesanan Anda di *$stallName* belum bisa kami layani.',
    _ => 'berikut info pesanan Anda di *$stallName*.',
  };

  final itemLines = order.items.map((item) {
    final qty = (item['qty'] as num?)?.toInt() ?? 0;
    final price = (item['price'] as num?)?.toInt() ?? 0;
    return '• ${qty}x ${item['name']} (${formatRupiah(qty * price)})';
  }).join('\n');

  final buffer = StringBuffer('Halo ${order.buyerName}, $intro\n');
  if (itemLines.isNotEmpty) buffer.write('\n$itemLines\n');
  buffer.write('*Total: ${formatRupiah(order.total)}*\n');

  final showTime = order.status != OrderStatus.selesai &&
      order.status != OrderStatus.ditolak &&
      order.pickupTime.trim().isNotEmpty;
  if (showTime) buffer.write('$timeLabel: ${order.pickupTime}\n');
  if (order.note.trim().isNotEmpty &&
      order.status != OrderStatus.selesai &&
      order.status != OrderStatus.ditolak) {
    buffer.write('Catatan: ${order.note.trim()}\n');
  }

  final closing = switch (order.status) {
    OrderStatus.menunggu =>
      'Kabari kami jika ada yang ingin diubah ya.',
    OrderStatus.diproses => 'Kami kabari lagi begitu pesanan siap.',
    OrderStatus.siap => isDelivery
        ? 'Mohon pastikan ada yang menerima ya.'
        : 'Kami tunggu kedatangannya.',
    OrderStatus.selesai => 'Sampai jumpa di pre-order berikutnya!',
    OrderStatus.ditolak =>
      'Kuota atau stok untuk pesanan ini tidak mencukupi. Silakan hubungi '
          'kami untuk menyesuaikan pesanan atau ikut pre-order berikutnya.',
    _ => '',
  };
  if (closing.isNotEmpty) buffer.write('\n$closing');
  return buffer.toString().trimRight();
}
