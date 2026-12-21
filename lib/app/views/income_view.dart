import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/income_controller.dart';
import '../utils/rupiah.dart';
import 'widgets/state_widgets.dart';

class IncomeView extends GetView<IncomeController> {
  const IncomeView({super.key});

  static const Color teal = Color(0xFF0F766E);
  static const Color navy = Color(0xFF172B4D);
  static const Color slate = Color(0xFF475569);
  static const Color softBg = Color(0xFFF1F5F9);

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: const Text(
            'Rekap penghasilan',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        body: Obx(() {
          if (controller.isLoading) return const LoadingBox();

          if (controller.errorMessage != null) {
            return ErrorBox(
              message: controller.errorMessage!,
              onRetry: controller.retry,
            );
          }

          final groups = controller.groups;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Ringkasan penghasilan
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFCCFBF1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet_outlined,
                            color: teal,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Total penghasilan',
                          style: TextStyle(
                            color: slate,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      formatRupiah(controller.totalIncome),
                      style: const TextStyle(
                        color: navy,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          color: teal,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${controller.completedCount} pesanan selesai',
                          style: const TextStyle(
                            color: slate,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(
                      color: Color(0xFFE2E8F0),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _IncomeInfo(
                            label: 'Rata-rata',
                            value: formatRupiah(controller.average),
                          ),
                        ),
                        Expanded(
                          child: _IncomeInfo(
                            label: 'Hari ini',
                            value: formatRupiah(controller.todayIncome),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: softBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_outlined,
                            color: teal,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Penghasilan bulan ini',
                              style: TextStyle(
                                color: slate,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            formatRupiah(controller.monthIncome),
                            style: const TextStyle(
                              color: navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Informasi perhitungan
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFCCFBF1).withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: teal,
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Penghasilan dihitung otomatis dari pesanan '
                        'yang berstatus selesai.',
                        style: TextStyle(
                          color: slate,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Riwayat penghasilan
              const Text(
                'Riwayat penghasilan',
                style: TextStyle(
                  color: navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),

              SegmentedButton<bool>(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                    (states) {
                      if (states.contains(WidgetState.selected)) {
                        return teal;
                      }
                      return Colors.white;
                    },
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith<Color?>(
                    (states) {
                      if (states.contains(WidgetState.selected)) {
                        return Colors.white;
                      }
                      return slate;
                    },
                  ),
                  side: const WidgetStatePropertyAll(
                    BorderSide(
                      color: Color(0xFFE2E8F0),
                    ),
                  ),
                ),
                segments: const [
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.today_outlined),
                    label: Text('Per hari'),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.calendar_month_outlined),
                    label: Text('Per bulan'),
                  ),
                ],
                selected: {controller.monthly.value},
                onSelectionChanged: (s) => controller.setMonthly(s.first),
              ),

              const SizedBox(height: 16),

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
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        childrenPadding: const EdgeInsets.only(
                          left: 16,
                          right: 16,
                          bottom: 12,
                        ),
                        iconColor: teal,
                        collapsedIconColor: slate,
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: softBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.receipt_long_outlined,
                            color: teal,
                            size: 22,
                          ),
                        ),
                        title: Text(
                          controller.labelOf(group),
                          style: const TextStyle(
                            color: navy,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${group.orderCount} pesanan',
                            style: const TextStyle(
                              color: slate,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        trailing: Text(
                          formatRupiah(group.total),
                          style: const TextStyle(
                            color: teal,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        children: [
                          const Divider(
                            color: Color(0xFFE2E8F0),
                            height: 1,
                          ),
                          const SizedBox(height: 8),
                          for (final name in group.itemQty.keys)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${group.itemQty[name]}x $name',
                                      style: const TextStyle(
                                        color: slate,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    formatRupiah(
                                      group.itemRevenue[name] ?? 0,
                                    ),
                                    style: const TextStyle(
                                      color: navy,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
            ],
          );
        }),
      );
}

class _IncomeInfo extends StatelessWidget {
  final String label;
  final String value;

  const _IncomeInfo({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF172B4D),
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      );
}
