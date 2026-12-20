import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/income_controller.dart';
import '../utils/rupiah.dart';
import 'widgets/state_widgets.dart';

class IncomeView extends GetView<IncomeController> {
  const IncomeView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Rekap penghasilan')),
        body: Obx(() {
          if (controller.isLoading) return const LoadingBox();
          if (controller.errorMessage != null) {
            return ErrorBox(
              message: controller.errorMessage!,
              onRetry: controller.retry,
            );
          }
          final groups = controller.groups;
          return ListView(padding: const EdgeInsets.all(16), children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total penghasilan'),
                    Text(
                      formatRupiah(controller.totalIncome),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${controller.completedCount} pesanan selesai · '
                      'rata-rata ${formatRupiah(controller.average)}',
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hari ini ${formatRupiah(controller.todayIncome)} · '
                      'bulan ini ${formatRupiah(controller.monthIncome)}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Dihitung otomatis dari pesanan berstatus selesai.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Per hari')),
                ButtonSegment(value: true, label: Text('Per bulan')),
              ],
              selected: {controller.monthly.value},
              onSelectionChanged: (s) => controller.setMonthly(s.first),
            ),
            const SizedBox(height: 12),
            if (groups.isEmpty)
              const SizedBox(
                height: 200,
                child: EmptyBox(
                  title: 'Belum ada penghasilan',
                  subtitle:
                      'Penghasilan tercatat saat pesanan ditandai selesai.',
                ),
              )
            else
              for (final group in groups)
                Card(
                  child: ExpansionTile(
                    title: Text(controller.labelOf(group)),
                    subtitle: Text('${group.orderCount} pesanan'),
                    trailing: Text(
                      formatRupiah(group.total),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    children: [
                      for (final name in group.itemQty.keys)
                        ListTile(
                          dense: true,
                          title: Text('${group.itemQty[name]}x $name'),
                          trailing:
                              Text(formatRupiah(group.itemRevenue[name] ?? 0)),
                        ),
                    ],
                  ),
                ),
          ]);
        }),
      );
}
