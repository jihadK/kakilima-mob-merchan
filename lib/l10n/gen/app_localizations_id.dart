// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'KAKI LIMA Pedagang';

  @override
  String get splashBadge => 'Pedagang';

  @override
  String get loginBrandSub => 'Pedagang';

  @override
  String get loginTitle => 'Masuk untuk mulai jualan';

  @override
  String get loginLead =>
      'Ketik nomor HP Anda. Kami kirim kode lewat WhatsApp.';

  @override
  String get navHome => 'Beranda';

  @override
  String get navCatalog => 'Dagangan';

  @override
  String get navNotifications => 'Notifikasi';

  @override
  String get navAccount => 'Akun';

  @override
  String get offlineChanges =>
      'Tidak ada internet. Perubahan dikirim saat sinyal kembali.';

  @override
  String get offlineDraft => 'Tidak ada internet. Isian disimpan di HP.';

  @override
  String get offlineLocation =>
      'Tidak ada internet. Lokasi terakhir dikirim saat sinyal kembali.';

  @override
  String get loadFailed => 'Belum bisa dimuat';

  @override
  String get loadFailedBody => 'Periksa sinyal, lalu coba lagi.';

  @override
  String get saved => 'Tersimpan';

  @override
  String get edit => 'Ubah';

  @override
  String get add => 'Tambah';

  @override
  String get other => 'Lainnya';

  @override
  String get use => 'Pakai';

  @override
  String get later => 'Nanti saja';

  @override
  String get continueLabel => 'Lanjut';

  @override
  String get understood => 'Mengerti';

  @override
  String get optional => '(boleh dikosongkan)';

  @override
  String greetMorning(String name) {
    return 'Selamat pagi, $name';
  }

  @override
  String greetNoon(String name) {
    return 'Selamat siang, $name';
  }

  @override
  String greetAfternoon(String name) {
    return 'Selamat sore, $name';
  }

  @override
  String greetEvening(String name) {
    return 'Selamat malam, $name';
  }

  @override
  String get statusOffline => 'Tidak Berjualan';

  @override
  String get statusSelling => 'Sedang Berjualan';

  @override
  String get statusResting => 'Istirahat';

  @override
  String get sessionOfflineTitle => 'Belum berjualan';

  @override
  String get sessionOfflineBody => 'Pembeli belum bisa melihat lapak Anda.';

  @override
  String get startSelling => 'Mulai Jualan';

  @override
  String get searchingLocation => 'Mencari lokasi Anda…';

  @override
  String get startNeedsInternet => 'Butuh internet untuk mulai jualan.';

  @override
  String get sessionKeliling => 'Sedang keliling';

  @override
  String sessionMangkal(String spot) {
    return 'Sedang mangkal di $spot';
  }

  @override
  String get locationSentJustNow => 'Lokasi terkirim baru saja';

  @override
  String locationSentAt(String time) {
    return 'Lokasi terakhir terkirim $time';
  }

  @override
  String sinceTime(String time) {
    return 'sejak $time';
  }

  @override
  String get mangkalMeta => 'Lokasi tetap · hemat baterai';

  @override
  String scheduleUntil(String time) {
    return 'jadwal di sini sampai $time';
  }

  @override
  String get hereNow => 'Saya di sini sekarang';

  @override
  String get modeKeliling => 'Keliling';

  @override
  String get modeMangkal => 'Mangkal';

  @override
  String get modeGroup => 'Cara jualan sekarang';

  @override
  String get deliveryNowTitle => 'Bisa antar sekarang';

  @override
  String deliveryNowSub(String fee, String km) {
    return 'Ongkir $fee · sampai $km km';
  }

  @override
  String get pause => 'Istirahat';

  @override
  String get stop => 'Berhenti';

  @override
  String get stopSemantic => 'Berhenti jualan';

  @override
  String get resume => 'Lanjut';

  @override
  String get resumeSemantic => 'Lanjut jualan';

  @override
  String get restTitle => 'Sedang istirahat';

  @override
  String get restBody =>
      'Lapak tetap terlihat di peta, tapi pembeli belum bisa pesan.';

  @override
  String get answer => 'Jawab';

  @override
  String get otherDevice => 'Lapak ini juga sedang dibuka di HP lain.';

  @override
  String get unseenStale =>
      'Pembeli belum bisa melihat Anda — lokasi belum terkirim.';

  @override
  String get unseenMove =>
      'Pembeli belum bisa melihat Anda — jawab dulu: Anda pindah tempat?';

  @override
  String get compactKeliling => 'Keliling';

  @override
  String compactMangkal(String spot) {
    return 'Mangkal · $spot';
  }

  @override
  String toastMangkalAt(String spot) {
    return 'Mangkal di $spot';
  }

  @override
  String get toastKeliling => 'Keliling · lokasi dikirim otomatis';

  @override
  String get toastLocationSent => 'Lokasi terkirim';

  @override
  String get toastDeliveryOn => 'Bisa antar: nyala';

  @override
  String get toastDeliveryOff => 'Bisa antar: mati';

  @override
  String get toastStopped => 'Jualan selesai. Sampai besok!';

  @override
  String get toastStoppedShort => 'Jualan selesai';

  @override
  String toastSpotRemoved(String spot) {
    return 'Tempat lama $spot dihapus';
  }

  @override
  String get toastResting => 'Istirahat dulu. Lapak tetap terlihat.';

  @override
  String get toastResumed => 'Lanjut jualan';

  @override
  String get toastQueued => 'Menunggu sinyal. Dikirim otomatis.';

  @override
  String get stopConfirmTitle => 'Berhenti jualan?';

  @override
  String get stopConfirmBody =>
      'Anda menekan Berhenti dari notifikasi. Pembeli tidak melihat Anda lagi di peta.';

  @override
  String get stopConfirmNo => 'Belum';

  @override
  String get catalogTitle => 'Dagangan';

  @override
  String catalogSummary(int available, int unavailable) {
    return '$available tersedia · $unavailable habis';
  }

  @override
  String catalogAvailable(int n) {
    return '$n tersedia';
  }

  @override
  String catalogUnavailablePart(int n) {
    return ' · $n habis';
  }

  @override
  String catalogNoPhoto(int n) {
    return '$n belum ada foto';
  }

  @override
  String catalogHidden(int n) {
    return '$n disembunyikan Admin';
  }

  @override
  String get catalogEmptyTitle => 'Belum ada dagangan';

  @override
  String get catalogEmptyHome => 'Tambahkan agar pembeli tahu jualan Anda';

  @override
  String get endedAutoTitle => 'Jualan diakhiri otomatis';

  @override
  String endedNoLocation(String time) {
    return 'Sudah lama lokasi tidak terkirim (terakhir $time). Tekan Mulai Jualan bila masih berjualan.';
  }

  @override
  String get endedNoLocationPlain =>
      'Sudah lama lokasi tidak terkirim. Tekan Mulai Jualan bila masih berjualan.';

  @override
  String endedSchedule(String spot, String time) {
    return 'Jadwal di $spot sudah lewat ($time).';
  }

  @override
  String get endedMangkalMax => 'Sudah 12 jam mangkal tanpa jadwal.';

  @override
  String get endedAdminTitle => 'Jualan dihentikan Admin';

  @override
  String get endedAdminBody => 'Hubungi Admin bila ada pertanyaan.';

  @override
  String get chatAdmin => 'Chat Admin';

  @override
  String get locGpsOff =>
      'GPS HP mati. Pembeli tidak bisa melihat posisi Anda.';

  @override
  String get locGpsOn => 'Nyalakan GPS';

  @override
  String get locDenied => 'Izin lokasi dicabut. Lokasi tidak terkirim.';

  @override
  String get locAllowAgain => 'Izinkan lagi';

  @override
  String get locNoInternet =>
      'Tidak ada internet. Lokasi terakhir dikirim saat sinyal kembali.';

  @override
  String get locBattery => 'HP membatasi aplikasi. Lokasi bisa terlambat.';

  @override
  String get locBatteryFix => 'Atur';

  @override
  String get jualanAlready => 'Anda sudah tampil sebagai Keliling';

  @override
  String get jualanTitle => 'Jualan di sini?';

  @override
  String get placeNameLabel => 'Nama tempat';

  @override
  String get yesMangkalHere => 'Ya, mangkal di sini';

  @override
  String get iKeliling => 'Saya keliling';

  @override
  String get mangkalTitle => 'Mangkal di sini?';

  @override
  String get mangkalLead => 'Tempat ini belum tersimpan.';

  @override
  String get landmarkLabel => 'Patokan';

  @override
  String get landmarkHint => 'Contoh: sebelah warung Bu Ani';

  @override
  String get spotPhotoLabel => 'Foto tempat';

  @override
  String get mangkalMoreSummary => 'Patokan, foto tempat';

  @override
  String get cancelKeepKeliling => 'Batal (tetap Keliling)';

  @override
  String get addressUnknown =>
      'Alamat belum terbaca. Titik lokasi Anda tetap dipakai.';

  @override
  String get moveTitle => 'Anda pindah tempat?';

  @override
  String moveBodyDistance(int meters, String spot) {
    return 'Lokasi Anda sekarang sekitar $meters m dari $spot.';
  }

  @override
  String moveBody(String spot) {
    return 'Anda keluar dari $spot.';
  }

  @override
  String get moveMangkalHere => 'Mangkal di Sini';

  @override
  String get moveKeliling => 'Keliling';

  @override
  String get moveStop => 'Berhenti Jualan';

  @override
  String get permTitle => 'Izinkan lokasi';

  @override
  String get permLeadBold => 'Agar pembeli bisa menemukan gerobak Anda.';

  @override
  String get permLeadRest => 'Lokasi hanya dipakai saat Anda berjualan.';

  @override
  String get permAllow => 'Izinkan Lokasi';

  @override
  String get permDeniedTitle => 'Lokasi belum diizinkan';

  @override
  String get permDeniedBody => 'Tanpa lokasi, Anda belum bisa mulai jualan.';

  @override
  String get openSettings => 'Buka Pengaturan HP';

  @override
  String get bgTitle => 'Lokasi saat aplikasi ditutup';

  @override
  String get bgLead1 => 'Saat mangkal, KAKI LIMA memakai lokasi ';

  @override
  String get bgLeadBold => 'walau aplikasi ditutup';

  @override
  String get bgLead2 =>
      ' hanya untuk tahu bila Anda pindah tempat. Lokasi tidak dipakai saat Anda tidak berjualan.';

  @override
  String get bgB1Title => 'Tahu bila Anda pindah';

  @override
  String get bgB1Body => 'HP bertanya \"Anda pindah tempat?\"';

  @override
  String get bgB2Title => 'Hemat baterai';

  @override
  String get bgB2Body => 'Lokasi hanya dicek saat keluar tempat';

  @override
  String get bgB3Title => 'Mati saat tidak jualan';

  @override
  String get bgB3Body => 'Berhenti Jualan = lokasi berhenti';

  @override
  String get bgGuide =>
      'Di layar berikutnya pilih \"Izinkan sepanjang waktu\".';

  @override
  String get notifKelilingTitle => 'Sedang keliling';

  @override
  String get notifKelilingBody => 'Lokasi terkirim ke pembeli.';

  @override
  String get notifStillTitle => 'Masih berjualan?';

  @override
  String notifStillKeliling(String time) {
    return 'Lokasi Anda belum terkirim. Sesi berakhir pukul $time.';
  }

  @override
  String notifStillMangkal(String spot, String time) {
    return 'Sesi di $spot berakhir pukul $time.';
  }

  @override
  String get notifStillYes => 'Masih jualan';

  @override
  String get channelSession => 'Sesi jualan';

  @override
  String get channelSessionDesc => 'Tanda sedang keliling (lokasi dikirim).';

  @override
  String get channelLocation => 'Lokasi & pindah tempat';

  @override
  String get channelLocationDesc =>
      'Pertanyaan \"Anda pindah tempat?\" dan \"Masih berjualan?\".';

  @override
  String get sortButton => 'Urutkan';

  @override
  String get sortTitle => 'Atur urutan';

  @override
  String get sortSub => 'Pembeli melihat urutan yang sama';

  @override
  String get sortHint => 'Tekan panah, atau tahan ⋮⋮ lalu geser.';

  @override
  String get moveUp => 'Naikkan';

  @override
  String get moveDown => 'Turunkan';

  @override
  String get dragHandle => 'Tahan lalu geser';

  @override
  String get sortSaved => 'Urutan disimpan';

  @override
  String get sortLeaveTitle => 'Simpan urutan?';

  @override
  String get sortLeaveBody => 'Urutan yang baru belum disimpan.';

  @override
  String get sortDiscard => 'Jangan simpan';

  @override
  String get photoReminderTitle => 'Tambah foto agar pembeli tertarik';

  @override
  String photoReminderBody(int n) {
    return '$n dagangan belum ada foto.';
  }

  @override
  String get noPhotoAdd => 'Belum ada foto · Tambah foto';

  @override
  String hiddenBox(String reason) {
    return 'Disembunyikan Admin: $reason';
  }

  @override
  String get askAdmin => 'Tanya Admin';

  @override
  String stockTag(int n) {
    return 'Stok $n';
  }

  @override
  String get addProduct => 'Tambah dagangan';

  @override
  String get catalogEmptyBody => 'Tambah satu, atau minta bantuan Admin.';

  @override
  String get askAdminHelp => 'Minta bantuan Admin';

  @override
  String get catalogLoadFailed => 'Dagangan belum bisa dimuat';

  @override
  String toastAvailability(String name, String label) {
    return '$name: $label';
  }

  @override
  String get stockSheetTitle => 'Isi jumlah stok dulu';

  @override
  String stockSheetBody(String name) {
    return 'Stok $name sedang 0. Berapa yang ada sekarang?';
  }

  @override
  String get saveAndAvailable => 'Simpan & Tersedia';

  @override
  String get productHiddenSemantic => 'disembunyikan Admin';

  @override
  String get waTitleAsk => 'Tanya Admin';

  @override
  String get waTitleChange => 'Minta ubah lewat Admin';

  @override
  String get waLeadChange =>
      'Nama usaha, jenis dagangan, dan cara jualan diperiksa Admin agar pembeli tetap percaya. Pesan ini akan terisi otomatis:';

  @override
  String get waTitleHelp => 'Minta bantuan Admin';

  @override
  String waProductHidden(
    String name,
    String business,
    String product,
    String reason,
  ) {
    return 'Halo Admin KAKI LIMA, saya $name (lapak $business). Dagangan \"$product\" disembunyikan: $reason. Mohon bantuannya.';
  }

  @override
  String waFillCatalog(String name, String business) {
    return 'Halo Admin KAKI LIMA, saya $name (lapak $business). Tolong isikan dagangan saya.';
  }

  @override
  String waChangeData(String name, String business) {
    return 'Halo Admin KAKI LIMA, saya $name (lapak $business). Saya ingin mengubah: ';
  }

  @override
  String waWrongPoint(String name, String business, String spot) {
    return 'Halo Admin KAKI LIMA, saya $name (lapak $business). Titik tempat \"$spot\" salah, mohon dibetulkan.';
  }

  @override
  String waHelp(String name, String business) {
    return 'Halo Admin KAKI LIMA, saya $name (lapak $business). Saya butuh bantuan.';
  }

  @override
  String get productAddTitle => 'Tambah dagangan';

  @override
  String get productEditTitle => 'Ubah dagangan';

  @override
  String get photoLabel => 'Foto';

  @override
  String get photoLater => '(boleh menyusul)';

  @override
  String get photoBoxHint => 'Foto membuat pembeli tertarik';

  @override
  String get photoChange => 'Ganti';

  @override
  String get photoRemove => 'Hapus foto';

  @override
  String get nameLabel => 'Nama dagangan';

  @override
  String get nameHint => 'Contoh: Bakso urat';

  @override
  String get nameDuplicate => 'Nama ini sudah ada. Tetap simpan boleh.';

  @override
  String get priceLabel => 'Harga';

  @override
  String get priceNote => 'Harga baru berlaku untuk pesanan berikutnya.';

  @override
  String get unitLabel => 'Satuan';

  @override
  String get unitOtherHint => 'Tulis satuan, mis. biji';

  @override
  String get descriptionLabel => 'Keterangan';

  @override
  String get descriptionHint => 'Contoh: Isi 5 butir, kuah sapi';

  @override
  String get morePhotosLabel => 'Foto tambahan';

  @override
  String photoCount(int n) {
    return '$n/5 foto';
  }

  @override
  String get addPhoto => 'Tambah foto';

  @override
  String get makeMain => 'Jadikan foto utama';

  @override
  String get mainPhoto => 'Foto utama';

  @override
  String get trackStock => 'Hitung stok';

  @override
  String get trackStockBody =>
      'Bila habis (0), otomatis ditandai Habis. Angka hanya terlihat Anda dan Admin.';

  @override
  String get stockLabel => 'Jumlah stok';

  @override
  String summaryUnit(String unit) {
    return 'Satuan: $unit';
  }

  @override
  String get summaryStock => 'Stok dihitung';

  @override
  String summaryStockN(int n) {
    return 'Stok dihitung ($n)';
  }

  @override
  String summaryPhotos(int n) {
    return '$n foto tambahan';
  }

  @override
  String get summaryDescription => 'Ada keterangan';

  @override
  String get moreSummaryEmpty =>
      'Satuan, keterangan, foto tambahan, hitung stok';

  @override
  String get deleteProductLink => 'Hapus dagangan ini';

  @override
  String deleteTitle(String name) {
    return 'Hapus $name?';
  }

  @override
  String get deleteProductBody =>
      'Dagangan ini tidak tampil lagi ke pembeli. Pesanan lama tidak berubah.';

  @override
  String toastDeleted(String name) {
    return '$name dihapus';
  }

  @override
  String toastSavedItem(String name) {
    return 'Tersimpan · $name';
  }

  @override
  String get toastSavedNoPhoto => 'Tersimpan. Jangan lupa tambah foto ya.';

  @override
  String get discardTitle => 'Buang perubahan?';

  @override
  String get discardBody => 'Isian yang belum disimpan akan hilang.';

  @override
  String get keepEditing => 'Lanjut isi';

  @override
  String get discard => 'Buang';

  @override
  String get saveFailed => 'Belum tersimpan. Isian Anda tidak hilang.';

  @override
  String get saveNeedsInternet => 'Butuh internet untuk menyimpan';

  @override
  String get hiddenBannerTitle => 'Disembunyikan Admin';

  @override
  String adminNote(String note) {
    return 'Catatan Admin: \"$note\"';
  }

  @override
  String get nameRequired => 'Nama dagangan 2–60 huruf.';

  @override
  String get priceRequired => 'Harga Rp100 sampai Rp10.000.000.';

  @override
  String get settingsTitle => 'Pengaturan Lapak';

  @override
  String get stallPhotoTitle => 'Foto lapak';

  @override
  String get stallPhotoHelp =>
      'Foto ini tampil di halaman lapak untuk pembeli.';

  @override
  String stallPhotoSemantic(String name) {
    return 'Foto lapak $name';
  }

  @override
  String get changePhoto => 'Ganti Foto';

  @override
  String get addStallPhoto => 'Tambah Foto';

  @override
  String get noStallPhoto => 'Belum ada foto lapak';

  @override
  String get stallPhotoSheetTitle => 'Ganti foto lapak';

  @override
  String get stallPhotoSheetLead =>
      'Foto gerobak atau lapak Anda dari depan, terang, tidak buram.';

  @override
  String get usePhoto => 'Pakai Foto Ini';

  @override
  String get pickAnother => 'Pilih foto lain';

  @override
  String get photoUploadFailed => 'Foto belum terkirim.';

  @override
  String get stallDataTitle => 'Data lapak';

  @override
  String get businessNameLabel => 'Nama usaha';

  @override
  String get categoryLabel => 'Jenis dagangan';

  @override
  String get sellerTypeLabel => 'Cara jualan';

  @override
  String get lockedSemantic => 'hanya bisa diubah Admin';

  @override
  String get requestChange => 'Minta ubah lewat Admin';

  @override
  String get deliveryTitle => 'Saya bisa mengantar';

  @override
  String get deliveryBody =>
      'Pembeli bisa memilih diantar saat Anda sedang jualan.';

  @override
  String get feeTitle => 'Ongkir';

  @override
  String get feeFree => 'Gratis';

  @override
  String get feeHelp => 'Satu tarif untuk setiap pesanan.';

  @override
  String get radiusTitle => 'Jarak antar';

  @override
  String get radiusDefault => 'bawaan';

  @override
  String radiusChip(String km) {
    return '$km km';
  }

  @override
  String get radiusHelp => 'Dihitung dari posisi Anda saat ada pesanan.';

  @override
  String get contactTitle =>
      'Tampilkan tombol telepon & WhatsApp di halaman lapak';

  @override
  String get contactBody =>
      'Pembeli yang sudah masuk bisa menelepon / WA Anda dari halaman lapak. Nomor Anda tidak ditampilkan.';

  @override
  String get spotsRowTitle => 'Tempat mangkal saya';

  @override
  String spotsRowSub(int n, String primary) {
    return '$n tempat · $primary (utama)';
  }

  @override
  String spotsRowCount(int n) {
    return '$n tempat';
  }

  @override
  String get bgRowTitle => 'Pemberitahuan pindah tempat';

  @override
  String get bgOn => 'Nyala';

  @override
  String get bgOff => 'Mati — hanya dicek saat aplikasi dibuka';

  @override
  String get turnOn => 'Nyalakan';

  @override
  String get toastDeliveryOffSelling =>
      'Tersimpan. Bisa antar sekarang ikut mati.';

  @override
  String get spotsTitle => 'Tempat mangkal saya';

  @override
  String spotsCount(int n, int max) {
    return '$n dari $max tempat';
  }

  @override
  String get spotsLead =>
      'Tempat tersimpan sendiri saat Anda mangkal. Pembeli melihat jadwalnya saat Anda belum jualan.';

  @override
  String spotLandmark(String landmark) {
    return 'Patokan: $landmark';
  }

  @override
  String get noSchedule => 'Belum ada jadwal';

  @override
  String get inUse => 'Sedang dipakai';

  @override
  String get primaryTag => 'Utama';

  @override
  String get willBeReplaced => 'akan diganti';

  @override
  String spotsFullReplace(int max, String name) {
    return 'Sudah $max tempat. Tempat baru akan menggantikan $name (paling lama tidak dipakai, tanpa jadwal).';
  }

  @override
  String spotsFullBlocked(int max) {
    return 'Sudah $max tempat, semuanya berjadwal. Hapus satu tempat untuk menambah.';
  }

  @override
  String get addFromHere => 'Tambah dari lokasi saya';

  @override
  String get addFromHereHelp => 'Berdiri di tempat mangkal, lalu tekan.';

  @override
  String get spotsEmptyTitle => 'Belum ada tempat mangkal';

  @override
  String get spotsEmptyBody =>
      'Tempat tersimpan sendiri saat Anda mangkal. Atau tambah sekarang dari lokasi Anda.';

  @override
  String get saveSpotTitle => 'Simpan tempat ini?';

  @override
  String get saveSpot => 'Simpan Tempat';

  @override
  String toastSpotSaved(String name) {
    return 'Tempat disimpan · $name';
  }

  @override
  String toastSpotReused(String name) {
    return 'Memakai tempat: $name';
  }

  @override
  String spotsLimitTitle(int max) {
    return 'Tempat sudah $max';
  }

  @override
  String get gpsOffTitle => 'Lokasi HP mati';

  @override
  String get gpsOffBody => 'Nyalakan lokasi agar tempat bisa disimpan.';

  @override
  String get positionUnavailable =>
      'Lokasi belum didapat. Coba di tempat terbuka.';

  @override
  String get spotEditTitle => 'Ubah tempat';

  @override
  String mapSemantic(String name) {
    return 'Peta titik tempat $name';
  }

  @override
  String get pointNote => 'Titik tidak bisa digeser di sini. Salah titik?';

  @override
  String get askAdminShort => 'Minta Admin';

  @override
  String get scheduleTitle => 'Kapan Anda biasanya di sini?';

  @override
  String get scheduleLead =>
      'Pembeli melihat jadwal ini saat Anda belum jualan. Kosongkan bila tidak tentu.';

  @override
  String get scheduleEmpty =>
      'Belum ada jadwal. Pembeli melihat \"Jadwal tidak tetap\".';

  @override
  String get addSchedule => 'Tambah jadwal';

  @override
  String get deleteSchedule => 'Hapus jadwal ini';

  @override
  String scheduleSummary(String days, String start, String end) {
    return '$days · $start–$end';
  }

  @override
  String get scheduleNoDays => 'Pilih hari';

  @override
  String timezoneNote(String tz) {
    return 'Jam $tz (waktu lapak)';
  }

  @override
  String get primaryToggle => 'Jadikan tempat utama';

  @override
  String get primaryBody => 'Dipilih lebih dulu bila dua tempat sama dekat.';

  @override
  String get isPrimary => 'Ini tempat utama Anda';

  @override
  String get deleteSpotLink => 'Hapus tempat ini';

  @override
  String get deleteSpotBody =>
      'Jadwalnya ikut terhapus. Pembeli tidak melihat tempat ini lagi.';

  @override
  String get spotInUseNoDelete =>
      'Tempat ini sedang Anda pakai. Ganti tempat dulu.';

  @override
  String get sameTimeError => 'Jam mulai dan selesai tidak boleh sama.';

  @override
  String get noDaysError => 'Pilih paling sedikit satu hari.';

  @override
  String overlapError(String day) {
    return 'Jam bertumpuk pada hari $day.';
  }

  @override
  String get toastSpotUpdated => 'Tempat disimpan';

  @override
  String endTimeSub(String days, String time) {
    return '$days, mulai $time';
  }

  @override
  String nightDetail(String day, String time) {
    return '($day $time)';
  }

  @override
  String get spotNameRequired => 'Nama tempat 2–60 huruf.';

  @override
  String spotPhotoSemantic(String name) {
    return 'Foto tempat $name';
  }

  @override
  String get accountTitle => 'Akun';

  @override
  String get stallSection => 'Lapak';

  @override
  String get settingsRowSub => 'Foto, antar, tombol telepon';

  @override
  String get otherSection => 'Lainnya';

  @override
  String get help => 'Bantuan';

  @override
  String get helpSub => 'Chat Admin di WhatsApp';

  @override
  String get logout => 'Keluar';

  @override
  String get logoutUnavailable => 'Keluar belum tersedia di versi uji ini.';

  @override
  String get demoBanner => 'Mode demo: data contoh, belum tersambung server.';

  @override
  String get devLogRow => 'Log purwarupa lokasi';

  @override
  String get devLogRowSub => 'Khusus uji di HP (dev)';

  @override
  String get notifTitle => 'Notifikasi';

  @override
  String get notifEmptyTitle => 'Belum ada notifikasi';

  @override
  String get notifEmptyBody =>
      'Kabar dari Admin dan sesi jualan muncul di sini.';

  @override
  String notifYesterday(String time) {
    return 'Kemarin $time';
  }

  @override
  String get areaCatalog => 'Dagangan';

  @override
  String get areaHome => 'Beranda';

  @override
  String get areaSpots => 'Tempat mangkal';

  @override
  String get areaSettings => 'Pengaturan Lapak';

  @override
  String get unreadSemantic => 'belum dibaca';

  @override
  String get protoTitle => 'Purwarupa lokasi';

  @override
  String get protoLead =>
      'Khusus uji di HP sungguhan. Tidak mengirim apa pun ke server; semua kejadian dicatat di HP ini.';

  @override
  String protoStatus(String keliling, String geofence) {
    return 'Layanan keliling: $keliling · Geofence: $geofence';
  }

  @override
  String get protoOn => 'nyala';

  @override
  String get protoOff => 'mati';

  @override
  String get protoTestMove => 'Uji \"Anda pindah tempat?\"';

  @override
  String get protoTestStill => 'Uji \"Masih berjualan?\"';

  @override
  String get protoClear => 'Hapus log';

  @override
  String get protoEmpty => 'Belum ada catatan.';
}
