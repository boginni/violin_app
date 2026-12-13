import 'package:flutter/material.dart';
import 'package:violin_l10n/violin_l10n.dart';

import '../../../domain/failures/permission_failure.dart';
import '../components/reload_button.dart';
import '../components/spectrum_failure_component.dart';
import '../components/spectrum_idle_component.dart';
import '../components/spectrum_listening_component.dart';
import '../controllers/spectrum_controller.dart';
import '../controllers/spectrum_store.dart';

class SpectrumPage extends StatefulWidget {
  const SpectrumPage({
    super.key,
    required this.controller,
  });

  final SpectrumController controller;

  @override
  State<SpectrumPage> createState() => _SpectrumPageState();
}

class _SpectrumPageState extends State<SpectrumPage> {
  SpectrumController get controller => widget.controller;

  SpectrumStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: store,
        builder: (context, child) {
          return switch (store.state) {
            SpectrumStoreInitialState() => const Offstage(),
            SpectrumStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            SpectrumStoreFailureState(:final failure) =>
              SpectrumFailureComponent(
                message: failure is PermissionFailure
                    ? context.l10n.microphone_permission_denied
                    : context.l10n.unknown_error,
                onRetry: controller.init,
              ),
            SpectrumStoreSuccessState(isListening: false) => Stack(
              children: [
                SpectrumIdleComponent(
                  onStart: controller.start,
                ),
                ReloadButton(onPressed: controller.init),
              ],
            ),
            SpectrumStoreSuccessState(:final spectrum, :final program) => Stack(
              children: [
                SpectrumListeningComponent(
                  spectrum: spectrum,
                  program: program,
                ),
                ReloadButton(onPressed: controller.init),
              ],
            ),
          };
        },
      ),
    );
  }
}
