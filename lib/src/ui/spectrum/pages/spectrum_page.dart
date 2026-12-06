import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:violin_l10n/violin_l10n.dart';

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
            SpectrumStoreIdleState() => Stack(
              children: [
                SpectrumIdleComponent(
                  onStart: controller.start,
                ),
                _ReloadButton(onPressed: controller.init),
              ],
            ),
            SpectrumStoreListeningState(:final spectrum, :final program) =>
              Stack(
                children: [
                  SpectrumListeningComponent(
                    spectrum: spectrum,
                    program: program,
                    onStop: controller.stop,
                  ),
                  _ReloadButton(onPressed: controller.init),
                ],
              ),
          };
        },
      ),
    );
  }
}

class _ReloadButton extends StatelessWidget {
  const _ReloadButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      child: Text(context.l10n.reload),
    );
  }
}
