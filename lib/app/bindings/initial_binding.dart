import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../data/services/auth_service.dart';
import '../data/services/local_db_service.dart';
import '../data/services/menu_service.dart';
import '../data/services/notification_service.dart';
import '../data/services/order_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthService(), permanent: true);
    Get.put(MenuService(), permanent: true);
    Get.put(OrderService(), permanent: true);
    Get.put(LocalDbService(), permanent: true);
    Get.put(NotificationService()..init(), permanent: true);
    Get.put(AuthController(Get.find()), permanent: true);
  }
}
