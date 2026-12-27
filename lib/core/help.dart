import 'package:flutter/painting.dart';

/// Someone you can book.
class Person {
  const Person(this.name, this.rating, this.weddings, this.price);
  final String name;
  final double rating;
  final int weddings, price;
}

/// The services you can ask for, each with its 3D object.
/// The people and prices are made up.
enum Help {
  mehndi('Mehndi', 'cone', 'artists', 'Mehndi night', -2, Color(0xFFD9F0E3), [
    Person('Sara’s Henna', 4.9, 212, 8000),
    Person('Noor Mehndi Art', 4.8, 164, 6500),
    Person('Rang by Hina', 4.7, 98, 5000),
  ]),
  photos(
    'Photos',
    'camera',
    'photographers',
    'All three days',
    -2,
    Color(0xFFFADDE8),
    [
      Person('Bilal and Co', 4.9, 140, 45000),
      Person('Golden Hour Films', 4.8, 87, 38000),
      Person('Candid by Meera', 4.8, 62, 25000),
    ],
  ),
  flowers(
    'Flowers',
    'marigold',
    'florists',
    'Stage and entrance',
    0,
    Color(0xFFFFE6CC),
    [
      Person('Genda Phool', 4.9, 175, 22000),
      Person('Petal and Stem', 4.8, 120, 18000),
      Person('The Garland Shop', 4.6, 93, 12000),
    ],
  ),
  music('Music', 'dhol', 'players', 'Sangeet', -1, Color(0xFFFCDDDD), [
    Person('Dhol Brothers', 4.9, 260, 9000),
    Person('Beats of Punjab', 4.8, 188, 7500),
    Person('DJ Kabir', 4.7, 134, 6000),
  ]),
  dinner('Dinner', 'dome', 'caterers', '250 guests', 0, Color(0xFFF8ECCB), [
    Person('Shahi Dawat', 4.9, 310, 180000),
    Person('Spice Route', 4.8, 205, 150000),
    Person('Home Style Feasts', 4.7, 118, 110000),
  ]),
  jewellery(
    'Jewellery',
    'bangles',
    'jewellers',
    'For the bride',
    -7,
    Color(0xFFEBE3FA),
    [
      Person('Kundan House', 4.9, 156, 60000),
      Person('Chandni Jewels', 4.8, 131, 42000),
      Person('Bangle Bazaar', 4.7, 240, 4000),
    ],
  );

  const Help(
    this.label,
    this.sprite,
    this.who,
    this.when,
    this.day,
    this.tint,
    this.people,
  );
  final String label, sprite, who, when;

  /// Days from the wedding itself.
  final int day;
  final Color tint;
  final List<Person> people;

  int get cheapest =>
      people.map((p) => p.price).reduce((a, b) => a < b ? a : b);
  double get best =>
      people.map((p) => p.rating).reduce((a, b) => a > b ? a : b);
}

/// 180000 reads as ₹1,80,000.
String rupees(int n) {
  final s = '$n';
  if (s.length <= 3) return '₹$s';
  var head = s.substring(0, s.length - 3);
  final parts = <String>[s.substring(s.length - 3)];
  while (head.length > 2) {
    parts.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  return '₹${[head, ...parts].join(',')}';
}
