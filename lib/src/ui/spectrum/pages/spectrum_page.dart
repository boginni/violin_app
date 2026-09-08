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
    controller.loadPage();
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
          return switch (store.pageState) {
            SpectrumPageInitialState() => Offstage(),
            SpectrumPageLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            SpectrumPageFailureState() => SpectrumFailureComponent(
              message: context.l10n.unknown_error,
              onRetry: controller.loadPage,
            ),
            SpectrumPagePermissionFailureState() => SpectrumFailureComponent(
              message: context.l10n.microphone_permission_denied,
              onRetry: controller.loadPage,
            ),
            SpectrumPageSuccessState(:final program) => Stack(
              children: [
                switch (store.state) {
                  SpectrumStoreIdleState() => SpectrumIdleComponent(
                    onStart: controller.start,
                  ),
                  SpectrumStoreListeningState(:final spectrum) =>
                    SpectrumListeningComponent(
                      spectrum: spectrum,
                      program: program,
                      onStop: controller.stop,
                    ),
                  SpectrumStoreFailureState() => throw UnimplementedError(),
                },
                FilledButton(
                  onPressed: () {
                    controller.loadPage();
                  },
                  child: Text('Reload'),
                ),
              ],
            ),
          };
        },
      ),
    );
  }
}
