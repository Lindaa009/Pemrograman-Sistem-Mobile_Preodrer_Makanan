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
      'Total: ${formatRupiah(order.total)}\n'
      '$pickupLabel: ${order.pickupTime}';
}

String menuTodayMessage({
  required String stallName,
  required Iterable<MenuItem> menus,
}) {
  final activeMenus = menus.where((menu) => menu.active).toList();

  if (activeMenus.isEmpty) {
    return '🍽️ *Menu Hari Ini - $stallName*\n\n'
        'Belum ada menu aktif hari ini.';
  }

  final menuLines = activeMenus.map((menu) {
    final remaining = menu.remaining < 0 ? 0 : menu.remaining;
    return '- ${menu.name}: ${formatRupiah(menu.price)} (sisa $remaining)';
  }).join('\n');

  return '🍽️ *MENU HARI INI - $stallName*\n\n'
      '$menuLines\n\n'
      'Silakan hubungi kami untuk melakukan pemesanan.';
}

/// Pesan WhatsApp otomatis untuk pembeli.
/// Status diproses tidak mengirim pesan.
/// Daftar menu hanya ditampilkan saat konfirmasi pesanan.
String orderWhatsAppMessage(
  OrderModel order, {
  required String stallName,
}) {
  if (order.status == OrderStatus.diproses) {
    return '';
  }

  final isDelivery = order.pickupType == 'antar';
  final timeLabel = isDelivery ? 'Jam pengantaran' : 'Jam pengambilan';

  final buffer = StringBuffer();

  switch (order.status) {
    case OrderStatus.menunggu:
      buffer.write(
        'Halo ${order.buyerName}! 👋\n\n'
        'Pesanan Anda di *$stallName* sudah kami catat. '
        'Terima kasih sudah memesan!\n\n'
        '🧾 *Rincian Pesanan*\n'
        '${order.summary}\n\n'
        '💰 *Total: ${formatRupiah(order.total)}*\n',
      );

      if (order.pickupTime.trim().isNotEmpty) {
        buffer.write('$timeLabel: ${order.pickupTime}\n');
      }

      if (order.note.trim().isNotEmpty) {
        buffer.write('Catatan: ${order.note.trim()}\n');
      }

      buffer.write(
        '\nMohon tunggu informasi selanjutnya dari kami. 🙏',
      );
      break;

    case OrderStatus.siap:
      buffer.write(
        'Halo ${order.buyerName}! 👋\n\n'
        '📣 *Kabar Pesanan*\n'
        'Pesanan Anda di *$stallName* sudah '
        '${isDelivery ? '*siap* dan segera kami antar.' : '*siap diambil.*'}\n\n'
        'Total: *${formatRupiah(order.total)}*\n',
      );

      if (order.pickupTime.trim().isNotEmpty) {
        buffer.write('$timeLabel: ${order.pickupTime}\n');
      }

      buffer.write(
        '\nMohon bersiap untuk menerima pesanan Anda ya! 😊',
      );
      break;

    case OrderStatus.selesai:
      buffer.write(
        'Halo ${order.buyerName}! 👋\n\n'
        '✅ *Pesanan Selesai*\n\n'
        'Terima kasih sudah memesan di *$stallName*.\n'
        'Semoga puas dengan pesanan Anda.\n\n'
        'Sampai jumpa di pre-order berikutnya! 😊',
      );
      break;

    case OrderStatus.ditolak:
      buffer.write(
        'Halo ${order.buyerName}.\n\n'
        '❌ *Informasi Pesanan*\n\n'
        'Mohon maaf, pesanan Anda di *$stallName* '
        'belum dapat kami layani.\n\n'
        'Silakan hubungi kami untuk informasi lebih lanjut.\n'
        'Terima kasih atas pengertiannya. 🙏',
      );
      break;

    default:
      return '';
  }

  return buffer.toString().trimRight();
}
