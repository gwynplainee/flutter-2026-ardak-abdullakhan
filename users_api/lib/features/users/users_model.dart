import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo; // the interface, never a concrete class

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;

  /// The filter rule: null means "all cities".
  List<User> visibleIn(String? city) => [
    for (final u in items)
      if (city == null || u.address.city == city) u,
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
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Lets ApiException propagate: the form decides what to show.
  Future<void> add(User draft) async {
    final created = await _repo.create(draft);
    items = [created, ...items]; // the server's id, at the top
    notifyListeners();
  }
}
