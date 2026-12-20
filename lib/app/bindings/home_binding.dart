import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../controllers/income_controller.dart';
import '../controllers/menu_manage_controller.dart';
import '../controllers/order_controller.dart';
import '../data/services/notification_service.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(HomeController());
    Get.put(
      MenuManageController(
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
      ),
      permanent: true,
    );
    Get.put(
      OrderController(
        Get.find(),
        Get.find(),
        Get.find<NotificationService>(),
        Get.find(),
      ),
      permanent: true,
    );
    Get.put(IncomeController(Get.find<OrderController>()), permanent: true);
  }
}
