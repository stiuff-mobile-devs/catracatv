import 'package:catracatv/app/data/services/device_status_service.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/tv_clock.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum StatusKind {
  ok(Colors.greenAccent),
  attention(Colors.orangeAccent),
  warning(Colors.amber),
  checking(Colors.white70);

  const StatusKind(this.color);

  final Color color;
}

/// Uma situação, sempre com ícone e palavra, nunca só com a cor.
class StatusLine extends StatelessWidget {
  const StatusLine(this.kind, this.icon, this.text, {super.key});

  final StatusKind kind;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: kind.color, size: 40),
        const SizedBox(width: 16),
        Flexible(
          child: Text(text, style: TextStyle(color: kind.color, fontSize: 32)),
        ),
      ],
    );
  }
}

class InternetStatusLine extends GetView<DeviceStatusService> {
  const InternetStatusLine({super.key});

  @override
  Widget build(BuildContext context) => Obx(
    () => switch (controller.hasInternet.value) {
      null => const StatusLine(
        StatusKind.checking,
        Icons.sync,
        AppTexts.checkingInternet,
      ),
      true => const StatusLine(
        StatusKind.ok,
        Icons.wifi,
        AppTexts.internetConnected,
      ),
      false => const StatusLine(
        StatusKind.attention,
        Icons.wifi_off,
        AppTexts.noInternet,
      ),
    },
  );
}

class SctmStatusLine extends GetView<DeviceStatusService> {
  const SctmStatusLine({super.key});

  @override
  Widget build(BuildContext context) => Obx(
    () => switch (controller.sctmOnline) {
      null => const StatusLine(
        StatusKind.checking,
        Icons.sync,
        AppTexts.checkingSctm,
      ),
      true => const StatusLine(
        StatusKind.ok,
        Icons.cloud_done,
        AppTexts.sctmActive,
      ),
      false => const StatusLine(
        StatusKind.attention,
        Icons.cloud_off,
        AppTexts.contingency,
      ),
    },
  );
}

class PendingMealsStatusLine extends GetView<DeviceStatusService> {
  const PendingMealsStatusLine({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final count = controller.pendingMeals.value;
    if (controller.pendingUnavailable.value) {
      return const StatusLine(
        StatusKind.attention,
        Icons.help_outline,
        AppTexts.pendingMealsUnavailable,
      );
    }
    return switch (count) {
      null => const StatusLine(
        StatusKind.checking,
        Icons.sync,
        AppTexts.countingPendingMeals,
      ),
      0 => const StatusLine(
        StatusKind.ok,
        Icons.check_circle,
        AppTexts.allMealsRegistered,
      ),
      _ => StatusLine(
        StatusKind.attention,
        Icons.cloud_upload,
        AppTexts.pendingMeals(count),
      ),
    };
  });
}

/// Data e hora da TV e se elas conferem com as do servidor.
class ClockStatusLine extends GetView<DeviceStatusService> {
  const ClockStatusLine({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final check = controller.clock.value;
    return ClockBuilder(
      builder: (now) {
        final dateTime = '${formatDate(now)} ${formatTime(now)}';
        return switch (check) {
          ClockCheck.ok => StatusLine(
            StatusKind.ok,
            Icons.schedule,
            '$dateTime, ${AppTexts.clockOk}',
          ),
          ClockCheck.unknown => StatusLine(
            StatusKind.checking,
            Icons.schedule,
            '$dateTime, ${AppTexts.clockUnknown}',
          ),
          ClockCheck.wrongTime => const StatusLine(
            StatusKind.warning,
            Icons.warning_amber,
            AppTexts.clockWrongTime,
          ),
          ClockCheck.wrongTimeZone => const StatusLine(
            StatusKind.warning,
            Icons.warning_amber,
            AppTexts.clockWrongTimeZone,
          ),
        };
      },
    );
  });
}
