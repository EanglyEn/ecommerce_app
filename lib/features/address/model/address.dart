class Address {
  final String id;
  final String label;
  final String fullAddress;
  final bool isDefault;

  const Address({
    required this.id,
    required this.label,
    required this.fullAddress,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'fullAddress': fullAddress,
        'isDefault': isDefault,
      };

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id'] as String,
        label: json['label'] as String,
        fullAddress: json['fullAddress'] as String,
        isDefault: json['isDefault'] as bool,
      );
}
