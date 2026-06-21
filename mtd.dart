import 'dart:io';

// ============================================================
// 1. ENUMERATION Mengunci Pilihan Hari Agar Aman dari Typo
// ============================================================
enum Hari { senin, selasa, rabu, kamis, jumat, sabtu, minggu }

// Ekstensi untuk mempermudah konversi teks Input String menjadi Enum Hari
extension HariExtension on Hari {
  String get nama => name[0].toUpperCase() + name.substring(1);
}

// Helper untuk mengubah String input user menjadi objek Enum Hari
Hari? parseHari(String input) {
  switch (input.trim().toLowerCase()) {
    case 'senin':
      return Hari.senin;
    case 'selasa':
      return Hari.selasa;
    case 'rabu':
      return Hari.rabu;
    case 'kamis':
      return Hari.kamis;
    case 'jumat':
      return Hari.jumat;
    case 'sabtu':
      return Hari.sabtu;
    case 'minggu':
      return Hari.minggu;
    default:
      return null;
  }
}

// 2. CLASS kendaraanDesa untuk spesifikasi kendaraan yang digunakan di desa

class KendaraanDesa {
  String namaMobil;
  String platNomor;

  KendaraanDesa(this.namaMobil, this.platNomor);
}

// Class Ke-2: MobilMTD (Turunan dari KendaraanDesa)
// class MobilMTD extends KendaraanDesa {
//   MobilMTD(String nama, String plat) : super(nama, plat);
// }

// 3. CLASS KE-3: JadwalMTD

class JadwalMTD {
  String pemesan;
  Hari hari;
  int jamMulai;
  int jamSelesai;
  bool isEmergency;
  JadwalMTD? next;

  JadwalMTD({
    required this.pemesan,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    this.isEmergency = false,
    this.next,
  });
}

// 4. CLASS KE-4: SistemMTD

class SistemMTD {
  JadwalMTD? _head;
  final KendaraanDesa mobilAktif;
  JadwalMTD? _headriwayat;

  SistemMTD(this.mobilAktif);

  JadwalMTD? get head => _head;

  void tambahJadwal(JadwalMTD baru) {
    if (baru.jamMulai >= baru.jamSelesai ||
        baru.jamMulai < 0 ||
        baru.jamSelesai > 24) {
      print(" Jam tidak valid. Pastikan 0 ≤ jamMulai < jamSelesai ≤ 24.");
      return;
    }

    if (baru.isEmergency) {
      _handleDarurat(baru);
      return;
    }

    if (isBentrok(baru.jamMulai, baru.jamSelesai, baru.hari)) {
      print(
        "❌ Gagal: Slot ${baru.hari.nama} jam ${baru.jamMulai}:00–${baru.jamSelesai}:00 sudah dipesan.",
      );
      return;
    }

    _insertSorted(baru);
    print(
      "✅ [Reguler] Jadwal ${baru.pemesan} (${baru.hari.nama} ${baru.jamMulai}:00–${baru.jamSelesai}:00) berhasil ditambahkan.",
    );
  }

  // Encapsulation: Private Method untuk menyusun list secara terurut
  void _insertSorted(JadwalMTD baru) {
    bool harusDiDepan(JadwalMTD a, JadwalMTD b) {
      if (a.hari.index != b.hari.index) return a.hari.index < b.hari.index;
      return a.jamMulai < b.jamMulai;
    }

    if (_head == null || harusDiDepan(baru, _head!)) {
      baru.next = _head;
      _head = baru;
      return;
    }

    JadwalMTD current = _head!;
    while (current.next != null && harusDiDepan(current.next!, baru)) {
      current = current.next!;
    }
    baru.next = current.next;
    current.next = baru;
  }

  bool isBentrok(int mulai, int selesai, Hari hari) {
    JadwalMTD? current = _head;
    while (current != null) {
      if (current.hari == hari &&
          mulai < current.jamSelesai &&
          selesai > current.jamMulai) {
        return true;
      }
      current = current.next;
    }
    return false;
  }

  void _handleDarurat(JadwalMTD darurat) {
    // Helper: cek apakah sebuah node bentrok dengan jadwal darurat ini
    bool bentrokDenganDarurat(JadwalMTD node) {
      return node.hari == darurat.hari &&
          darurat.jamMulai < node.jamSelesai &&
          darurat.jamSelesai > node.jamMulai;
    }

    // Cek apakah HEAD yang sekarang adalah SESAMA DARURAT yang bentrok
    if (_head != null && bentrokDenganDarurat(_head!) && _head!.isEmergency) {
      print(
        "\n Konflik Berat: Jadwal darurat atas nama '${_head!.pemesan}' sudah ada di slot waktu tersebut!",
      );
      print(
        "Gagal otomatisasi. Mohon koordinasikan antar-sopir secara manual.",
      );
      return; // Langsung batalkan pendaftaran darurat baru
    }

    // Langkah 1: Hapus node di posisi HEAD jika bentrok dan berstatus REGULER
    while (_head != null &&
        bentrokDenganDarurat(_head!) &&
        !_head!.isEmergency) {
      print(
        "   🗑️  Jadwal reguler '${_head!.pemesan}' (${_head!.hari.nama} ${_head!.jamMulai}:00–${_head!.jamSelesai}:00) dihapus.",
      );
      _head = _head!.next;
    }

    // Langkah 2: Hapus node di tengah/akhir yang bentrok
    JadwalMTD? current = _head;
    while (current?.next != null) {
      if (bentrokDenganDarurat(current!.next!) && !current.next!.isEmergency) {
        print(
          "   🗑️  Jadwal reguler '${current.next!.pemesan}' (${current.next!.hari.nama} ${current.next!.jamMulai}:00–${current.next!.jamSelesai}:00) dihapus.",
        );
        current.next = current.next!.next;
      } else {
        // Cek sesama darurat di posisi tengah/akhir ===
        // if (bentrokDenganDarurat(current.next!) && current.next!.isEmergency)
        print(
          "\n❌ Konflik Berat: Jadwal darurat atas nama '${current.next!.pemesan}' sudah ada di slot waktu tersebut!",
        );
        print(
          "🚨 Gagal otomatisasi. Mohon koordinasikan antar-sopir secara manual.",
        );
        return; // Batalkan penambahan
      }
      current = current.next;
    }

    // Langkah 3: Sisipkan jadwal darurat baru ke posisi yang benar
    _insertSorted(darurat);
    print(
      "✅ [DARURAT] Jadwal ${darurat.pemesan} (${darurat.hari.nama} ${darurat.jamMulai}:00–${darurat.jamSelesai}:00) berhasil ditambahkan.",
    );
  }

  void selesaikanAntrian() {
    if (_head == null) {
      print("📭 Antrian kosong. Tidak ada jadwal yang perlu diselesaikan.");
      return;
    }
    JadwalMTD selesai = _head!;
    print(
      "Tugas '${selesai.pemesan}' (${selesai.hari.nama} ${selesai.jamMulai}:00–${selesai.jamSelesai}:00) selesai dan dihapus dari antrian.",
    );
    _head = _head!.next;
    selesai.next = null;
    if (_headriwayat == null) {
      _headriwayat = selesai;
    } else {
      selesai.next = _headriwayat;
      _headriwayat = selesai;
    }
  }

  void tampilkanRiwayat() {
    print("RIWAYAT / ARSIP TUGAS SELESAI");

    JadwalMTD? current = _headriwayat;
    if (current == null) {
      print("  (Belum ada riwayat tugas selesai)");
    }

    int urutan = 1;
    while (current != null) {
      String tipe = current.isEmergency ? "[DARURAT] 🚨" : "[Reguler]  ";
      print(
        "  $urutan. $tipe ${current.hari.nama.padRight(6)} ${current.jamMulai.toString().padLeft(2, '0')}:00–${current.jamSelesai.toString().padLeft(2, '0')}:00 | ${current.pemesan} (SELESAI)",
      );
      current = current.next; // Traversing di list riwayat
      urutan++;
    }
    print("══════════════════════════════════════════════════\n");
  }

  void tampilkanJadwal() {
    print("DAFTAR ANTRIAN MOBIL TANGGAP DARURAT");
    print(
      " Kendaraan Siaga: ${mobilAktif.namaMobil} [${mobilAktif.platNomor}]",
    );
    print(" --------------------------------------------------");

    JadwalMTD? current = _head;
    if (current == null) {
      print("  (Jadwal kosong)");
    }

    int urutan = 1;
    while (current != null) {
      String tipe = current.isEmergency ? "[DARURAT] 🚨" : "[Reguler]  ";
      print(
        "  $urutan. $tipe ${current.hari.nama.padRight(6)} ${current.jamMulai.toString().padLeft(2, '0')}:00–${current.jamSelesai.toString().padLeft(2, '0')}:00 | ${current.pemesan}",
      );
      current = current.next;
      urutan++;
    }
  }
}

void main() {
  var mobilSiaga = KendaraanDesa("Hiace", "P 9035 VNG");
  var sistem = SistemMTD(mobilSiaga);
  String? pilihan;

  print(" SIMULASI SISTEM MTD ");
  print("Sistem diinisialisasi untuk desa anda .");

  do {
    print("1. Tampilkan seluruh jadwal");
    print("2. Tambahkan jadwal reguler");
    print("3. Tambahkan jadwal darurat");
    print("4. Selesaikan tugas ");
    print("5. Tampilkan riwayat tugas selesai");
    print("6. Keluar");
    stdout.write("Silahkan pilih menu (1-6): ");
    pilihan = stdin.readLineSync();

    switch (pilihan) {
      case "1":
        sistem.tampilkanJadwal();
        break;
      case "2":
        stdout.write("Nama pemesan: ");
        String? nama = stdin.readLineSync();
        stdout.write("Hari (Senin-Minggu): ");
        String? hariInput = stdin.readLineSync();
        Hari? hariEnum = hariInput != null ? parseHari(hariInput) : null;

        stdout.write("Jam mulai (0-23): ");
        int? jamMulai = int.tryParse(stdin.readLineSync() ?? "");
        stdout.write("Jam selesai (0-24): ");
        int? jamSelesai = int.tryParse(stdin.readLineSync() ?? "");

        if (nama != null &&
            nama.isNotEmpty &&
            hariEnum != null &&
            jamMulai != null &&
            jamSelesai != null) {
          sistem.tambahJadwal(
            JadwalMTD(
              pemesan: nama,
              hari: hariEnum,
              jamMulai: jamMulai,
              jamSelesai: jamSelesai,
            ),
          );
        } else {
          print(
            "❌ Input tidak valid. Pastikan hari benar (Senin-Minggu) dan angka jam sesuai.",
          );
        }
        break;
      case "3":
        stdout.write("Nama pemesan darurat: ");
        String? namaDarurat = stdin.readLineSync();
        stdout.write("Hari (Senin-Minggu): ");
        String? hariInputDarurat = stdin.readLineSync();
        Hari? hariEnumDarurat = hariInputDarurat != null
            ? parseHari(hariInputDarurat)
            : null;

        stdout.write("Jam mulai (0-23): ");
        int? jamMulaiDarurat = int.tryParse(stdin.readLineSync() ?? "");
        stdout.write("Jam selesai (0-24): ");
        int? jamSelesaiDarurat = int.tryParse(stdin.readLineSync() ?? "");

        if (namaDarurat != null &&
            namaDarurat.isNotEmpty &&
            hariEnumDarurat != null &&
            jamMulaiDarurat != null &&
            jamSelesaiDarurat != null) {
          sistem.tambahJadwal(
            JadwalMTD(
              pemesan: namaDarurat,
              hari: hariEnumDarurat,
              jamMulai: jamMulaiDarurat,
              jamSelesai: jamSelesaiDarurat,
              isEmergency: true,
            ),
          );
        } else {
          print(
            "❌ Input tidak valid. Pastikan hari benar dan angka jam sesuai.",
          );
        }
        break;
      case "4":
        sistem.selesaikanAntrian();
        break;
      case "5":
        sistem.tampilkanRiwayat();
      case "6":
        print("Keluar dari program.");
        break;

      default:
        print("Pilihan tidak valid. Silakan pilih antara 1-6.");
    }
    print("");
  } while (pilihan != "6");
}
