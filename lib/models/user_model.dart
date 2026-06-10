class UserModel {
  final String id;
  final String name;
  final String email;
  final String? password;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.password,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        password: json['password'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
      };

  UserModel copyWith({String? name, String? email}) => UserModel(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        password: password,
      );
}
