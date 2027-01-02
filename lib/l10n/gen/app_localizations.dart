import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('id')];

  /// No description provided for @appName.
  ///
  /// In id, this message translates to:
  /// **'KAKI LIMA Pedagang'**
  String get appName;

  /// No description provided for @splashBadge.
  ///
  /// In id, this message translates to:
  /// **'Pedagang'**
  String get splashBadge;

  /// No description provided for @loginBrandSub.
  ///
  /// In id, this message translates to:
  /// **'Pedagang'**
  String get loginBrandSub;

  /// No description provided for @loginTitle.
  ///
  /// In id, this message translates to:
  /// **'Masuk untuk mulai jualan'**
  String get loginTitle;

  /// No description provided for @loginLead.
  ///
  /// In id, this message translates to:
  /// **'Ketik nomor HP Anda. Kami kirim kode lewat WhatsApp.'**
  String get loginLead;

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navHome;

  /// No description provided for @navCatalog.
  ///
  /// In id, this message translates to:
  /// **'Dagangan'**
  String get navCatalog;

  /// No description provided for @navNotifications.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get navNotifications;

  /// No description provided for @navAccount.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get navAccount;

  /// No description provided for @offlineChanges.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada internet. Perubahan dikirim saat sinyal kembali.'**
  String get offlineChanges;

  /// No description provided for @offlineDraft.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada internet. Isian disimpan di HP.'**
  String get offlineDraft;

  /// No description provided for @offlineLocation.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada internet. Lokasi terakhir dikirim saat sinyal kembali.'**
  String get offlineLocation;

  /// No description provided for @loadFailed.
  ///
  /// In id, this message translates to:
  /// **'Belum bisa dimuat'**
  String get loadFailed;

  /// No description provided for @loadFailedBody.
  ///
  /// In id, this message translates to:
  /// **'Periksa sinyal, lalu coba lagi.'**
  String get loadFailedBody;

  /// No description provided for @saved.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan'**
  String get saved;

  /// No description provided for @edit.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get add;

  /// No description provided for @other.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get other;

  /// No description provided for @use.
  ///
  /// In id, this message translates to:
  /// **'Pakai'**
  String get use;

  /// No description provided for @later.
  ///
  /// In id, this message translates to:
  /// **'Nanti saja'**
  String get later;

  /// No description provided for @continueLabel.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get continueLabel;

  /// No description provided for @understood.
  ///
  /// In id, this message translates to:
  /// **'Mengerti'**
  String get understood;

  /// No description provided for @optional.
  ///
  /// In id, this message translates to:
  /// **'(boleh dikosongkan)'**
  String get optional;

  /// No description provided for @greetMorning.
  ///
  /// In id, this message translates to:
  /// **'Selamat pagi, {name}'**
  String greetMorning(String name);

  /// No description provided for @greetNoon.
  ///
  /// In id, this message translates to:
  /// **'Selamat siang, {name}'**
  String greetNoon(String name);

  /// No description provided for @greetAfternoon.
  ///
  /// In id, this message translates to:
  /// **'Selamat sore, {name}'**
  String greetAfternoon(String name);

  /// No description provided for @greetEvening.
  ///
  /// In id, this message translates to:
  /// **'Selamat malam, {name}'**
  String greetEvening(String name);

  /// No description provided for @statusOffline.
  ///
  /// In id, this message translates to:
  /// **'Tidak Berjualan'**
  String get statusOffline;

  /// No description provided for @statusSelling.
  ///
  /// In id, this message translates to:
  /// **'Sedang Berjualan'**
  String get statusSelling;

  /// No description provided for @statusResting.
  ///
  /// In id, this message translates to:
  /// **'Istirahat'**
  String get statusResting;

  /// No description provided for @sessionOfflineTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum berjualan'**
  String get sessionOfflineTitle;

  /// No description provided for @sessionOfflineBody.
  ///
  /// In id, this message translates to:
  /// **'Pembeli belum bisa melihat lapak Anda.'**
  String get sessionOfflineBody;

  /// No description provided for @startSelling.
  ///
  /// In id, this message translates to:
  /// **'Mulai Jualan'**
  String get startSelling;

  /// No description provided for @searchingLocation.
  ///
  /// In id, this message translates to:
  /// **'Mencari lokasi Anda…'**
  String get searchingLocation;

  /// No description provided for @startNeedsInternet.
  ///
  /// In id, this message translates to:
  /// **'Butuh internet untuk mulai jualan.'**
  String get startNeedsInternet;

  /// No description provided for @sessionKeliling.
  ///
  /// In id, this message translates to:
  /// **'Sedang keliling'**
  String get sessionKeliling;

  /// No description provided for @sessionMangkal.
  ///
  /// In id, this message translates to:
  /// **'Sedang mangkal di {spot}'**
  String sessionMangkal(String spot);

  /// No description provided for @locationSentJustNow.
  ///
  /// In id, this message translates to:
  /// **'Lokasi terkirim baru saja'**
  String get locationSentJustNow;

  /// No description provided for @locationSentAt.
  ///
  /// In id, this message translates to:
  /// **'Lokasi terakhir terkirim {time}'**
  String locationSentAt(String time);

  /// No description provided for @sinceTime.
  ///
  /// In id, this message translates to:
  /// **'sejak {time}'**
  String sinceTime(String time);

  /// No description provided for @mangkalMeta.
  ///
  /// In id, this message translates to:
  /// **'Lokasi tetap · hemat baterai'**
  String get mangkalMeta;

  /// No description provided for @scheduleUntil.
  ///
  /// In id, this message translates to:
  /// **'jadwal di sini sampai {time}'**
  String scheduleUntil(String time);

  /// No description provided for @hereNow.
  ///
  /// In id, this message translates to:
  /// **'Saya di sini sekarang'**
  String get hereNow;

  /// No description provided for @modeKeliling.
  ///
  /// In id, this message translates to:
  /// **'Keliling'**
  String get modeKeliling;

  /// No description provided for @modeMangkal.
  ///
  /// In id, this message translates to:
  /// **'Mangkal'**
  String get modeMangkal;

  /// No description provided for @modeGroup.
  ///
  /// In id, this message translates to:
  /// **'Cara jualan sekarang'**
  String get modeGroup;

  /// No description provided for @deliveryNowTitle.
  ///
  /// In id, this message translates to:
  /// **'Bisa antar sekarang'**
  String get deliveryNowTitle;

  /// No description provided for @deliveryNowSub.
  ///
  /// In id, this message translates to:
  /// **'Ongkir {fee} · sampai {km} km'**
  String deliveryNowSub(String fee, String km);

  /// No description provided for @pause.
  ///
  /// In id, this message translates to:
  /// **'Istirahat'**
  String get pause;

  /// No description provided for @stop.
  ///
  /// In id, this message translates to:
  /// **'Berhenti'**
  String get stop;

  /// No description provided for @stopSemantic.
  ///
  /// In id, this message translates to:
  /// **'Berhenti jualan'**
  String get stopSemantic;

  /// No description provided for @resume.
  ///
  /// In id, this message translates to:
  /// **'Lanjut'**
  String get resume;

  /// No description provided for @resumeSemantic.
  ///
  /// In id, this message translates to:
  /// **'Lanjut jualan'**
  String get resumeSemantic;

  /// No description provided for @restTitle.
  ///
  /// In id, this message translates to:
  /// **'Sedang istirahat'**
  String get restTitle;

  /// No description provided for @restBody.
  ///
  /// In id, this message translates to:
  /// **'Lapak tetap terlihat di peta, tapi pembeli belum bisa pesan.'**
  String get restBody;

  /// No description provided for @answer.
  ///
  /// In id, this message translates to:
  /// **'Jawab'**
  String get answer;

  /// No description provided for @otherDevice.
  ///
  /// In id, this message translates to:
  /// **'Lapak ini juga sedang dibuka di HP lain.'**
  String get otherDevice;

  /// No description provided for @unseenStale.
  ///
  /// In id, this message translates to:
  /// **'Pembeli belum bisa melihat Anda — lokasi belum terkirim.'**
  String get unseenStale;

  /// No description provided for @unseenMove.
  ///
  /// In id, this message translates to:
  /// **'Pembeli belum bisa melihat Anda — jawab dulu: Anda pindah tempat?'**
  String get unseenMove;

  /// No description provided for @compactKeliling.
  ///
  /// In id, this message translates to:
  /// **'Keliling'**
  String get compactKeliling;

  /// No description provided for @compactMangkal.
  ///
  /// In id, this message translates to:
  /// **'Mangkal · {spot}'**
  String compactMangkal(String spot);

  /// No description provided for @toastMangkalAt.
  ///
  /// In id, this message translates to:
  /// **'Mangkal di {spot}'**
  String toastMangkalAt(String spot);

  /// No description provided for @toastKeliling.
  ///
  /// In id, this message translates to:
  /// **'Keliling · lokasi dikirim otomatis'**
  String get toastKeliling;

  /// No description provided for @toastLocationSent.
  ///
  /// In id, this message translates to:
  /// **'Lokasi terkirim'**
  String get toastLocationSent;

  /// No description provided for @toastDeliveryOn.
  ///
  /// In id, this message translates to:
  /// **'Bisa antar: nyala'**
  String get toastDeliveryOn;

  /// No description provided for @toastDeliveryOff.
  ///
  /// In id, this message translates to:
  /// **'Bisa antar: mati'**
  String get toastDeliveryOff;

  /// No description provided for @toastStopped.
  ///
  /// In id, this message translates to:
  /// **'Jualan selesai. Sampai besok!'**
  String get toastStopped;

  /// No description provided for @toastStoppedShort.
  ///
  /// In id, this message translates to:
  /// **'Jualan selesai'**
  String get toastStoppedShort;

  /// No description provided for @toastSpotRemoved.
  ///
  /// In id, this message translates to:
  /// **'Tempat lama {spot} dihapus'**
  String toastSpotRemoved(String spot);

  /// No description provided for @toastResting.
  ///
  /// In id, this message translates to:
  /// **'Istirahat dulu. Lapak tetap terlihat.'**
  String get toastResting;

  /// No description provided for @toastResumed.
  ///
  /// In id, this message translates to:
  /// **'Lanjut jualan'**
  String get toastResumed;

  /// No description provided for @toastQueued.
  ///
  /// In id, this message translates to:
  /// **'Menunggu sinyal. Dikirim otomatis.'**
  String get toastQueued;

  /// No description provided for @stopConfirmTitle.
  ///
  /// In id, this message translates to:
  /// **'Berhenti jualan?'**
  String get stopConfirmTitle;

  /// No description provided for @stopConfirmBody.
  ///
  /// In id, this message translates to:
  /// **'Anda menekan Berhenti dari notifikasi. Pembeli tidak melihat Anda lagi di peta.'**
  String get stopConfirmBody;

  /// No description provided for @stopConfirmNo.
  ///
  /// In id, this message translates to:
  /// **'Belum'**
  String get stopConfirmNo;

  /// No description provided for @catalogTitle.
  ///
  /// In id, this message translates to:
  /// **'Dagangan'**
  String get catalogTitle;

  /// No description provided for @catalogSummary.
  ///
  /// In id, this message translates to:
  /// **'{available} tersedia · {unavailable} habis'**
  String catalogSummary(int available, int unavailable);

  /// No description provided for @catalogAvailable.
  ///
  /// In id, this message translates to:
  /// **'{n} tersedia'**
  String catalogAvailable(int n);

  /// No description provided for @catalogUnavailablePart.
  ///
  /// In id, this message translates to:
  /// **' · {n} habis'**
  String catalogUnavailablePart(int n);

  /// No description provided for @catalogNoPhoto.
  ///
  /// In id, this message translates to:
  /// **'{n} belum ada foto'**
  String catalogNoPhoto(int n);

  /// No description provided for @catalogHidden.
  ///
  /// In id, this message translates to:
  /// **'{n} disembunyikan Admin'**
  String catalogHidden(int n);

  /// No description provided for @catalogEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada dagangan'**
  String get catalogEmptyTitle;

  /// No description provided for @catalogEmptyHome.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan agar pembeli tahu jualan Anda'**
  String get catalogEmptyHome;

  /// No description provided for @endedAutoTitle.
  ///
  /// In id, this message translates to:
  /// **'Jualan diakhiri otomatis'**
  String get endedAutoTitle;

  /// No description provided for @endedNoLocation.
  ///
  /// In id, this message translates to:
  /// **'Sudah lama lokasi tidak terkirim (terakhir {time}). Tekan Mulai Jualan bila masih berjualan.'**
  String endedNoLocation(String time);

  /// No description provided for @endedNoLocationPlain.
  ///
  /// In id, this message translates to:
  /// **'Sudah lama lokasi tidak terkirim. Tekan Mulai Jualan bila masih berjualan.'**
  String get endedNoLocationPlain;

  /// No description provided for @endedSchedule.
  ///
  /// In id, this message translates to:
  /// **'Jadwal di {spot} sudah lewat ({time}).'**
  String endedSchedule(String spot, String time);

  /// No description provided for @endedMangkalMax.
  ///
  /// In id, this message translates to:
  /// **'Sudah 12 jam mangkal tanpa jadwal.'**
  String get endedMangkalMax;

  /// No description provided for @endedAdminTitle.
  ///
  /// In id, this message translates to:
  /// **'Jualan dihentikan Admin'**
  String get endedAdminTitle;

  /// No description provided for @endedAdminBody.
  ///
  /// In id, this message translates to:
  /// **'Hubungi Admin bila ada pertanyaan.'**
  String get endedAdminBody;

  /// No description provided for @chatAdmin.
  ///
  /// In id, this message translates to:
  /// **'Chat Admin'**
  String get chatAdmin;

  /// No description provided for @locGpsOff.
  ///
  /// In id, this message translates to:
  /// **'GPS HP mati. Pembeli tidak bisa melihat posisi Anda.'**
  String get locGpsOff;

  /// No description provided for @locGpsOn.
  ///
  /// In id, this message translates to:
  /// **'Nyalakan GPS'**
  String get locGpsOn;

  /// No description provided for @locDenied.
  ///
  /// In id, this message translates to:
  /// **'Izin lokasi dicabut. Lokasi tidak terkirim.'**
  String get locDenied;

  /// No description provided for @locAllowAgain.
  ///
  /// In id, this message translates to:
  /// **'Izinkan lagi'**
  String get locAllowAgain;

  /// No description provided for @locNoInternet.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada internet. Lokasi terakhir dikirim saat sinyal kembali.'**
  String get locNoInternet;

  /// No description provided for @locBattery.
  ///
  /// In id, this message translates to:
  /// **'HP membatasi aplikasi. Lokasi bisa terlambat.'**
  String get locBattery;

  /// No description provided for @locBatteryFix.
  ///
  /// In id, this message translates to:
  /// **'Atur'**
  String get locBatteryFix;

  /// No description provided for @jualanAlready.
  ///
  /// In id, this message translates to:
  /// **'Anda sudah tampil sebagai Keliling'**
  String get jualanAlready;

  /// No description provided for @jualanTitle.
  ///
  /// In id, this message translates to:
  /// **'Jualan di sini?'**
  String get jualanTitle;

  /// No description provided for @placeNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama tempat'**
  String get placeNameLabel;

  /// No description provided for @yesMangkalHere.
  ///
  /// In id, this message translates to:
  /// **'Ya, mangkal di sini'**
  String get yesMangkalHere;

  /// No description provided for @iKeliling.
  ///
  /// In id, this message translates to:
  /// **'Saya keliling'**
  String get iKeliling;

  /// No description provided for @mangkalTitle.
  ///
  /// In id, this message translates to:
  /// **'Mangkal di sini?'**
  String get mangkalTitle;

  /// No description provided for @mangkalLead.
  ///
  /// In id, this message translates to:
  /// **'Tempat ini belum tersimpan.'**
  String get mangkalLead;

  /// No description provided for @landmarkLabel.
  ///
  /// In id, this message translates to:
  /// **'Patokan'**
  String get landmarkLabel;

  /// No description provided for @landmarkHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: sebelah warung Bu Ani'**
  String get landmarkHint;

  /// No description provided for @spotPhotoLabel.
  ///
  /// In id, this message translates to:
  /// **'Foto tempat'**
  String get spotPhotoLabel;

  /// No description provided for @mangkalMoreSummary.
  ///
  /// In id, this message translates to:
  /// **'Patokan, foto tempat'**
  String get mangkalMoreSummary;

  /// No description provided for @cancelKeepKeliling.
  ///
  /// In id, this message translates to:
  /// **'Batal (tetap Keliling)'**
  String get cancelKeepKeliling;

  /// No description provided for @addressUnknown.
  ///
  /// In id, this message translates to:
  /// **'Alamat belum terbaca. Titik lokasi Anda tetap dipakai.'**
  String get addressUnknown;

  /// No description provided for @moveTitle.
  ///
  /// In id, this message translates to:
  /// **'Anda pindah tempat?'**
  String get moveTitle;

  /// No description provided for @moveBodyDistance.
  ///
  /// In id, this message translates to:
  /// **'Lokasi Anda sekarang sekitar {meters} m dari {spot}.'**
  String moveBodyDistance(int meters, String spot);

  /// No description provided for @moveBody.
  ///
  /// In id, this message translates to:
  /// **'Anda keluar dari {spot}.'**
  String moveBody(String spot);

  /// No description provided for @moveMangkalHere.
  ///
  /// In id, this message translates to:
  /// **'Mangkal di Sini'**
  String get moveMangkalHere;

  /// No description provided for @moveKeliling.
  ///
  /// In id, this message translates to:
  /// **'Keliling'**
  String get moveKeliling;

  /// No description provided for @moveStop.
  ///
  /// In id, this message translates to:
  /// **'Berhenti Jualan'**
  String get moveStop;

  /// No description provided for @permTitle.
  ///
  /// In id, this message translates to:
  /// **'Izinkan lokasi'**
  String get permTitle;

  /// No description provided for @permLeadBold.
  ///
  /// In id, this message translates to:
  /// **'Agar pembeli bisa menemukan gerobak Anda.'**
  String get permLeadBold;

  /// No description provided for @permLeadRest.
  ///
  /// In id, this message translates to:
  /// **'Lokasi hanya dipakai saat Anda berjualan.'**
  String get permLeadRest;

  /// No description provided for @permAllow.
  ///
  /// In id, this message translates to:
  /// **'Izinkan Lokasi'**
  String get permAllow;

  /// No description provided for @permDeniedTitle.
  ///
  /// In id, this message translates to:
  /// **'Lokasi belum diizinkan'**
  String get permDeniedTitle;

  /// No description provided for @permDeniedBody.
  ///
  /// In id, this message translates to:
  /// **'Tanpa lokasi, Anda belum bisa mulai jualan.'**
  String get permDeniedBody;

  /// No description provided for @openSettings.
  ///
  /// In id, this message translates to:
  /// **'Buka Pengaturan HP'**
  String get openSettings;

  /// No description provided for @bgTitle.
  ///
  /// In id, this message translates to:
  /// **'Lokasi saat aplikasi ditutup'**
  String get bgTitle;

  /// No description provided for @bgLead1.
  ///
  /// In id, this message translates to:
  /// **'Saat mangkal, KAKI LIMA memakai lokasi '**
  String get bgLead1;

  /// No description provided for @bgLeadBold.
  ///
  /// In id, this message translates to:
  /// **'walau aplikasi ditutup'**
  String get bgLeadBold;

  /// No description provided for @bgLead2.
  ///
  /// In id, this message translates to:
  /// **' hanya untuk tahu bila Anda pindah tempat. Lokasi tidak dipakai saat Anda tidak berjualan.'**
  String get bgLead2;

  /// No description provided for @bgB1Title.
  ///
  /// In id, this message translates to:
  /// **'Tahu bila Anda pindah'**
  String get bgB1Title;

  /// No description provided for @bgB1Body.
  ///
  /// In id, this message translates to:
  /// **'HP bertanya \"Anda pindah tempat?\"'**
  String get bgB1Body;

  /// No description provided for @bgB2Title.
  ///
  /// In id, this message translates to:
  /// **'Hemat baterai'**
  String get bgB2Title;

  /// No description provided for @bgB2Body.
  ///
  /// In id, this message translates to:
  /// **'Lokasi hanya dicek saat keluar tempat'**
  String get bgB2Body;

  /// No description provided for @bgB3Title.
  ///
  /// In id, this message translates to:
  /// **'Mati saat tidak jualan'**
  String get bgB3Title;

  /// No description provided for @bgB3Body.
  ///
  /// In id, this message translates to:
  /// **'Berhenti Jualan = lokasi berhenti'**
  String get bgB3Body;

  /// No description provided for @bgGuide.
  ///
  /// In id, this message translates to:
  /// **'Di layar berikutnya pilih \"Izinkan sepanjang waktu\".'**
  String get bgGuide;

  /// No description provided for @notifKelilingTitle.
  ///
  /// In id, this message translates to:
  /// **'Sedang keliling'**
  String get notifKelilingTitle;

  /// No description provided for @notifKelilingBody.
  ///
  /// In id, this message translates to:
  /// **'Lokasi terkirim ke pembeli.'**
  String get notifKelilingBody;

  /// No description provided for @notifStillTitle.
  ///
  /// In id, this message translates to:
  /// **'Masih berjualan?'**
  String get notifStillTitle;

  /// No description provided for @notifStillKeliling.
  ///
  /// In id, this message translates to:
  /// **'Lokasi Anda belum terkirim. Sesi berakhir pukul {time}.'**
  String notifStillKeliling(String time);

  /// No description provided for @notifStillMangkal.
  ///
  /// In id, this message translates to:
  /// **'Sesi di {spot} berakhir pukul {time}.'**
  String notifStillMangkal(String spot, String time);

  /// No description provided for @notifStillYes.
  ///
  /// In id, this message translates to:
  /// **'Masih jualan'**
  String get notifStillYes;

  /// No description provided for @channelSession.
  ///
  /// In id, this message translates to:
  /// **'Sesi jualan'**
  String get channelSession;

  /// No description provided for @channelSessionDesc.
  ///
  /// In id, this message translates to:
  /// **'Tanda sedang keliling (lokasi dikirim).'**
  String get channelSessionDesc;

  /// No description provided for @channelLocation.
  ///
  /// In id, this message translates to:
  /// **'Lokasi & pindah tempat'**
  String get channelLocation;

  /// No description provided for @channelLocationDesc.
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan \"Anda pindah tempat?\" dan \"Masih berjualan?\".'**
  String get channelLocationDesc;

  /// No description provided for @sortButton.
  ///
  /// In id, this message translates to:
  /// **'Urutkan'**
  String get sortButton;

  /// No description provided for @sortTitle.
  ///
  /// In id, this message translates to:
  /// **'Atur urutan'**
  String get sortTitle;

  /// No description provided for @sortSub.
  ///
  /// In id, this message translates to:
  /// **'Pembeli melihat urutan yang sama'**
  String get sortSub;

  /// No description provided for @sortHint.
  ///
  /// In id, this message translates to:
  /// **'Tekan panah, atau tahan ⋮⋮ lalu geser.'**
  String get sortHint;

  /// No description provided for @moveUp.
  ///
  /// In id, this message translates to:
  /// **'Naikkan'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In id, this message translates to:
  /// **'Turunkan'**
  String get moveDown;

  /// No description provided for @dragHandle.
  ///
  /// In id, this message translates to:
  /// **'Tahan lalu geser'**
  String get dragHandle;

  /// No description provided for @sortSaved.
  ///
  /// In id, this message translates to:
  /// **'Urutan disimpan'**
  String get sortSaved;

  /// No description provided for @sortLeaveTitle.
  ///
  /// In id, this message translates to:
  /// **'Simpan urutan?'**
  String get sortLeaveTitle;

  /// No description provided for @sortLeaveBody.
  ///
  /// In id, this message translates to:
  /// **'Urutan yang baru belum disimpan.'**
  String get sortLeaveBody;

  /// No description provided for @sortDiscard.
  ///
  /// In id, this message translates to:
  /// **'Jangan simpan'**
  String get sortDiscard;

  /// No description provided for @photoReminderTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah foto agar pembeli tertarik'**
  String get photoReminderTitle;

  /// No description provided for @photoReminderBody.
  ///
  /// In id, this message translates to:
  /// **'{n} dagangan belum ada foto.'**
  String photoReminderBody(int n);

  /// No description provided for @noPhotoAdd.
  ///
  /// In id, this message translates to:
  /// **'Belum ada foto · Tambah foto'**
  String get noPhotoAdd;

  /// No description provided for @hiddenBox.
  ///
  /// In id, this message translates to:
  /// **'Disembunyikan Admin: {reason}'**
  String hiddenBox(String reason);

  /// No description provided for @askAdmin.
  ///
  /// In id, this message translates to:
  /// **'Tanya Admin'**
  String get askAdmin;

  /// No description provided for @stockTag.
  ///
  /// In id, this message translates to:
  /// **'Stok {n}'**
  String stockTag(int n);

  /// No description provided for @addProduct.
  ///
  /// In id, this message translates to:
  /// **'Tambah dagangan'**
  String get addProduct;

  /// No description provided for @catalogEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Tambah satu, atau minta bantuan Admin.'**
  String get catalogEmptyBody;

  /// No description provided for @askAdminHelp.
  ///
  /// In id, this message translates to:
  /// **'Minta bantuan Admin'**
  String get askAdminHelp;

  /// No description provided for @catalogLoadFailed.
  ///
  /// In id, this message translates to:
  /// **'Dagangan belum bisa dimuat'**
  String get catalogLoadFailed;

  /// No description provided for @toastAvailability.
  ///
  /// In id, this message translates to:
  /// **'{name}: {label}'**
  String toastAvailability(String name, String label);

  /// No description provided for @stockSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Isi jumlah stok dulu'**
  String get stockSheetTitle;

  /// No description provided for @stockSheetBody.
  ///
  /// In id, this message translates to:
  /// **'Stok {name} sedang 0. Berapa yang ada sekarang?'**
  String stockSheetBody(String name);

  /// No description provided for @saveAndAvailable.
  ///
  /// In id, this message translates to:
  /// **'Simpan & Tersedia'**
  String get saveAndAvailable;

  /// No description provided for @productHiddenSemantic.
  ///
  /// In id, this message translates to:
  /// **'disembunyikan Admin'**
  String get productHiddenSemantic;

  /// No description provided for @waTitleAsk.
  ///
  /// In id, this message translates to:
  /// **'Tanya Admin'**
  String get waTitleAsk;

  /// No description provided for @waTitleChange.
  ///
  /// In id, this message translates to:
  /// **'Minta ubah lewat Admin'**
  String get waTitleChange;

  /// No description provided for @waLeadChange.
  ///
  /// In id, this message translates to:
  /// **'Nama usaha, jenis dagangan, dan cara jualan diperiksa Admin agar pembeli tetap percaya. Pesan ini akan terisi otomatis:'**
  String get waLeadChange;

  /// No description provided for @waTitleHelp.
  ///
  /// In id, this message translates to:
  /// **'Minta bantuan Admin'**
  String get waTitleHelp;

  /// No description provided for @waProductHidden.
  ///
  /// In id, this message translates to:
  /// **'Halo Admin KAKI LIMA, saya {name} (lapak {business}). Dagangan \"{product}\" disembunyikan: {reason}. Mohon bantuannya.'**
  String waProductHidden(
    String name,
    String business,
    String product,
    String reason,
  );

  /// No description provided for @waFillCatalog.
  ///
  /// In id, this message translates to:
  /// **'Halo Admin KAKI LIMA, saya {name} (lapak {business}). Tolong isikan dagangan saya.'**
  String waFillCatalog(String name, String business);

  /// No description provided for @waChangeData.
  ///
  /// In id, this message translates to:
  /// **'Halo Admin KAKI LIMA, saya {name} (lapak {business}). Saya ingin mengubah: '**
  String waChangeData(String name, String business);

  /// No description provided for @waWrongPoint.
  ///
  /// In id, this message translates to:
  /// **'Halo Admin KAKI LIMA, saya {name} (lapak {business}). Titik tempat \"{spot}\" salah, mohon dibetulkan.'**
  String waWrongPoint(String name, String business, String spot);

  /// No description provided for @waHelp.
  ///
  /// In id, this message translates to:
  /// **'Halo Admin KAKI LIMA, saya {name} (lapak {business}). Saya butuh bantuan.'**
  String waHelp(String name, String business);

  /// No description provided for @productAddTitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah dagangan'**
  String get productAddTitle;

  /// No description provided for @productEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah dagangan'**
  String get productEditTitle;

  /// No description provided for @photoLabel.
  ///
  /// In id, this message translates to:
  /// **'Foto'**
  String get photoLabel;

  /// No description provided for @photoLater.
  ///
  /// In id, this message translates to:
  /// **'(boleh menyusul)'**
  String get photoLater;

  /// No description provided for @photoBoxHint.
  ///
  /// In id, this message translates to:
  /// **'Foto membuat pembeli tertarik'**
  String get photoBoxHint;

  /// No description provided for @photoChange.
  ///
  /// In id, this message translates to:
  /// **'Ganti'**
  String get photoChange;

  /// No description provided for @photoRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus foto'**
  String get photoRemove;

  /// No description provided for @nameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama dagangan'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Bakso urat'**
  String get nameHint;

  /// No description provided for @nameDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Nama ini sudah ada. Tetap simpan boleh.'**
  String get nameDuplicate;

  /// No description provided for @priceLabel.
  ///
  /// In id, this message translates to:
  /// **'Harga'**
  String get priceLabel;

  /// No description provided for @priceNote.
  ///
  /// In id, this message translates to:
  /// **'Harga baru berlaku untuk pesanan berikutnya.'**
  String get priceNote;

  /// No description provided for @unitLabel.
  ///
  /// In id, this message translates to:
  /// **'Satuan'**
  String get unitLabel;

  /// No description provided for @unitOtherHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis satuan, mis. biji'**
  String get unitOtherHint;

  /// No description provided for @descriptionLabel.
  ///
  /// In id, this message translates to:
  /// **'Keterangan'**
  String get descriptionLabel;

  /// No description provided for @descriptionHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Isi 5 butir, kuah sapi'**
  String get descriptionHint;

  /// No description provided for @morePhotosLabel.
  ///
  /// In id, this message translates to:
  /// **'Foto tambahan'**
  String get morePhotosLabel;

  /// No description provided for @photoCount.
  ///
  /// In id, this message translates to:
  /// **'{n}/5 foto'**
  String photoCount(int n);

  /// No description provided for @addPhoto.
  ///
  /// In id, this message translates to:
  /// **'Tambah foto'**
  String get addPhoto;

  /// No description provided for @makeMain.
  ///
  /// In id, this message translates to:
  /// **'Jadikan foto utama'**
  String get makeMain;

  /// No description provided for @mainPhoto.
  ///
  /// In id, this message translates to:
  /// **'Foto utama'**
  String get mainPhoto;

  /// No description provided for @trackStock.
  ///
  /// In id, this message translates to:
  /// **'Hitung stok'**
  String get trackStock;

  /// No description provided for @trackStockBody.
  ///
  /// In id, this message translates to:
  /// **'Bila habis (0), otomatis ditandai Habis. Angka hanya terlihat Anda dan Admin.'**
  String get trackStockBody;

  /// No description provided for @stockLabel.
  ///
  /// In id, this message translates to:
  /// **'Jumlah stok'**
  String get stockLabel;

  /// No description provided for @summaryUnit.
  ///
  /// In id, this message translates to:
  /// **'Satuan: {unit}'**
  String summaryUnit(String unit);

  /// No description provided for @summaryStock.
  ///
  /// In id, this message translates to:
  /// **'Stok dihitung'**
  String get summaryStock;

  /// No description provided for @summaryStockN.
  ///
  /// In id, this message translates to:
  /// **'Stok dihitung ({n})'**
  String summaryStockN(int n);

  /// No description provided for @summaryPhotos.
  ///
  /// In id, this message translates to:
  /// **'{n} foto tambahan'**
  String summaryPhotos(int n);

  /// No description provided for @summaryDescription.
  ///
  /// In id, this message translates to:
  /// **'Ada keterangan'**
  String get summaryDescription;

  /// No description provided for @moreSummaryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Satuan, keterangan, foto tambahan, hitung stok'**
  String get moreSummaryEmpty;

  /// No description provided for @deleteProductLink.
  ///
  /// In id, this message translates to:
  /// **'Hapus dagangan ini'**
  String get deleteProductLink;

  /// No description provided for @deleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus {name}?'**
  String deleteTitle(String name);

  /// No description provided for @deleteProductBody.
  ///
  /// In id, this message translates to:
  /// **'Dagangan ini tidak tampil lagi ke pembeli. Pesanan lama tidak berubah.'**
  String get deleteProductBody;

  /// No description provided for @toastDeleted.
  ///
  /// In id, this message translates to:
  /// **'{name} dihapus'**
  String toastDeleted(String name);

  /// No description provided for @toastSavedItem.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan · {name}'**
  String toastSavedItem(String name);

  /// No description provided for @toastSavedNoPhoto.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan. Jangan lupa tambah foto ya.'**
  String get toastSavedNoPhoto;

  /// No description provided for @discardTitle.
  ///
  /// In id, this message translates to:
  /// **'Buang perubahan?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In id, this message translates to:
  /// **'Isian yang belum disimpan akan hilang.'**
  String get discardBody;

  /// No description provided for @keepEditing.
  ///
  /// In id, this message translates to:
  /// **'Lanjut isi'**
  String get keepEditing;

  /// No description provided for @discard.
  ///
  /// In id, this message translates to:
  /// **'Buang'**
  String get discard;

  /// No description provided for @saveFailed.
  ///
  /// In id, this message translates to:
  /// **'Belum tersimpan. Isian Anda tidak hilang.'**
  String get saveFailed;

  /// No description provided for @saveNeedsInternet.
  ///
  /// In id, this message translates to:
  /// **'Butuh internet untuk menyimpan'**
  String get saveNeedsInternet;

  /// No description provided for @hiddenBannerTitle.
  ///
  /// In id, this message translates to:
  /// **'Disembunyikan Admin'**
  String get hiddenBannerTitle;

  /// No description provided for @adminNote.
  ///
  /// In id, this message translates to:
  /// **'Catatan Admin: \"{note}\"'**
  String adminNote(String note);

  /// No description provided for @nameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama dagangan 2–60 huruf.'**
  String get nameRequired;

  /// No description provided for @priceRequired.
  ///
  /// In id, this message translates to:
  /// **'Harga Rp100 sampai Rp10.000.000.'**
  String get priceRequired;

  /// No description provided for @settingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan Lapak'**
  String get settingsTitle;

  /// No description provided for @stallPhotoTitle.
  ///
  /// In id, this message translates to:
  /// **'Foto lapak'**
  String get stallPhotoTitle;

  /// No description provided for @stallPhotoHelp.
  ///
  /// In id, this message translates to:
  /// **'Foto ini tampil di halaman lapak untuk pembeli.'**
  String get stallPhotoHelp;

  /// No description provided for @stallPhotoSemantic.
  ///
  /// In id, this message translates to:
  /// **'Foto lapak {name}'**
  String stallPhotoSemantic(String name);

  /// No description provided for @changePhoto.
  ///
  /// In id, this message translates to:
  /// **'Ganti Foto'**
  String get changePhoto;

  /// No description provided for @addStallPhoto.
  ///
  /// In id, this message translates to:
  /// **'Tambah Foto'**
  String get addStallPhoto;

  /// No description provided for @noStallPhoto.
  ///
  /// In id, this message translates to:
  /// **'Belum ada foto lapak'**
  String get noStallPhoto;

  /// No description provided for @stallPhotoSheetTitle.
  ///
  /// In id, this message translates to:
  /// **'Ganti foto lapak'**
  String get stallPhotoSheetTitle;

  /// No description provided for @stallPhotoSheetLead.
  ///
  /// In id, this message translates to:
  /// **'Foto gerobak atau lapak Anda dari depan, terang, tidak buram.'**
  String get stallPhotoSheetLead;

  /// No description provided for @usePhoto.
  ///
  /// In id, this message translates to:
  /// **'Pakai Foto Ini'**
  String get usePhoto;

  /// No description provided for @pickAnother.
  ///
  /// In id, this message translates to:
  /// **'Pilih foto lain'**
  String get pickAnother;

  /// No description provided for @photoUploadFailed.
  ///
  /// In id, this message translates to:
  /// **'Foto belum terkirim.'**
  String get photoUploadFailed;

  /// No description provided for @stallDataTitle.
  ///
  /// In id, this message translates to:
  /// **'Data lapak'**
  String get stallDataTitle;

  /// No description provided for @businessNameLabel.
  ///
  /// In id, this message translates to:
  /// **'Nama usaha'**
  String get businessNameLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In id, this message translates to:
  /// **'Jenis dagangan'**
  String get categoryLabel;

  /// No description provided for @sellerTypeLabel.
  ///
  /// In id, this message translates to:
  /// **'Cara jualan'**
  String get sellerTypeLabel;

  /// No description provided for @lockedSemantic.
  ///
  /// In id, this message translates to:
  /// **'hanya bisa diubah Admin'**
  String get lockedSemantic;

  /// No description provided for @requestChange.
  ///
  /// In id, this message translates to:
  /// **'Minta ubah lewat Admin'**
  String get requestChange;

  /// No description provided for @deliveryTitle.
  ///
  /// In id, this message translates to:
  /// **'Saya bisa mengantar'**
  String get deliveryTitle;

  /// No description provided for @deliveryBody.
  ///
  /// In id, this message translates to:
  /// **'Pembeli bisa memilih diantar saat Anda sedang jualan.'**
  String get deliveryBody;

  /// No description provided for @feeTitle.
  ///
  /// In id, this message translates to:
  /// **'Ongkir'**
  String get feeTitle;

  /// No description provided for @feeFree.
  ///
  /// In id, this message translates to:
  /// **'Gratis'**
  String get feeFree;

  /// No description provided for @feeHelp.
  ///
  /// In id, this message translates to:
  /// **'Satu tarif untuk setiap pesanan.'**
  String get feeHelp;

  /// No description provided for @radiusTitle.
  ///
  /// In id, this message translates to:
  /// **'Jarak antar'**
  String get radiusTitle;

  /// No description provided for @radiusDefault.
  ///
  /// In id, this message translates to:
  /// **'bawaan'**
  String get radiusDefault;

  /// No description provided for @radiusChip.
  ///
  /// In id, this message translates to:
  /// **'{km} km'**
  String radiusChip(String km);

  /// No description provided for @radiusHelp.
  ///
  /// In id, this message translates to:
  /// **'Dihitung dari posisi Anda saat ada pesanan.'**
  String get radiusHelp;

  /// No description provided for @contactTitle.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan tombol telepon & WhatsApp di halaman lapak'**
  String get contactTitle;

  /// No description provided for @contactBody.
  ///
  /// In id, this message translates to:
  /// **'Pembeli yang sudah masuk bisa menelepon / WA Anda dari halaman lapak. Nomor Anda tidak ditampilkan.'**
  String get contactBody;

  /// No description provided for @spotsRowTitle.
  ///
  /// In id, this message translates to:
  /// **'Tempat mangkal saya'**
  String get spotsRowTitle;

  /// No description provided for @spotsRowSub.
  ///
  /// In id, this message translates to:
  /// **'{n} tempat · {primary} (utama)'**
  String spotsRowSub(int n, String primary);

  /// No description provided for @spotsRowCount.
  ///
  /// In id, this message translates to:
  /// **'{n} tempat'**
  String spotsRowCount(int n);

  /// No description provided for @bgRowTitle.
  ///
  /// In id, this message translates to:
  /// **'Pemberitahuan pindah tempat'**
  String get bgRowTitle;

  /// No description provided for @bgOn.
  ///
  /// In id, this message translates to:
  /// **'Nyala'**
  String get bgOn;

  /// No description provided for @bgOff.
  ///
  /// In id, this message translates to:
  /// **'Mati — hanya dicek saat aplikasi dibuka'**
  String get bgOff;

  /// No description provided for @turnOn.
  ///
  /// In id, this message translates to:
  /// **'Nyalakan'**
  String get turnOn;

  /// No description provided for @toastDeliveryOffSelling.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan. Bisa antar sekarang ikut mati.'**
  String get toastDeliveryOffSelling;

  /// No description provided for @spotsTitle.
  ///
  /// In id, this message translates to:
  /// **'Tempat mangkal saya'**
  String get spotsTitle;

  /// No description provided for @spotsCount.
  ///
  /// In id, this message translates to:
  /// **'{n} dari {max} tempat'**
  String spotsCount(int n, int max);

  /// No description provided for @spotsLead.
  ///
  /// In id, this message translates to:
  /// **'Tempat tersimpan sendiri saat Anda mangkal. Pembeli melihat jadwalnya saat Anda belum jualan.'**
  String get spotsLead;

  /// No description provided for @spotLandmark.
  ///
  /// In id, this message translates to:
  /// **'Patokan: {landmark}'**
  String spotLandmark(String landmark);

  /// No description provided for @noSchedule.
  ///
  /// In id, this message translates to:
  /// **'Belum ada jadwal'**
  String get noSchedule;

  /// No description provided for @inUse.
  ///
  /// In id, this message translates to:
  /// **'Sedang dipakai'**
  String get inUse;

  /// No description provided for @primaryTag.
  ///
  /// In id, this message translates to:
  /// **'Utama'**
  String get primaryTag;

  /// No description provided for @willBeReplaced.
  ///
  /// In id, this message translates to:
  /// **'akan diganti'**
  String get willBeReplaced;

  /// No description provided for @spotsFullReplace.
  ///
  /// In id, this message translates to:
  /// **'Sudah {max} tempat. Tempat baru akan menggantikan {name} (paling lama tidak dipakai, tanpa jadwal).'**
  String spotsFullReplace(int max, String name);

  /// No description provided for @spotsFullBlocked.
  ///
  /// In id, this message translates to:
  /// **'Sudah {max} tempat, semuanya berjadwal. Hapus satu tempat untuk menambah.'**
  String spotsFullBlocked(int max);

  /// No description provided for @addFromHere.
  ///
  /// In id, this message translates to:
  /// **'Tambah dari lokasi saya'**
  String get addFromHere;

  /// No description provided for @addFromHereHelp.
  ///
  /// In id, this message translates to:
  /// **'Berdiri di tempat mangkal, lalu tekan.'**
  String get addFromHereHelp;

  /// No description provided for @spotsEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada tempat mangkal'**
  String get spotsEmptyTitle;

  /// No description provided for @spotsEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Tempat tersimpan sendiri saat Anda mangkal. Atau tambah sekarang dari lokasi Anda.'**
  String get spotsEmptyBody;

  /// No description provided for @saveSpotTitle.
  ///
  /// In id, this message translates to:
  /// **'Simpan tempat ini?'**
  String get saveSpotTitle;

  /// No description provided for @saveSpot.
  ///
  /// In id, this message translates to:
  /// **'Simpan Tempat'**
  String get saveSpot;

  /// No description provided for @toastSpotSaved.
  ///
  /// In id, this message translates to:
  /// **'Tempat disimpan · {name}'**
  String toastSpotSaved(String name);

  /// No description provided for @toastSpotReused.
  ///
  /// In id, this message translates to:
  /// **'Memakai tempat: {name}'**
  String toastSpotReused(String name);

  /// No description provided for @spotsLimitTitle.
  ///
  /// In id, this message translates to:
  /// **'Tempat sudah {max}'**
  String spotsLimitTitle(int max);

  /// No description provided for @gpsOffTitle.
  ///
  /// In id, this message translates to:
  /// **'Lokasi HP mati'**
  String get gpsOffTitle;

  /// No description provided for @gpsOffBody.
  ///
  /// In id, this message translates to:
  /// **'Nyalakan lokasi agar tempat bisa disimpan.'**
  String get gpsOffBody;

  /// No description provided for @positionUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Lokasi belum didapat. Coba di tempat terbuka.'**
  String get positionUnavailable;

  /// No description provided for @spotEditTitle.
  ///
  /// In id, this message translates to:
  /// **'Ubah tempat'**
  String get spotEditTitle;

  /// No description provided for @mapSemantic.
  ///
  /// In id, this message translates to:
  /// **'Peta titik tempat {name}'**
  String mapSemantic(String name);

  /// No description provided for @pointNote.
  ///
  /// In id, this message translates to:
  /// **'Titik tidak bisa digeser di sini. Salah titik?'**
  String get pointNote;

  /// No description provided for @askAdminShort.
  ///
  /// In id, this message translates to:
  /// **'Minta Admin'**
  String get askAdminShort;

  /// No description provided for @scheduleTitle.
  ///
  /// In id, this message translates to:
  /// **'Kapan Anda biasanya di sini?'**
  String get scheduleTitle;

  /// No description provided for @scheduleLead.
  ///
  /// In id, this message translates to:
  /// **'Pembeli melihat jadwal ini saat Anda belum jualan. Kosongkan bila tidak tentu.'**
  String get scheduleLead;

  /// No description provided for @scheduleEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada jadwal. Pembeli melihat \"Jadwal tidak tetap\".'**
  String get scheduleEmpty;

  /// No description provided for @addSchedule.
  ///
  /// In id, this message translates to:
  /// **'Tambah jadwal'**
  String get addSchedule;

  /// No description provided for @deleteSchedule.
  ///
  /// In id, this message translates to:
  /// **'Hapus jadwal ini'**
  String get deleteSchedule;

  /// No description provided for @scheduleSummary.
  ///
  /// In id, this message translates to:
  /// **'{days} · {start}–{end}'**
  String scheduleSummary(String days, String start, String end);

  /// No description provided for @scheduleNoDays.
  ///
  /// In id, this message translates to:
  /// **'Pilih hari'**
  String get scheduleNoDays;

  /// No description provided for @timezoneNote.
  ///
  /// In id, this message translates to:
  /// **'Jam {tz} (waktu lapak)'**
  String timezoneNote(String tz);

  /// No description provided for @primaryToggle.
  ///
  /// In id, this message translates to:
  /// **'Jadikan tempat utama'**
  String get primaryToggle;

  /// No description provided for @primaryBody.
  ///
  /// In id, this message translates to:
  /// **'Dipilih lebih dulu bila dua tempat sama dekat.'**
  String get primaryBody;

  /// No description provided for @isPrimary.
  ///
  /// In id, this message translates to:
  /// **'Ini tempat utama Anda'**
  String get isPrimary;

  /// No description provided for @deleteSpotLink.
  ///
  /// In id, this message translates to:
  /// **'Hapus tempat ini'**
  String get deleteSpotLink;

  /// No description provided for @deleteSpotBody.
  ///
  /// In id, this message translates to:
  /// **'Jadwalnya ikut terhapus. Pembeli tidak melihat tempat ini lagi.'**
  String get deleteSpotBody;

  /// No description provided for @spotInUseNoDelete.
  ///
  /// In id, this message translates to:
  /// **'Tempat ini sedang Anda pakai. Ganti tempat dulu.'**
  String get spotInUseNoDelete;

  /// No description provided for @sameTimeError.
  ///
  /// In id, this message translates to:
  /// **'Jam mulai dan selesai tidak boleh sama.'**
  String get sameTimeError;

  /// No description provided for @noDaysError.
  ///
  /// In id, this message translates to:
  /// **'Pilih paling sedikit satu hari.'**
  String get noDaysError;

  /// No description provided for @overlapError.
  ///
  /// In id, this message translates to:
  /// **'Jam bertumpuk pada hari {day}.'**
  String overlapError(String day);

  /// No description provided for @toastSpotUpdated.
  ///
  /// In id, this message translates to:
  /// **'Tempat disimpan'**
  String get toastSpotUpdated;

  /// No description provided for @endTimeSub.
  ///
  /// In id, this message translates to:
  /// **'{days}, mulai {time}'**
  String endTimeSub(String days, String time);

  /// No description provided for @nightDetail.
  ///
  /// In id, this message translates to:
  /// **'({day} {time})'**
  String nightDetail(String day, String time);

  /// No description provided for @spotNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama tempat 2–60 huruf.'**
  String get spotNameRequired;

  /// No description provided for @spotPhotoSemantic.
  ///
  /// In id, this message translates to:
  /// **'Foto tempat {name}'**
  String spotPhotoSemantic(String name);

  /// No description provided for @accountTitle.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get accountTitle;

  /// No description provided for @stallSection.
  ///
  /// In id, this message translates to:
  /// **'Lapak'**
  String get stallSection;

  /// No description provided for @settingsRowSub.
  ///
  /// In id, this message translates to:
  /// **'Foto, antar, tombol telepon'**
  String get settingsRowSub;

  /// No description provided for @otherSection.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get otherSection;

  /// No description provided for @help.
  ///
  /// In id, this message translates to:
  /// **'Bantuan'**
  String get help;

  /// No description provided for @helpSub.
  ///
  /// In id, this message translates to:
  /// **'Chat Admin di WhatsApp'**
  String get helpSub;

  /// No description provided for @logout.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get logout;

  /// No description provided for @logoutUnavailable.
  ///
  /// In id, this message translates to:
  /// **'Keluar belum tersedia di versi uji ini.'**
  String get logoutUnavailable;

  /// No description provided for @demoBanner.
  ///
  /// In id, this message translates to:
  /// **'Mode demo: data contoh, belum tersambung server.'**
  String get demoBanner;

  /// No description provided for @devLogRow.
  ///
  /// In id, this message translates to:
  /// **'Log purwarupa lokasi'**
  String get devLogRow;

  /// No description provided for @devLogRowSub.
  ///
  /// In id, this message translates to:
  /// **'Khusus uji di HP (dev)'**
  String get devLogRowSub;

  /// No description provided for @notifTitle.
  ///
  /// In id, this message translates to:
  /// **'Notifikasi'**
  String get notifTitle;

  /// No description provided for @notifEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada notifikasi'**
  String get notifEmptyTitle;

  /// No description provided for @notifEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Kabar dari Admin dan sesi jualan muncul di sini.'**
  String get notifEmptyBody;

  /// No description provided for @notifYesterday.
  ///
  /// In id, this message translates to:
  /// **'Kemarin {time}'**
  String notifYesterday(String time);

  /// No description provided for @areaCatalog.
  ///
  /// In id, this message translates to:
  /// **'Dagangan'**
  String get areaCatalog;

  /// No description provided for @areaHome.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get areaHome;

  /// No description provided for @areaSpots.
  ///
  /// In id, this message translates to:
  /// **'Tempat mangkal'**
  String get areaSpots;

  /// No description provided for @areaSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan Lapak'**
  String get areaSettings;

  /// No description provided for @unreadSemantic.
  ///
  /// In id, this message translates to:
  /// **'belum dibaca'**
  String get unreadSemantic;

  /// No description provided for @protoTitle.
  ///
  /// In id, this message translates to:
  /// **'Purwarupa lokasi'**
  String get protoTitle;

  /// No description provided for @protoLead.
  ///
  /// In id, this message translates to:
  /// **'Khusus uji di HP sungguhan. Tidak mengirim apa pun ke server; semua kejadian dicatat di HP ini.'**
  String get protoLead;

  /// No description provided for @protoStatus.
  ///
  /// In id, this message translates to:
  /// **'Layanan keliling: {keliling} · Geofence: {geofence}'**
  String protoStatus(String keliling, String geofence);

  /// No description provided for @protoOn.
  ///
  /// In id, this message translates to:
  /// **'nyala'**
  String get protoOn;

  /// No description provided for @protoOff.
  ///
  /// In id, this message translates to:
  /// **'mati'**
  String get protoOff;

  /// No description provided for @protoTestMove.
  ///
  /// In id, this message translates to:
  /// **'Uji \"Anda pindah tempat?\"'**
  String get protoTestMove;

  /// No description provided for @protoTestStill.
  ///
  /// In id, this message translates to:
  /// **'Uji \"Masih berjualan?\"'**
  String get protoTestStill;

  /// No description provided for @protoClear.
  ///
  /// In id, this message translates to:
  /// **'Hapus log'**
  String get protoClear;

  /// No description provided for @protoEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada catatan.'**
  String get protoEmpty;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
