
class PlaceModel {
  final String id;
  final String name;
  final String category;
  final String address;
  final String governorate;
  final double latitude;
  final double longitude;
  final String phone;
  final bool isOpen;

  PlaceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.governorate,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.isOpen,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'address': address,
      'governorate': governorate,
      'latitude': latitude,
      'longitude': longitude,
      'phone': phone,
      'isOpen': isOpen,
    };
  }

  factory PlaceModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return PlaceModel(
      id: id,
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      address: map['address'] ?? '',
      governorate: map['governorate'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      phone: map['phone'] ?? '',
      isOpen: map['isOpen'] ?? false,
    );
  }
}
