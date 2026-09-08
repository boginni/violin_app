import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/spectrum_controller.dart';
import 'controllers/spectrum_store.dart';
import 'pages/spectrum_page.dart';

class SpectrumRouteConfig extends AppRouteConfig {
  static const basePath = 'spectrum';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return SpectrumRoute();
  }
}

class SpectrumRoute extends AppRoute {
  SpectrumRoute();

  late final store = SpectrumStore();

  late final controller = SpectrumController(
    AppDependencies.get(),
    AppDependencies.get(),
    AppDependencies.get(),
    store: store,
  );

  @override
  String toPath() => Uri(
    path: '/${SpectrumRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return SpectrumPage(
      controller: controller,
    );
  }
}
