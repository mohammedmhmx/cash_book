import 'package:get/get.dart';

import '../core/db_helper.dart';
import '../features/auth/auth_controller.dart';
import '../features/home/tx_controller.dart';
import '../features/notebook/notebook_controller.dart';

class InitialBindings extends Bindings {
  @override
  void dependencies() {
    Get.put(DBHelper.i, permanent: true);
    Get.put(AuthController(), permanent: true);
    Get.put(TxController(), permanent: true);
    Get.put(NotebookController(), permanent: true);
  }
}