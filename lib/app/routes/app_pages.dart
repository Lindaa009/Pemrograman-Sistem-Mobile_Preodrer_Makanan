import 'package:get/get.dart';

import '../bindings/home_binding.dart';
import '../bindings/order_form_binding.dart';
import '../views/home_view.dart';
import '../views/login_view.dart';
import '../views/menu_form_view.dart';
import '../views/order_detail_view.dart';
import '../views/order_form_view.dart';
import 'app_routes.dart';

abstract class AppPages {
  static final pages = <GetPage>[
    GetPage(name: Routes.login, page: () => const LoginView()),
    GetPage(
        name: Routes.home,
        page: () => const HomeView(),
        binding: HomeBinding()),
    GetPage(name: Routes.menuForm, page: () => const MenuFormView()),
    GetPage(name: Routes.orderDetail, page: () => const OrderDetailView()),
    GetPage(
      name: Routes.orderForm,
      page: () => const OrderFormView(),
      binding: OrderFormBinding(),
    ),
  ];
}
