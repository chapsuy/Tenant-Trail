class Unit {
  const Unit({
    required this.id,
    required this.landlordId,
    required this.address,
    required this.unitNumber,
    this.nickname,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(
      id: json['id'] as String,
      landlordId: json['landlord_id'] as String,
      address: (json['address'] as String?) ?? '',
      unitNumber: (json['unit_number'] as String?) ?? '',
      nickname: json['nickname'] as String?,
    );
  }

  final String id;
  final String landlordId;
  final String address;
  final String unitNumber;
  final String? nickname;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'landlord_id': landlordId,
      'address': address,
      'unit_number': unitNumber,
      'nickname': nickname,
    };
  }
}
