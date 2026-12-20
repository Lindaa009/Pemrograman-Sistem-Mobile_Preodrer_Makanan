import '../data/models/order_model.dart';

/// Penghasilan satu periode (satu hari atau satu bulan).
class IncomeGroup {
  final DateTime period;
  final int total;
  final int orderCount;

  /// Rincian per menu: nama menu -> jumlah porsi dan pendapatannya.
  final Map<String, int> itemQty;
  final Map<String, int> itemRevenue;

  const IncomeGroup({
    required this.period,
    required this.total,
    required this.orderCount,
    required this.itemQty,
    required this.itemRevenue,
  });
}

/// Perhitungan penghasilan dari pesanan. Hanya pesanan berstatus selesai
/// yang dihitung; pesanan ditolak atau belum selesai tidak masuk.
abstract class IncomeReport {
  static bool counts(OrderModel order) => order.status == OrderStatus.selesai;

  /// Tanggal penghasilan dicatat = saat pesanan ditandai selesai.
  static DateTime incomeDate(OrderModel order) =>
      order.updatedAt ?? order.createdAt;

  static Iterable<OrderModel> completed(Iterable<OrderModel> orders) =>
      orders.where(counts);

  static int total(Iterable<OrderModel> orders) =>
      completed(orders).fold(0, (sum, order) => sum + order.total);

  static int today(Iterable<OrderModel> orders, DateTime now) =>
      completed(orders).where((order) {
        final d = incomeDate(order);
        return d.year == now.year && d.month == now.month && d.day == now.day;
      }).fold(0, (sum, order) => sum + order.total);

  static int thisMonth(Iterable<OrderModel> orders, DateTime now) =>
      completed(orders).where((order) {
        final d = incomeDate(order);
        return d.year == now.year && d.month == now.month;
      }).fold(0, (sum, order) => sum + order.total);

  /// Kelompokkan per hari (atau per bulan), terbaru di atas.
  static List<IncomeGroup> group(
    Iterable<OrderModel> orders, {
    required bool monthly,
  }) {
    final buckets = <DateTime, List<OrderModel>>{};
    for (final order in completed(orders)) {
      final d = incomeDate(order);
      final key = monthly ? DateTime(d.year, d.month) : DateTime(d.year, d.month, d.day);
      buckets.putIfAbsent(key, () => []).add(order);
    }
    final groups = buckets.entries.map((entry) {
      final qty = <String, int>{};
      final revenue = <String, int>{};
      var total = 0;
      for (final order in entry.value) {
        total += order.total;
        for (final item in order.items) {
          final name = (item['name'] ?? '').toString();
          final q = (item['qty'] as num?)?.toInt() ?? 0;
          final price = (item['price'] as num?)?.toInt() ?? 0;
          qty.update(name, (v) => v + q, ifAbsent: () => q);
          revenue.update(name, (v) => v + q * price, ifAbsent: () => q * price);
        }
      }
      return IncomeGroup(
        period: entry.key,
        total: total,
        orderCount: entry.value.length,
        itemQty: qty,
        itemRevenue: revenue,
      );
    }).toList();
    groups.sort((a, b) => b.period.compareTo(a.period));
    return groups;
  }

  static const _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
    'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static String monthLabel(DateTime d) => '${_months[d.month - 1]} ${d.year}';

  static String dayLabel(DateTime d) =>
      '${d.day} ${_months[d.month - 1].substring(0, 3)} ${d.year}';
}
