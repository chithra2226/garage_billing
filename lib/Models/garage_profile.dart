class GarageProfile {
  final String ownerName;
  final String garageName;
  final String phone;
  final String altPhone;
  final String email;
  final String address;
  final String welcomeQuote;
  final String logoPath;

  GarageProfile({
    required this.ownerName,
    required this.garageName,
    required this.phone,
    required this.altPhone,
    required this.email,
    required this.address,
    required this.welcomeQuote,
    required this.logoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      "ownerName": ownerName,
      "garageName": garageName,
      "phone": phone,
      "altPhone": altPhone,
      "email": email,
      "address": address,
      "welcomeQuote": welcomeQuote,
      "logoPath": logoPath,
    };
  }

  factory GarageProfile.fromMap(Map<String, dynamic> map) {
    return GarageProfile(
      ownerName: map["ownerName"] ?? "",
      garageName: map["garageName"] ?? "",
      phone: map["phone"] ?? "",
      altPhone: map["altPhone"] ?? "",
      email: map["email"] ?? "",
      address: map["address"] ?? "",
      welcomeQuote: map["welcomeQuote"] ?? "",
      logoPath: map["logoPath"] ?? "",
    );
  }
}