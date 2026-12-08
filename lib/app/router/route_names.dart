abstract final class RouteNames {
  static const String welcome = 'welcome';
  static const String profile = 'profile';
  static const String today = 'today';
  static const String tasks = 'tasks';
  static const String projects = 'projects';
  static const String calendar = 'calendar';
  static const String createTask = 'create-task';
  static const String taskDetails = 'task-details';
}

abstract final class RoutePaths {
  static const String welcome = '/welcome';
  static const String profile = '/profile';
  static const String today = '/today';
  static const String tasks = '/tasks';
  static const String projects = '/projects';
  static const String calendar = '/calendar';
  static const String createTask = '/tasks/create';
  static const String taskDetails = '/tasks/:id';

  static String taskDetailsLocation(String id, {String? returnTo}) {
    final encodedId = Uri.encodeComponent(id);
    if (returnTo != null && returnTo.isNotEmpty) {
      return '/tasks/$encodedId?returnTo=${Uri.encodeQueryComponent(returnTo)}';
    }
    return '/tasks/$encodedId';
  }

  static String createTaskLocation({String? returnTo, String? initialDateIso}) {
    final params = <String, String>{};
    if (returnTo != null && returnTo.isNotEmpty) {
      params['returnTo'] = returnTo;
    }
    if (initialDateIso != null && initialDateIso.isNotEmpty) {
      params['date'] = initialDateIso;
    }
    if (params.isEmpty) return createTask;
    return Uri(path: createTask, queryParameters: params).toString();
  }
}
