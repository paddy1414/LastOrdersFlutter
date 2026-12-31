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
    this.admin = false,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    firstName: json['firstName'] as String,
    lastName: json['lastName'] as String,
    email: json['email'] as String,
    // Missing from logins saved by older versions.
    admin: json['admin'] as bool? ?? false,
  );

  final int id;
  final String firstName;
  final String lastName;
  final String email;

  /// Only decides what to show. The server checks again.
  final bool admin;

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'admin': admin,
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

class Bar {
  const Bar({
    required this.id,
    required this.name,
    this.address = '',
    this.location,
    this.phone = '',
    this.openingHours = '',
    this.wheelchairAccessible = false,
    this.pictureUrl = '',
    this.webUrl = '',
    this.rating = const Rating(null, 0),
  });

  factory Bar.fromJson(Map<String, dynamic> json) {
    final latitude = json['latitude'] as num?;
    final longitude = json['longitude'] as num?;
    return Bar(
      id: json['id'] as int,
      name: json['name'] as String,
      address: json['address'] as String,
      location: latitude == null || longitude == null
          ? null
          : GeoPoint(latitude.toDouble(), longitude.toDouble()),
      phone: json['phone'] as String,
      openingHours: json['openingHours'] as String,
      wheelchairAccessible: json['wheelchairAccessible'] as bool,
      pictureUrl: json['pictureUrl'] as String,
      webUrl: json['webUrl'] as String,
      rating: Rating.fromJson(json),
    );
  }

  final int id;
  final String name;
  final String address;
  final GeoPoint? location;
  final String phone;
  final String openingHours;
  final bool wheelchairAccessible;
  final String pictureUrl;
  final String webUrl;
  final Rating rating;
}

/// A pub or bar on OpenStreetMap that isn't in the app yet.
class OsmPlace {
  const OsmPlace({
    required this.id,
    required this.name,
    required this.address,
    required this.location,
  });

  factory OsmPlace.fromJson(Map<String, dynamic> json) => OsmPlace(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String,
    location: GeoPoint(
      (json['latitude'] as num).toDouble(),
      (json['longitude'] as num).toDouble(),
    ),
  );

  final String id;
  final String name;
  final String address;
  final GeoPoint location;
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
