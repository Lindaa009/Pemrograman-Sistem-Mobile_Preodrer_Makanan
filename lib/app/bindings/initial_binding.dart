import 'dart:async';

import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../data/services/auth_service.dart';
import '../data/services/image_picker_service.dart';
import '../data/services/local_db_service.dart';
import '../data/services/menu_service.dart';
import '../data/services/notification_service.dart';
import '../data/services/order_service.dart';
import '../data/services/whatsapp_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthService(), permanent: true);
    Get.put(MenuService(), permanent: true);
    Get.put(OrderService(), permanent: true);
    Get.put(WhatsAppService(), permanent: true);
    Get.put(LocalDbService(), permanent: true);
    Get.put(ImagePickerService(), permanent: true);
    final notifications = NotificationService();
    Get.put(notifications, permanent: true);
    unawaited(notifications.init());
    Get.put(AuthController(Get.find()), permanent: true);
  }
}
