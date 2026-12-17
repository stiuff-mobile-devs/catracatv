import 'package:catracatv/app/modules/settings/controller/settings_controller.dart';
import 'package:catracatv/app/modules/settings/ui/widgets/settings_section.dart';
import 'package:catracatv/app/ui/app_texts.dart';
import 'package:catracatv/app/ui/widgets/status_lines.dart';
import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OperatorSection extends GetView<SettingsController> {
  const OperatorSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = controller.sessionState;
      return SettingsSection(
        title: AppTexts.operator,
        children: [
          Text(
            controller.operatorName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 36),
          ),
          Text(
            controller.operatorEmail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 32),
          ),
          _sessionLine(state),
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              if (state == SessionState.needsNewLogin)
                TvButton(
                  key: const ValueKey('signInAgain'),
                  icon: Icons.login,
                  label: AppTexts.signInAgain,
                  onPressed: controller.signInAgain,
                ),
              TvButton(
                key: const ValueKey('signOut'),
                icon: Icons.logout,
                label: AppTexts.signOut,
                onPressed: controller.askSignOut,
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _sessionLine(SessionState state) => switch (state) {
    SessionState.ok => const StatusLine(
      StatusKind.ok,
      Icons.verified_user,
      AppTexts.sessionOk,
    ),
    SessionState.renewing => const StatusLine(
      StatusKind.checking,
      Icons.sync,
      AppTexts.renewingSession,
    ),
    SessionState.renewalPending => const StatusLine(
      StatusKind.attention,
      Icons.schedule,
      AppTexts.renewalPending,
    ),
    SessionState.expiring => StatusLine(
      StatusKind.warning,
      Icons.warning_amber,
      AppTexts.sessionExpiring(controller.daysLeft),
    ),
    SessionState.needsNewLogin => const StatusLine(
      StatusKind.warning,
      Icons.warning_amber,
      AppTexts.signInAgainMessage,
    ),
  };
}
