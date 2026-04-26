class AccountModel {
  AccountModel({
    required this.vpa,
    required this.holderName,
    required this.balance,
  });

  final String vpa;
  final String holderName;
  final double balance;

  AccountModel copyWith({
    String? vpa,
    String? holderName,
    double? balance,
  }) {
    return AccountModel(
      vpa: vpa ?? this.vpa,
      holderName: holderName ?? this.holderName,
      balance: balance ?? this.balance,
    );
  }

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      vpa: json['vpa'] as String? ?? '',
      holderName: json['holderName'] as String? ?? '',
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
    );
  }
}
