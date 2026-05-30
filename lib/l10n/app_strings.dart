import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';

class AppStrings {
  static String _lang = 'en';
  static String get currentLang => _lang;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('app_lang');
    if (saved != null) {
      _lang = saved;
    } else {
      final locale = PlatformDispatcher.instance.locale.languageCode;
      _lang = locale == 'id' ? 'id' : 'en';
    }
  }

  static Future<void> setLanguage(String lang) async {
    _lang = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', lang);
  }

  static String get appTitle => _t('Org Chart Builder', 'Pembuat Struktur Organisasi');
  static String get onboard1Title => _t('Build Your Org Chart', 'Buat Struktur Organisasi');
  static String get onboard1Sub => _t('Create beautiful organization structures\nin just a few taps', 'Buat struktur organisasi yang menarik\nhanya dalam beberapa ketukan');
  static String get onboard2Title => _t('Drag & Drop', 'Seret & Lepas');
  static String get onboard2Sub => _t('Easily rearrange members by dragging\nthem to a new position', 'Atur ulang anggota dengan mudah\ncukup seret ke posisi baru');
  static String get onboard3Title => _t('Export & Share', 'Ekspor & Bagikan');
  static String get onboard3Sub => _t('Download your chart as a clean\nimage or PDF — ready to share', 'Unduh chart sebagai gambar\natau PDF — siap dibagikan');
  static String get skip => _t('Skip', 'Lewati');
  static String get next => _t('Next', 'Lanjut');
  static String get getStarted => _t('Get Started', 'Mulai');
  static String get orgCharts => _t('Org Charts', 'Struktur Organisasi');
  static String get noChartsYet => _t('No org charts yet', 'Belum ada struktur organisasi');
  static String get tapToCreate => _t('Tap + to create one', 'Ketuk + untuk membuat');
  static String get createNew => _t('Create New', 'Buat Baru');
  static String get chooseLayout => _t('Choose Layout', 'Pilih Layout');
  static String get selectLayout => _t('Select a layout style for your org chart', 'Pilih gaya layout untuk struktur organisasi');
  static String get createOrgChart => _t('Create Org Chart', 'Buat Struktur Organisasi');
  static String get chartName => _t('Chart Name', 'Nama Chart');
  static String get rootPersonName => _t('Root Person Name', 'Nama Pimpinan');
  static String get position => _t('Position', 'Jabatan');
  static String get cancel => _t('Cancel', 'Batal');
  static String get create => _t('Create', 'Buat');
  static String get edit => _t('Edit', 'Edit');
  static String get save => _t('Save', 'Simpan');
  static String get addMember => _t('Add Member', 'Tambah Anggota');
  static String get add => _t('Add', 'Tambah');
  static String get name => _t('Name', 'Nama');
  static String get title => _t('Title', 'Jabatan');
  static String get jobDescription => _t('Job Description', 'Deskripsi Pekerjaan');
  static String get photoUrl => _t('Photo URL', 'URL Foto');
  static String get exportImage => _t('Export Image', 'Ekspor Gambar');
  static String get exportPdf => _t('Export PDF', 'Ekspor PDF');
  static String get settings => _t('Settings', 'Pengaturan');
  static String get language => _t('Language', 'Bahasa');
  static String get about => _t('About', 'Tentang');
  static String get version => _t('Version', 'Versi');
  static String get duplicate => _t('Duplicate', 'Duplikat');
  static String get rename => _t('Rename', 'Ubah Nama');
  static String get share => _t('Share', 'Bagikan');
  static String get delete => _t('Delete', 'Hapus');
  static String members(int n) => _t('$n members', '$n anggota');

  static String _t(String en, String id) => _lang == 'id' ? id : en;
}
