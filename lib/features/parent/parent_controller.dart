import 'package:get/get.dart';
import 'package:campusride/data/models/bus_model.dart';
import 'package:campusride/data/models/route_model.dart';
import 'package:campusride/data/models/driver_trip_model.dart';
import 'package:campusride/data/models/parent_student.dart';
import 'package:campusride/data/repositories/demo_transport_store.dart';
import 'package:campusride/features/auth/auth_controller.dart';

class ParentController extends GetxController {
  final auth = Get.find<AuthController>();
  final store = DemoTransportStore.instance;
  final tab = 0.obs;
  final selectedId = ''.obs;
  final loading = false.obs;
  final error = ''.obs;
  final bus = Rxn<BusModel>();
  final route = Rxn<RouteModel>();
  final trip = Rxn<DriverTripModel>();
  final signal = 'Simulation'.obs;
  final updated = Rxn<DateTime>();
  final date = Rxn<DateTime>();
  final recenter = 0.obs;

  List<ParentStudent> get children => store.children(auth.currentUser.value);
  ParentStudent? get selected => children.isEmpty
      ? null
      : store.child(auth.currentUser.value, selectedId.value);
  JourneyStatus get status =>
      store.status(auth.currentUser.value, selectedId.value, trip.value);
  int? get eta => trip.value?.isActive == true && signal.value == 'Simulation'
      ? ((route.value!.stops.length - trip.value!.currentStopIndex) * 3).clamp(
          1,
          60,
        )
      : null;

  @override
  void onInit() {
    super.onInit();
    if (children.isNotEmpty) selectedId.value = children.first.studentId;
    refreshData();
  }

  void select(String id) {
    store.child(auth.currentUser.value, id);
    selectedId.value = id;
    date.value = null;
    refreshData();
  }

  Future<void> refreshData() async {
    loading.value = true;
    error.value = '';
    try {
      if (selected == null) return;
      final vehicle = await store.driver.getAssignedVehicle();
      if (vehicle.id != selected!.busId) {
        throw StateError('No assigned shuttle');
      }
      bus.value = vehicle;
      route.value = await store.driver.getAssignedRoute();
      trip.value = await store.driver.getActiveTrip();
      updated.value = DateTime.now();
    } catch (_) {
      bus.value = null;
      route.value = null;
      error.value = 'Unable to load assigned transport. Please retry.';
    } finally {
      loading.value = false;
    }
  }
}
