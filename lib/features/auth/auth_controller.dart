import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class AuthController extends GetxController {
  final _box = GetStorage();
  final isLoggedIn = false.obs;

  @override
  void onInit() {
    isLoggedIn.value = _box.read('loggedIn') ?? false;
    super.onInit();
  }

  bool login(String u, String p) {
    // MVP: local simple auth (ممكن تربطه API لاحقاً)
    if (u.trim().isEmpty || p.trim().isEmpty) return false;
    _box.write('loggedIn', true);
    _box.write('username', u.trim());
    isLoggedIn.value = true;
    return true;
  }

  void logout() {
    _box.write('loggedIn', false);
    isLoggedIn.value = false;
  }

  String get username => _box.read('username') ?? 'MR';
}