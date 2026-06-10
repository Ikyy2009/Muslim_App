/// Model for a Surah (chapter) in the Quran
class Surah {
  final int nomor;
  final String nama;       // Arabic name
  final String namaLatin;  // Latin name
  final int jumlahAyat;
  final String tempatTurun; // Makkiyah / Madaniyah
  final String arti;        // Meaning
  final String deskripsi;   // Description (may contain HTML)
  final String audioFull;   // Full surah audio URL

  Surah({
    required this.nomor,
    required this.nama,
    required this.namaLatin,
    required this.jumlahAyat,
    required this.tempatTurun,
    required this.arti,
    required this.deskripsi,
    required this.audioFull,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    // Extract audio URL - equran.id v2 provides audioFull as a map or string
    String audio = '';
    if (json['audioFull'] != null) {
      if (json['audioFull'] is Map) {
        // Take the first available audio
        final audioMap = json['audioFull'] as Map<String, dynamic>;
        audio = audioMap.values.first?.toString() ?? '';
      } else if (json['audioFull'] is String) {
        audio = json['audioFull'];
      }
    }

    return Surah(
      nomor: json['nomor'] ?? 0,
      nama: json['nama'] ?? '',
      namaLatin: json['namaLatin'] ?? '',
      jumlahAyat: json['jumlahAyat'] ?? 0,
      tempatTurun: json['tempatTurun'] ?? '',
      arti: json['arti'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      audioFull: audio,
    );
  }
}

/// Model for an Ayah (verse) in a Surah
class Ayah {
  final int nomorAyat;
  final String teksArab;
  final String teksLatin;
  final String teksIndonesia;
  final String audio;

  Ayah({
    required this.nomorAyat,
    required this.teksArab,
    required this.teksLatin,
    required this.teksIndonesia,
    required this.audio,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    // Extract audio URL
    String audio = '';
    if (json['audio'] != null) {
      if (json['audio'] is Map) {
        final audioMap = json['audio'] as Map<String, dynamic>;
        audio = audioMap.values.first?.toString() ?? '';
      } else if (json['audio'] is String) {
        audio = json['audio'];
      }
    }

    return Ayah(
      nomorAyat: json['nomorAyat'] ?? 0,
      teksArab: json['teksArab'] ?? '',
      teksLatin: json['teksLatin'] ?? '',
      teksIndonesia: json['teksIndonesia'] ?? '',
      audio: audio,
    );
  }
}

/// Model for a Doa (prayer/supplication)
class Doa {
  final int id;
  final String doa;     // Title/name of the doa
  final String ayat;    // Arabic text
  final String latin;   // Latin transliteration
  final String artinya; // Indonesian translation

  Doa({
    required this.id,
    required this.doa,
    required this.ayat,
    required this.latin,
    required this.artinya,
  });

  factory Doa.fromJson(Map<String, dynamic> json) {
    return Doa(
      id: json['id'] ?? 0,
      doa: json['doa'] ?? '',
      ayat: json['ayat'] ?? '',
      latin: json['latin'] ?? '',
      artinya: json['artinya'] ?? '',
    );
  }
}

/// Model for daily prayer schedule
class SholatSchedule {
  final String subuh;
  final String terbit;
  final String dhuha;
  final String dzuhur;
  final String ashar;
  final String maghrib;
  final String isya;
  final String date;
  final String tanggal;

  SholatSchedule({
    required this.subuh,
    required this.terbit,
    required this.dhuha,
    required this.dzuhur,
    required this.ashar,
    required this.maghrib,
    required this.isya,
    required this.date,
    required this.tanggal,
  });

  /// Parse from Aladhan API response timings object
  factory SholatSchedule.fromAladhan(Map<String, dynamic> timings, {String date = '', String tanggal = ''}) {
    // Aladhan returns times like "04:32 (WIB)" - we strip the timezone part
    String cleanTime(String? raw) {
      if (raw == null) return '--:--';
      return raw.split(' ').first;
    }

    return SholatSchedule(
      subuh: cleanTime(timings['Fajr']),
      terbit: cleanTime(timings['Sunrise']),
      dhuha: cleanTime(timings['Sunrise']),  // Approximate
      dzuhur: cleanTime(timings['Dhuhr']),
      ashar: cleanTime(timings['Asr']),
      maghrib: cleanTime(timings['Maghrib']),
      isya: cleanTime(timings['Isha']),
      date: date,
      tanggal: tanggal,
    );
  }
}
