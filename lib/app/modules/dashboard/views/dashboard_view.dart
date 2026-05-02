import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/tracking_controller.dart';

class DashboardView extends GetView<TrackingController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Today',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Your current activity snapshot',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            Obx(
              () => Column(
                children: [
                  _MetricTile(
                    icon: Icons.directions_walk_rounded,
                    label: 'Steps',
                    value: controller.steps.toString(),
                    accentColor: Colors.teal,
                  ),
                  const SizedBox(height: 12),
                  _MetricTile(
                    icon: Icons.restaurant_rounded,
                    label: 'Food',
                    value: controller.foodIntake,
                    accentColor: Colors.deepOrange,
                  ),
                  const SizedBox(height: 12),
                  _MetricTile(
                    icon: Icons.water_drop_rounded,
                    label: 'Water',
                    value: '${controller.waterConsumption.toStringAsFixed(1)} L',
                    accentColor: Colors.blue,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTrackingForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Today'),
      ),
    );
  }

  void _openTrackingForm(BuildContext context) {
    controller.populateFormWithTodayActivity();

    Get.bottomSheet<void>(
      _TrackingForm(controller: controller),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: accentColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackingForm extends StatelessWidget {
  const _TrackingForm({required this.controller});

  final TrackingController controller;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Material(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: controller.formKey,
              child: Obx(
                () => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Update Today',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: Get.back,
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: controller.stepsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Steps',
                        prefixIcon: Icon(Icons.directions_walk_rounded),
                      ),
                      validator: controller.validateSteps,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: controller.foodController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Food intake',
                        prefixIcon: Icon(Icons.restaurant_rounded),
                      ),
                      validator: controller.validateFood,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: controller.waterController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Water in liters',
                        prefixIcon: Icon(Icons.water_drop_rounded),
                      ),
                      validator: controller.validateWater,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: controller.isSaving.value
                          ? null
                          : controller.saveTodayActivity,
                      icon: controller.isSaving.value
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_rounded),
                      label: const Text('Save Activity'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
