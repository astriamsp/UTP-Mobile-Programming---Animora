
class Pet {
  final int? id;
  final String name;
  final String type;
  final String breed;
  final String age;

  Pet({
    this.id,
    required this.name,
    required this.type,
    required this.breed,
    required this.age,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'breed': breed,
      'age': age,
    };
  }

  factory Pet.fromMap(Map<String, dynamic> map) {
    return Pet(
      id: map['id'] as int?,
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      breed: map['breed'] ?? '',
      age: map['age'] ?? '',
    );
  }
}
