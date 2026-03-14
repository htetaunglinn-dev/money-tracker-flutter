class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    this.currency = 'USD',
    this.avatar,
  });

  /// MongoDB _id serialized as String
  final String id;
  final String email;
  final String name;
  final String currency;
  final String? avatar;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? json['_id'] as String,
      email: json['email'] as String,
      name: (json['name'] ?? json['username'] ?? '') as String,
      currency: (json['currency'] ?? 'USD') as String,
      avatar: json['avatar'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'currency': currency,
        if (avatar != null) 'avatar': avatar,
      };
}
