import 'package:shared_preferences/shared_preferences.dart';
import 'help.dart';

/// Remembers your list and the big day.
class Store {
  Store(this._p);
  final SharedPreferences _p;

  /// Null until the onboarding is done.
  Set<Help>? get picks => _p
      .getStringList('picks')
      ?.map((n) => Help.values.asNameMap()[n])
      .nonNulls
      .toSet();

  Map<Help, int> get booked => {
    for (final h in Help.values)
      if (_p.getInt('booked_${h.name}') case final i? when i < h.people.length)
        h: i,
  };

  void save(Set<Help> picks, [Map<Help, int> booked = const {}]) {
    _p.setStringList('picks', [for (final h in picks) h.name]);
    for (final h in Help.values) {
      final i = booked[h];
      i == null
          ? _p.remove('booked_${h.name}')
          : _p.setInt('booked_${h.name}', i);
    }
  }

  void clear() {
    save({});
    _p.remove('picks');
  }

  /// There is no date picker yet, so the day is set 48 days ahead.
  DateTime get wedding {
    final saved = _p.getInt('day');
    if (saved != null) return DateTime.fromMillisecondsSinceEpoch(saved);
    final n = DateTime.now(), d = DateTime(n.year, n.month, n.day + 48, 12);
    _p.setInt('day', d.millisecondsSinceEpoch);
    return d;
  }
}
