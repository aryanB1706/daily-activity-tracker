import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/activity_model.dart';
import '../../../data/services/auth_service.dart';

class TrackingController extends GetxController {
  TrackingController({
    FirebaseFirestore? firestore,
    AuthService? authService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _authService = authService ?? Get.find<AuthService>();

  final FirebaseFirestore _firestore;
  final AuthService _authService;

  final stepsController = TextEditingController();
  final foodController = TextEditingController();
  final waterController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final todayActivity = Rxn<ActivityModel>();
  final historyActivities = <ActivityModel>[].obs;
  final isSaving = false.obs;

  Worker? _activityWorker;

  int get steps => todayActivity.value?.steps ?? 0;
  String get foodIntake => todayActivity.value?.foodIntake ?? 'Not logged';
  double get waterConsumption => todayActivity.value?.waterConsumption ?? 0;

  @override
  void onInit() {
    super.onInit();
    _activityWorker = ever<User?>(
      _authService.firebaseUser,
      _bindTodayActivityForUser,
    );
    _bindTodayActivityForUser(_authService.currentUser);
  }

  void populateFormWithTodayActivity() {
    final activity = todayActivity.value;
    stepsController.text = activity?.steps.toString() ?? '';
    foodController.text = activity?.foodIntake ?? '';
    waterController.text = activity?.waterConsumption.toString() ?? '';
  }

  Future<void> saveTodayActivity() async {
    if (isSaving.value || !(formKey.currentState?.validate() ?? false)) {
      return;
    }

    final userId = _authService.currentUser?.uid;
    if (userId == null) {
      _showError('Please log in again before saving activity.');
      return;
    }

    isSaving.value = true;

    final docId = _todayDocumentId();
    final activity = ActivityModel(
      id: docId,
      date: DateTime.now(),
      steps: int.parse(stepsController.text.trim()),
      foodIntake: foodController.text.trim(),
      waterConsumption: double.parse(waterController.text.trim()),
    );

    todayActivity.value = activity;
    _updateHistoryOptimistically(activity);
    isSaving.value = false;

    if (Get.isBottomSheetOpen ?? false) {
      Get.back<void>();
    }

    Get.snackbar(
      'Activity updated',
      'Today\'s progress has been updated.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );

    unawaited(_saveActivityToFirestore(userId, docId, activity));
  }

  String? validateSteps(String? value) {
    final number = int.tryParse(value?.trim() ?? '');

    if (number == null) {
      return 'Enter steps';
    }

    if (number < 0) {
      return 'Steps cannot be negative';
    }

    return null;
  }

  String? validateFood(String? value) {
    if ((value?.trim() ?? '').isEmpty) {
      return 'Enter food intake';
    }

    return null;
  }

  String? validateWater(String? value) {
    final number = double.tryParse(value?.trim() ?? '');

    if (number == null) {
      return 'Enter water in liters';
    }

    if (number < 0) {
      return 'Water cannot be negative';
    }

    return null;
  }

  void _bindTodayActivityForUser(User? user) {
    todayActivity.value = null;
    historyActivities.clear();

    if (user == null) {
      return;
    }

    todayActivity.bindStream(
      _activityDocument(user.uid, _todayDocumentId()).snapshots().map((doc) {
        if (!doc.exists) {
          return null;
        }

        return ActivityModel.fromFirestore(doc);
      }),
    );

    historyActivities.bindStream(
      _activitiesCollection(user.uid)
          .orderBy('date', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map(ActivityModel.fromFirestore)
                .toList(),
          ),
    );
  }

  CollectionReference<Map<String, dynamic>> _activitiesCollection(
    String userId,
  ) {
    return _firestore.collection('users').doc(userId).collection('activities');
  }

  DocumentReference<Map<String, dynamic>> _activityDocument(
    String userId,
    String docId,
  ) {
    return _activitiesCollection(userId).doc(docId);
  }

  Future<void> _saveActivityToFirestore(
    String userId,
    String docId,
    ActivityModel activity,
  ) async {
    try {
      await _activityDocument(userId, docId)
          .set(activity.toMap(), SetOptions(merge: true))
          .timeout(const Duration(seconds: 12));
    } on TimeoutException {
      Get.snackbar(
        'Still syncing',
        'Activity is saved locally and will sync when Firestore responds.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (_) {
      _showError('Unable to sync activity to Firestore right now.');
    }
  }

  void _updateHistoryOptimistically(ActivityModel activity) {
    final activities = [...historyActivities];
    final existingIndex = activities.indexWhere((item) => item.id == activity.id);

    if (existingIndex == -1) {
      activities.add(activity);
    } else {
      activities[existingIndex] = activity;
    }

    activities.sort((first, second) => second.date.compareTo(first.date));
    historyActivities.value = activities;
  }

  String _todayDocumentId() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');

    return '${now.year}-$month-$day';
  }

  void _showError(String message) {
    Get.snackbar(
      'Activity not saved',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      backgroundColor: Colors.red.shade50,
      colorText: Colors.red.shade900,
      icon: Icon(Icons.error_outline_rounded, color: Colors.red.shade700),
    );
  }

  @override
  void onClose() {
    _activityWorker?.dispose();
    stepsController.dispose();
    foodController.dispose();
    waterController.dispose();
    super.onClose();
  }
}
