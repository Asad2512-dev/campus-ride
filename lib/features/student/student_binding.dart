import 'package:get/get.dart';
import 'package:campusride/features/student/student_controller.dart';

/// Dependency injection for the Student experience.
class StudentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StudentController>(() => StudentController(), fenix: true);
  }
}
