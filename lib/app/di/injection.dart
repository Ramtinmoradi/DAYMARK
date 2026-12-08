import 'package:get_it/get_it.dart';

import 'register_dependencies.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  await registerAllDependencies(getIt);
}
