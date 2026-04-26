class MeshStateModel {
  MeshStateModel({required this.devices, required this.idempotencyCacheSize});

  final List<MeshDeviceModel> devices;
  final int idempotencyCacheSize;

  factory MeshStateModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawDevices = json['devices'] as List<dynamic>? ?? [];
    return MeshStateModel(
      devices: rawDevices
          .whereType<Map<String, dynamic>>()
          .map(MeshDeviceModel.fromJson)
          .toList(),
      idempotencyCacheSize: json['idempotencyCacheSize'] as int? ?? 0,
    );
  }
}

class MeshDeviceModel {
  MeshDeviceModel({
    required this.deviceId,
    required this.hasInternet,
    required this.packetCount,
  });

  final String deviceId;
  final bool hasInternet;
  final int packetCount;

  factory MeshDeviceModel.fromJson(Map<String, dynamic> json) {
    return MeshDeviceModel(
      deviceId: json['deviceId'] as String? ?? '',
      hasInternet: json['hasInternet'] as bool? ?? false,
      packetCount: json['packetCount'] as int? ?? 0,
    );
  }
}

class DemoSendRequestModel {
  DemoSendRequestModel({
    required this.senderVpa,
    required this.receiverVpa,
    required this.amount,
    required this.pin,
    this.ttl = 5,
    this.startDevice = 'phone-alice',
  });

  final String senderVpa;
  final String receiverVpa;
  final double amount;
  final String pin;
  final int ttl;
  final String startDevice;

  Map<String, dynamic> toJson() => {
        'senderVpa': senderVpa,
        'receiverVpa': receiverVpa,
        'amount': amount,
        'pin': pin,
        'ttl': ttl,
        'startDevice': startDevice,
      };
}
