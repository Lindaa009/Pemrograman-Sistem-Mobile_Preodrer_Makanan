import '../data/models/menu_item.dart';
import '../data/models/order_model.dart';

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
