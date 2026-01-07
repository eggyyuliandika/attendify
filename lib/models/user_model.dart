class UserModel {
  final String id;
  final String name;
  final String gender;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.gender,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      gender: json['gender'],
      role: json['role'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "gender": gender,
      "role": role,
    };
  }
}

