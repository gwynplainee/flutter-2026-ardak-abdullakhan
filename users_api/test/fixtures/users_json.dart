import 'dart:convert';

const user1Json = r'''
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": { "lat": "-37.3159", "lng": "81.1496" }
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
''';

Map<String, dynamic> user1() => jsonDecode(user1Json) as Map<String, dynamic>;

/// The planted bug: the server sends lat as a NUMBER instead of a string.
Map<String, dynamic> user1WithNumericLat() {
  final json = user1();
  final address = json['address'] as Map<String, dynamic>;
  final geo = address['geo'] as Map<String, dynamic>;
  geo['lat'] = -37.3159;
  return json;
}
