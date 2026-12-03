import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;

  /// Cities present in [items], sorted, without blanks. Feeds the filter.
  List<String> get cities =>
      {for (final u in items) u.address.city}
          .where((c) => c.isNotEmpty)
          .toList()
        ..sort();

  /// The filter rule: null means "all cities".
  List<User> visibleIn(String? city) => city == null
      ? items
      : [
          for (final u in items)
            if (u.address.city == city) u,
        ];

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      error = e;
      fromCache = false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<ApiException?> create(User draft) async {
    try {
      final created = await _repo.create(draft);
      items = [created, ...items];
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }
}
