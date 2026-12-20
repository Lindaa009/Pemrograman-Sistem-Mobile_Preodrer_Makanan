import 'package:get/get.dart';

import '../data/models/order_model.dart';
import '../utils/income_report.dart';
import 'order_controller.dart';

/// Penghasilan dihitung otomatis dari pesanan selesai di [OrderController].
/// Tidak ada data terpisah yang perlu diisi penjual.
class IncomeController extends GetxController {
  final OrderController _orders;
  IncomeController(this._orders);

  final monthly = false.obs;

  List<OrderModel> get orders => _orders.orders;
  bool get isLoading => _orders.isLoading.value;
  String? get errorMessage => _orders.errorMessage.value;

  void retry() => _orders.listen();
  void setMonthly(bool value) => monthly.value = value;

  int get todayIncome => IncomeReport.today(orders, DateTime.now());
  int get monthIncome => IncomeReport.thisMonth(orders, DateTime.now());
  int get totalIncome => IncomeReport.total(orders);
  int get completedCount => IncomeReport.completed(orders).length;
  int get average => completedCount == 0 ? 0 : totalIncome ~/ completedCount;

  List<IncomeGroup> get groups =>
      IncomeReport.group(orders, monthly: monthly.value);

  String labelOf(IncomeGroup group) => monthly.value
      ? IncomeReport.monthLabel(group.period)
      : IncomeReport.dayLabel(group.period);
}
