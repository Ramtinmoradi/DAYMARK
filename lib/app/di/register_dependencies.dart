import 'package:get_it/get_it.dart';

import 'injection.config.dart';

Future<void> registerAllDependencies(GetIt sl) async {
  await initGetItDependencies(sl);
}
