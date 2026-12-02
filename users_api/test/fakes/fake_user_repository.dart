import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

const fakeUsers = [
  User(
    id: 1,
    name: 'Leanne Graham',
    username: 'Bret',
    email: 'Sincere@april.biz',
    phone: '1-770-736-8031 x56442',
    website: 'hildegard.org',
    address: Address(
      street: 'Kulas Light',
      suite: 'Apt. 556',
      city: 'Gwenborough',
      zipcode: '92998-3874',
      geo: Geo(lat: -37.3159, lng: 81.1496),
    ),
    company: (
      name: 'Romaguera-Crona',
      catchPhrase: 'Multi-layered client-server neural-net',
    ),
  ),
  User(
    id: 2,
    name: 'Ervin Howell',
    username: 'Antonette',
    email: 'Shanna@melissa.tv',
    phone: '010-692-6593 x09125',
    website: 'anastasia.net',
    address: Address(
      street: 'Victor Plains',
      suite: 'Suite 879',
      city: 'Wisokyburgh',
      zipcode: '90566-7771',
      geo: Geo(lat: -43.9509, lng: -34.4618),
    ),
    company: (
      name: 'Deckow-Crist',
      catchPhrase: 'Proactive didactic contingency',
    ),
  ),
];

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  /// Public and mutable on purpose: a test can change it between steps.
  bool fail;
  Duration delay;

  Future<void> _answer() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _answer();
    return (items: fakeUsers, fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _answer();
    for (final u in fakeUsers) {
      if (u.id == id) return u;
    }
    throw const NotFoundException();
  }

  @override
  Future<User> create(User draft) async {
    await _answer();
    return User(
      id: 3, // the "server" assigns it
      name: draft.name,
      username: draft.username,
      email: draft.email,
      phone: draft.phone,
      website: draft.website,
      address: draft.address,
      company: draft.company,
    );
  }
}
