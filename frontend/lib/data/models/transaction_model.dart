enum TransactionStatus { pending, settled, rejected }

class TransactionModel {
  TransactionModel({
    required this.id,
    required this.packetHash,
    required this.senderVpa,
    required this.receiverVpa,
    required this.amount,
    required this.signedAt,
    required this.settledAt,
    required this.status,
    required this.bridgeNodeId,
    required this.hopCount,
  });

  final String id;
  final String packetHash;
  final String senderVpa;
  final String receiverVpa;
  final double amount;
  final DateTime signedAt;
  final DateTime? settledAt;
  final TransactionStatus status;
  final String bridgeNodeId;
  final int hopCount;

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final String? settledAtRaw = json['settledAt'] as String?;
    final String? signedAtRaw = json['signedAt'] as String?;
    
    TransactionStatus status = TransactionStatus.pending;
    final statusStr = (json['status'] as String? ?? '').toUpperCase();
    if (statusStr == 'SETTLED') status = TransactionStatus.settled;
    if (statusStr == 'REJECTED') status = TransactionStatus.rejected;

    return TransactionModel(
      id: json['id']?.toString() ?? '',
      packetHash: json['packetHash'] as String? ?? '',
      senderVpa: json['senderVpa'] as String? ?? '',
      receiverVpa: json['receiverVpa'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      signedAt: signedAtRaw == null ? DateTime.now() : (DateTime.tryParse(signedAtRaw) ?? DateTime.now()),
      settledAt: settledAtRaw == null ? null : DateTime.tryParse(settledAtRaw),
      status: status,
      bridgeNodeId: json['bridgeNodeId'] as String? ?? '',
      hopCount: json['hopCount'] as int? ?? 0,
    );
  }
}
