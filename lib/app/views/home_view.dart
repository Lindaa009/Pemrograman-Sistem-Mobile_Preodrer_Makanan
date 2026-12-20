import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import 'dashboard_view.dart';
import 'income_view.dart';
import 'menu_view.dart';
import 'orders_view.dart';
import 'profile_view.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  static const _pages = [
    DashboardView(),
    MenuView(),
    OrdersView(),
    IncomeView(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) => Obx(() => Scaffold(
        body: IndexedStack(index: controller.tabIndex.value, children: _pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.tabIndex.value,
          onDestinationSelected: controller.changeTab,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Beranda'),
            NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
            NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Pesanan'),
            NavigationDestination(icon: Icon(Icons.payments_outlined), label: 'Rekap'),
            NavigationDestination(icon: Icon(Icons.storefront), label: 'Profil'),
          ],
        ),
      ));
}
