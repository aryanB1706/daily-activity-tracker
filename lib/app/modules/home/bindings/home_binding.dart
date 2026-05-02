import 'package:get/get.dart';

import '../../dashboard/controllers/tracking_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<TrackingController>(() => TrackingController());
  }
}
