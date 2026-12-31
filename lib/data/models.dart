class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

class User {
  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    firstName: json['firstName'] as String,
    lastName: json['lastName'] as String,
    email: json['email'] as String,
  );

  final int id;
  final String firstName;
  final String lastName;
  final String email;

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
  };
}

/// A bar's average, or a null [average] when nobody has rated it.
class Rating {
  const Rating(this.average, this.count);

  factory Rating.fromJson(Map<String, dynamic> json) => Rating(
    (json['averageRating'] as num?)?.toDouble(),
    json['ratingCount'] as int,
  );

  final double? average;
  final int count;
}

enum PlaceKind {
  bar('Bars around you', 'Search bars', 'No bars found.'),
  restaurant('Restaurants', 'Search restaurants', 'No restaurants found.');

  const PlaceKind(this.title, this.searchHint, this.noneFound);

  final String title;
  final String searchHint;
  final String noneFound;
}

/// A bar or restaurant.
class Bar {
  const Bar({
    this.id,
    this.osmId,
    this.kind = PlaceKind.bar,
    required this.name,
    this.address = '',
    this.location,
    this.phone = '',
    this.openingHours = '',
    this.wheelchairAccessible = false,
    this.pictureUrl = '',
    this.pictureCredit = '',
    this.webUrl = '',
    this.rating = const Rating(null, 0),
  });

  factory Bar.fromJson(Map<String, dynamic> json) {
    final latitude = json['latitude'] as num?;
    final longitude = json['longitude'] as num?;
    return Bar(
      id: json['id'] as int?,
      osmId: json['osmId'] as String?,
      kind: json['kind'] == PlaceKind.restaurant.name
          ? PlaceKind.restaurant
          : PlaceKind.bar,
      name: json['name'] as String,
      address: json['address'] as String,
      location: latitude == null || longitude == null
          ? null
          : GeoPoint(latitude.toDouble(), longitude.toDouble()),
      phone: json['phone'] as String,
      openingHours: json['openingHours'] as String,
      wheelchairAccessible: json['wheelchairAccessible'] as bool,
      pictureUrl: json['pictureUrl'] as String,
      // Missing from servers older than this app.
      pictureCredit: json['pictureCredit'] as String? ?? '',
      webUrl: json['webUrl'] as String,
      rating: Rating.fromJson(json),
    );
  }

  /// Null until someone rates it or comments on it, which saves it.
  final int? id;

  /// Its id on OpenStreetMap, unless it was added by hand.
  final String? osmId;
  final PlaceKind kind;

  /// How requests refer to it.
  String get query =>
      osmId == null ? 'barId=$id' : 'osmId=${Uri.encodeQueryComponent(osmId!)}';

  final String name;
  final String address;
  final GeoPoint? location;
  final String phone;
  final String openingHours;
  final bool wheelchairAccessible;

  /// Relative to the API's address if someone added it in the app.
  final String pictureUrl;

  /// Who took it, and its licence if it has one.
  final String pictureCredit;
  final String webUrl;
  final Rating rating;
}

class Comment {
  const Comment({required this.author, required this.text});

  factory Comment.fromJson(Map<String, dynamic> json) =>
      Comment(author: json['author'] as String, text: json['text'] as String);

  final String author;
  final String text;
}

class Event {
  const Event({
    required this.title,
    required this.start,
    this.hasTime = true,
    this.venue = '',
    this.address = '',
    this.description = '',
    this.pictureUrl = '',
    this.webUrl = '',
    this.location,
    this.credit = '',
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    final latitude = json['latitude'] as num?;
    final longitude = json['longitude'] as num?;
    return Event(
      title: json['title'] as String,
      start: DateTime.parse(json['start'] as String),
      hasTime: json['hasTime'] as bool,
      venue: json['venue'] as String,
      address: json['address'] as String,
      description: json['description'] as String,
      pictureUrl: json['pictureUrl'] as String,
      webUrl: json['webUrl'] as String,
      location: latitude == null || longitude == null
          ? null
          : GeoPoint(latitude.toDouble(), longitude.toDouble()),
      credit: json['credit'] as String,
    );
  }

  final String title;

  /// In the venue's local time.
  final DateTime start;

  /// False when only the date has been announced.
  final bool hasTime;
  final String venue;
  final String address;
  final String description;
  final String pictureUrl;

  /// Who supplied the listing, when that needs showing.
  final String credit;

  /// Where to read more or buy tickets.
  final String webUrl;
  final GeoPoint? location;
}
