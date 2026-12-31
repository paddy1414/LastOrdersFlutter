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
    this.address = '',
    this.city = '',
    this.region = '',
    this.country = '',
    this.description = '',
    this.location,
  });

  final String title;
  final DateTime start;
  final String address;
  final String city;
  final String region;
  final String country;
  final String description;
  final GeoPoint? location;
}
