class FarmasiQueueItem {
  const FarmasiQueueItem({
    required this.kode,
    required this.nomor,
    required this.nama,
    required this.statusOrder,
  });

  final String kode;
  final String nomor;
  final String nama;
  final int statusOrder;

  factory FarmasiQueueItem.fromJson(Map<String, dynamic> json) {
    return FarmasiQueueItem(
      kode: json['kode']?.toString() ?? '',
      nomor: json['nomor']?.toString() ?? '-',
      nama: json['nama']?.toString() ?? '-',
      statusOrder: _toInt(json['status_order']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class FarmasiQueuePayload {
  const FarmasiQueuePayload({
    required this.nomorNonRacikan,
    required this.namaNonRacikan,
    required this.nomorRacikan,
    required this.namaRacikan,
    required this.kodePanggil,
    required this.nomorPanggil,
    required this.statusPanggil,
    required this.daftarNonRacikan,
    required this.daftarRacikan,
    required this.totalAntrian,
  });

  final String nomorNonRacikan;
  final String namaNonRacikan;
  final String nomorRacikan;
  final String namaRacikan;
  final String kodePanggil;
  final String nomorPanggil;
  final int statusPanggil;
  final List<FarmasiQueueItem> daftarNonRacikan;
  final List<FarmasiQueueItem> daftarRacikan;
  final int totalAntrian;

  factory FarmasiQueuePayload.empty() {
    return const FarmasiQueuePayload(
      nomorNonRacikan: '-',
      namaNonRacikan: '-',
      nomorRacikan: '-',
      namaRacikan: '-',
      kodePanggil: '-',
      nomorPanggil: '-',
      statusPanggil: 0,
      daftarNonRacikan: [],
      daftarRacikan: [],
      totalAntrian: 0,
    );
  }

  factory FarmasiQueuePayload.fromJson(Map<String, dynamic> json) {
    final nonRacikanRaw = json['daftarnonracikan'];
    final racikanRaw = json['daftarracikan'];

    return FarmasiQueuePayload(
      nomorNonRacikan: json['nomornonracikan']?.toString() ?? '-',
      namaNonRacikan: json['namanonracikan']?.toString() ?? '-',
      nomorRacikan: json['nomorracikan']?.toString() ?? '-',
      namaRacikan: json['namaracikan']?.toString() ?? '-',
      kodePanggil: json['kodepanggil']?.toString() ?? '-',
      nomorPanggil: json['nomorpanggil']?.toString() ?? '-',
      statusPanggil: _toInt(json['statuspanggil']),
      daftarNonRacikan: nonRacikanRaw is List
          ? nonRacikanRaw
              .whereType<Map<String, dynamic>>()
              .map(FarmasiQueueItem.fromJson)
              .toList()
          : const [],
      daftarRacikan: racikanRaw is List
          ? racikanRaw
              .whereType<Map<String, dynamic>>()
              .map(FarmasiQueueItem.fromJson)
              .toList()
          : const [],
      totalAntrian: _toInt(json['totalantrian']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
