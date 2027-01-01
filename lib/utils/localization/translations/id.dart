import '../locale_keys.dart';
import 'en.dart';

class IdTranslations {
  IdTranslations._();

  static final Map<String, String> translations = Map<String, String>.from(
      EnTranslations.translations)
    ..addAll({
      LocaleKeys.success: 'Berhasil',
      LocaleKeys.error: 'Kesalahan',
      LocaleKeys.info: 'Informasi',
      LocaleKeys.warning: 'Peringatan',
      LocaleKeys.close: 'Tutup',
      LocaleKeys.cancel: 'Batal',
      LocaleKeys.confirm: 'Konfirmasi',
      LocaleKeys.ok: 'Oke',
      LocaleKeys.save: 'Simpan',
      LocaleKeys.delete: 'Hapus',
      LocaleKeys.bookmarkEditorTitle: 'Edit penanda',
      LocaleKeys.bookmarkCurrentFile: 'Berkas saat ini',
      LocaleKeys.bookmarkCurrentPlaylist: 'Daftar putar saat ini',
      LocaleKeys.bookmarkSearch: 'Cari penanda',
      LocaleKeys.bookmarkNoResults: 'Penanda tidak ditemukan',
      LocaleKeys.bookmarkEditTime: 'Ubah waktu',
      LocaleKeys.bookmarkBatchChangeTime: 'Geser waktu yang dipilih',
      LocaleKeys.bookmarkBatchOffsetLabel:
          'Selisih dalam detik (positif atau negatif)',
      LocaleKeys.bookmarkBatchOffsetInvalid:
          'Masukkan selisih bilangan bulat maksimal 24 jam.',
      LocaleKeys.bookmarkSelectForBatch: 'Pilih penanda yang akan digeser.',
      LocaleKeys.bookmarkTimeAlreadyExists:
          'Penanda pada waktu tersebut sudah ada di berkas ini.',
      LocaleKeys.bookmarkSaveFailed: 'Perubahan penanda gagal disimpan: @error',
      LocaleKeys.clearAll: 'Hapus Semua',
      LocaleKeys.noVideoPlaying: 'Tidak ada video yang sedang diputar',
      LocaleKeys.menuNavigate: 'Navigasi',
      LocaleKeys.menuSkins: 'Tampilan',
      LocaleKeys.menuSetIdleLogo: 'Pilih Logo Saat Diam...',
      LocaleKeys.menuClearIdleLogo: 'Hapus Logo Saat Diam',
      LocaleKeys.menuIdleLogoPosition: 'Posisi Logo Saat Diam: %s',
      LocaleKeys.menuIdleLogoCenter: 'Tengah',
      LocaleKeys.menuIdleLogoTile: 'Ubin',
      LocaleKeys.menuIdleLogoStretch: 'Regangkan',
      LocaleKeys.menuIdleLogoFit: 'Sesuaikan',
      LocaleKeys.menuIdleLogoUpdated: 'Logo saat diam diperbarui.',
      LocaleKeys.menuIdleLogoInvalid:
          'Pilih file gambar PNG, JPEG, atau WebP yang tidak kosong.',
      LocaleKeys.menuIdleLogoTooLarge:
          'Ukuran gambar logo saat diam harus 16 MiB atau lebih kecil.',
      LocaleKeys.menuIdleLogoLoadFailed:
          'Gambar logo saat diam tidak dapat dimuat.',
      LocaleKeys.menuIdleLogoOperationFailed:
          'Tidak dapat memperbarui pengaturan logo saat diam: @error',
      LocaleKeys.menuMisc: 'Lainnya',
      LocaleKeys.menuStayOnTop: 'Selalu di atas',
      LocaleKeys.menuStayOnTopNever: 'Jangan pernah',
      LocaleKeys.menuStayOnTopWhenMediaOpen: 'Saat media terbuka',
      LocaleKeys.menuStayOnTopAlways: 'Selalu',
      LocaleKeys.menuStayOnTopWhilePlaying: 'Saat diputar',
      LocaleKeys.menuStayOnTopUpdateFailed:
          'Tidak dapat mengubah mode selalu di atas: @error',
      LocaleKeys.miscPresetManager: 'Pengelolaan Konfigurasi',
      LocaleKeys.miscPresetAdd: 'Tambah pengaturan saat ini',
      LocaleKeys.miscPresetDuplicate: 'Duplikat',
      LocaleKeys.miscPresetActivate: 'Aktifkan',
      LocaleKeys.miscPresetMoveUp: 'Pindah ke Atas',
      LocaleKeys.miscPresetMoveDown: 'Pindah ke Bawah',
      LocaleKeys.miscPresetRename: 'Ganti Nama',
      LocaleKeys.miscPresetDelete: 'Hapus',
      LocaleKeys.miscPresetUpdateCurrent: 'Perbarui dari pengaturan saat ini',
      LocaleKeys.miscPresetImport: 'Impor preset...',
      LocaleKeys.miscPresetExport: 'Ekspor preset terpilih...',
      LocaleKeys.miscPresetImportSuccess: 'Preset "@name" diimpor.',
      LocaleKeys.miscPresetExportSuccess: 'Preset diekspor ke @file.',
      LocaleKeys.miscPresetAutoRule: 'Aturan Otomatis...',
      LocaleKeys.miscPresetAutoRuleEnabled: 'Aturan otomatis dikonfigurasi',
      LocaleKeys.miscPresetNoRule: 'Tidak ada aturan otomatis',
      LocaleKeys.miscPresetNoPresets:
          'Belum ada preset. Tambahkan untuk menyimpan pengaturan saat ini.',
      LocaleKeys.miscPresetName: 'Nama preset',
      LocaleKeys.miscPresetDefaultName: 'Preset default',
      LocaleKeys.miscPresetNamePrompt: 'Masukkan nama untuk preset ini.',
      LocaleKeys.miscPresetNameInvalid:
          'Masukkan nama dengan panjang 1 hingga 64 karakter.',
      LocaleKeys.miscPresetRuleTitle: 'Aturan preset otomatis',
      LocaleKeys.miscPresetRuleHelp:
          'Semua kondisi yang diisi harus cocok. Jika beberapa aturan cocok, preset paling atas di daftar dipilih. Metadata album/FourCC dibaca dari file lokal memakai ffprobe; status daya dibaca dari sysfs Linux jika tersedia.',
      LocaleKeys.miscPresetFileNameContains: 'Nama file mengandung',
      LocaleKeys.miscPresetAlbumNameContains: 'Nama album mengandung',
      LocaleKeys.miscPresetPowerSource: 'Sumber daya',
      LocaleKeys.miscPresetAnyPowerSource: 'Bebas / tidak tersedia',
      LocaleKeys.miscPresetOnAcPower: 'Terhubung ke daya AC',
      LocaleKeys.miscPresetOnBattery: 'Menggunakan baterai',
      LocaleKeys.miscPresetFourCc: 'FourCC video (harus sama)',
      LocaleKeys.miscPresetDuration: 'Durasi (detik)',
      LocaleKeys.miscPresetMinDuration: 'Durasi minimum',
      LocaleKeys.miscPresetMaxDuration: 'Durasi maksimum',
      LocaleKeys.miscPresetVideoWidth: 'Lebar video (piksel)',
      LocaleKeys.miscPresetMinWidth: 'Lebar minimum',
      LocaleKeys.miscPresetMaxWidth: 'Lebar maksimum',
      LocaleKeys.miscPresetVideoHeight: 'Tinggi video (piksel)',
      LocaleKeys.miscPresetMinHeight: 'Tinggi minimum',
      LocaleKeys.miscPresetMaxHeight: 'Tinggi maksimum',
      LocaleKeys.miscPresetFps: 'Kecepatan frame (FPS)',
      LocaleKeys.miscPresetMinFps: 'FPS minimum',
      LocaleKeys.miscPresetMaxFps: 'FPS maksimum',
      LocaleKeys.miscPresetAspectRatio: 'Rasio aspek (lebar / tinggi)',
      LocaleKeys.miscPresetMinAspectRatio: 'Rasio minimum',
      LocaleKeys.miscPresetMaxAspectRatio: 'Rasio maksimum',
      LocaleKeys.miscPresetStorageCorrupt:
          'Penyimpanan preset tidak dapat dibaca: @error',
      LocaleKeys.miscPresetResetStorage: 'Atur ulang penyimpanan preset',
      LocaleKeys.miscPresetResetConfirm:
          'Daftar preset yang tidak dapat dibaca akan dihapus. Pengaturan pemutar saat ini tidak berubah.',
      LocaleKeys.miscPresetDeleteConfirm: 'Hapus preset "@name"?',
      LocaleKeys.miscPresetUpdateConfirm:
          'Ganti preset ini dengan pengaturan aplikasi saat ini?',
      LocaleKeys.miscPresetRuleInvalid:
          'Masukkan minimal satu kondisi yang valid. Nilai minimum tidak boleh melebihi maksimum.',
      LocaleKeys.miscPresetOperationFailed: 'Operasi preset gagal: @error',
      LocaleKeys.miscPresetActivated:
          '"@name" diaktifkan. Beberapa pengaturan mungkin memerlukan mulai ulang aplikasi.',
      LocaleKeys.miscPresetAutoActivated:
          'Preset otomatis "@name" cocok. Beberapa pengaturan mungkin memerlukan mulai ulang aplikasi.',
      LocaleKeys.miscPresetMetadataUnavailable:
          'Tidak dapat membaca metadata media lokal untuk preset otomatis: @error',
      LocaleKeys.miscPresetRestartNotice:
          'Pengaturan preset disimpan. Mulai ulang ReinPlayer agar semua pengaturan yang disimpan di controller diterapkan.',
      LocaleKeys.menuOpenFile: 'Buka File',
      LocaleKeys.menuOpenRemote: 'Buka Penyimpanan Jarak Jauh',
      LocaleKeys.menuLoadSubtitle: 'Muat Subtitle',
      LocaleKeys.menuReloadSubtitle: 'Muat Ulang Subtitle',
      LocaleKeys.menuOpenScreenCapture: 'Buka Tangkapan Layar',
      LocaleKeys.menuOpenLiveScreenCapture: 'Buka Tangkapan Layar Langsung...',
      LocaleKeys.menuConnect: 'Hubungkan',
      LocaleKeys.remoteConnectionName: 'Nama koneksi',
      LocaleKeys.remoteHostRootPath: 'Host / Jalur akar',
      LocaleKeys.remoteUsername: 'Nama pengguna',
      LocaleKeys.remotePassword: 'Kata sandi',
      LocaleKeys.remotePort: 'Port',
      LocaleKeys.remoteSsl: 'SSL',
      LocaleKeys.remotePassive: 'Pasif',
      LocaleKeys.remoteInvalidPort:
          'Masukkan port yang valid dari 1 sampai 65535.',
      LocaleKeys.remoteInvalidAddress:
          'Masukkan host dan jalur jarak jauh yang valid: @error',
      LocaleKeys.remoteCredentialStoreFailed:
          'Tidak dapat menyimpan kredensial jarak jauh: @error',
      LocaleKeys.remoteConnectionFailed:
          'Tidak dapat terhubung atau membaca folder akar jarak jauh: @error',
      LocaleKeys.remoteS3Bucket: 'Bucket S3',
      LocaleKeys.remoteS3Endpoint: 'Endpoint kompatibel S3 (opsional)',
      LocaleKeys.remoteS3Region: 'Wilayah',
      LocaleKeys.remoteS3AccessKey: 'ID access key',
      LocaleKeys.remoteS3SecretKey: 'Secret access key',
      LocaleKeys.remoteS3CredentialHint:
          'Kredensial disimpan di keyring Linux. Akses S3 menggunakan paket rclone.',
      LocaleKeys.remoteRcloneName: 'Nama remote rclone yang dikonfigurasi',
      LocaleKeys.remotePathPrefix: 'Prefiks jalur (opsional)',
      LocaleKeys.openUrlInvalid:
          'Masukkan URL dengan skema, misalnya https://.',
      LocaleKeys.openUrlInvalidHost: 'Host URL tidak valid.',
      LocaleKeys.openUrlRememberHistory: 'Simpan URL ke riwayat terbaru',
      LocaleKeys.openUrlStoreOnlyEntered:
          'Simpan hanya URL yang dimasukkan di sini (bukan dari daftar putar)',
      LocaleKeys.openUrlProcessSubtitles:
          'Proses subtitle (muat URL ini sebagai subtitle)',
      LocaleKeys.openUrlAutoPasteClipboard:
          'Tempel URL dari clipboard secara otomatis',
      LocaleKeys.openUrlRecent: 'URL Terbaru',
      LocaleKeys.openUrlDeleteSelected: 'Hapus URL yang dipilih',
      LocaleKeys.openUrlClearHistory: 'Hapus riwayat',
      LocaleKeys.openUrlFileList: 'Daftar URL File',
      LocaleKeys.openUrlRecentList: 'Daftar URL Terbaru',
      LocaleKeys.openUrlOpenFileLocation: 'Buka lokasi file',
      LocaleKeys.openUrlCouldNotOpenLocation:
          'Tidak dapat membuka lokasi file: @error',
      LocaleKeys.menuDefaultOpenAction: 'Aksi Buka Default',
      LocaleKeys.menuDefaultOpenFiles: 'File',
      LocaleKeys.menuDefaultOpenUrl: 'Buka URL',
      LocaleKeys.menuDefaultOpenFolder: 'Buka Folder',
      LocaleKeys.menuDefaultOpenNavigator: 'Buka Penjelajah File',
      LocaleKeys.menuOpenFileFilter: 'Filter Jenis File',
      LocaleKeys.openFilterSupported: 'Semua file yang didukung',
      LocaleKeys.openFilterVideo: 'File video',
      LocaleKeys.openFilterAudio: 'File audio',
      LocaleKeys.openFilterPlaylists: 'File daftar putar',
      LocaleKeys.openFilterAll: 'Semua file',
      LocaleKeys.openOptionSelected: 'dipilih',
      LocaleKeys.openFolderIncludeSubfolders: 'Sertakan subfolder',
      LocaleKeys.openFolderSelect: 'Pilih Folder',
      LocaleKeys.openFolderListFailed:
          'Tidak dapat menampilkan media di subfolder: @error',
      LocaleKeys.menuOpenVideoDevice: 'Buka Webcam/Perangkat Video',
      LocaleKeys.menuOpenAnalogTv: 'Buka TV Analog',
      LocaleKeys.menuOpenDigitalTv: 'Buka TV Digital (DVB)',
      LocaleKeys.menuOpenIptv: 'Buka IPTV',
      LocaleKeys.iptvTitle: 'Buka IPTV',
      LocaleKeys.iptvM3uUrl: 'URL playlist M3U/M3U8',
      LocaleKeys.iptvPlaylistFile: 'File playlist M3U/M3U8',
      LocaleKeys.iptvXtream: 'Xtream Codes',
      LocaleKeys.iptvServer: 'URL server',
      LocaleKeys.iptvUsername: 'Nama pengguna',
      LocaleKeys.iptvPassword: 'Kata sandi',
      LocaleKeys.iptvEpg: 'URL atau file EPG XMLTV (opsional)',
      LocaleKeys.iptvLoad: 'Muat kanal',
      LocaleKeys.iptvLoading: 'Memuat kanal dan panduan…',
      LocaleKeys.iptvNoChannels: 'Kanal IPTV tidak ditemukan.',
      LocaleKeys.iptvNow: 'Sekarang: @title',
      LocaleKeys.iptvNext: 'Berikutnya: @title',
      LocaleKeys.iptvSourceRequired: 'Masukkan atau pilih sumber IPTV.',
      LocaleKeys.iptvLoadFailed:
          'Tidak dapat memuat kanal IPTV. Periksa sumber lalu coba lagi.',
      LocaleKeys.iptvPlaybackFailed:
          'Tidak dapat memulai streaming IPTV. Periksa URL dan ketersediaan penyedia.',
      LocaleKeys.menuOpenDvd: 'Buka DVD',
      LocaleKeys.menuOpenBluRay: 'Buka Blu-ray',
      LocaleKeys.menuOpenDvdFiles: 'Buka file DVD (*.IFO)...',
      LocaleKeys.menuOpenBluRayFiles: 'Buka daftar putar Blu-ray (*.MPLS)...',
      LocaleKeys.menuOpenDiscFolder: 'Buka folder DVD/Blu-ray...',
      LocaleKeys.menuOpenDvdIso: 'Buka ISO DVD...',
      LocaleKeys.menuOpenBluRayIso: 'Buka ISO Blu-ray...',
      LocaleKeys.linuxMediaInputOnly: 'Sumber ini hanya tersedia di Linux.',
      LocaleKeys.linuxVideoDeviceNote:
          'Pilih perangkat V4L2. Pengguna harus memiliki izin untuk mengaksesnya.',
      LocaleKeys.linuxAnalogTunerNote:
          'Pilih TV tuner V4L2 yang terdeteksi. Atur frekuensi dan kontrolnya melalui Pengaturan Perangkat.',
      LocaleKeys.linuxNoVideoDevices: 'Perangkat /dev/video* tidak ditemukan.',
      LocaleKeys.linuxNoAnalogTuners:
          'Perangkat V4L2 yang melaporkan TV tuner tidak ditemukan.',
      LocaleKeys.linuxNoOpticalDevices:
          'Drive DVD atau Blu-ray tidak ditemukan.',
      LocaleKeys.linuxDeviceSettings: 'Pengaturan Perangkat',
      LocaleKeys.linuxDiscSettings: 'Pengaturan DVD/Blu-ray...',
      LocaleKeys.linuxDiscNavigation: 'Navigasi Disc...',
      LocaleKeys.linuxDiscNavigationUnavailable:
          'Navigasi disc hanya tersedia saat disc optik diputar dengan mpv.',
      LocaleKeys.linuxDiscNavigationFailed:
          'Tidak dapat mengirim perintah navigasi disc: @error',
      LocaleKeys.linuxDiscNavigationMenu: 'Menu disc',
      LocaleKeys.linuxDiscNavigationTitleMenu: 'Menu judul',
      LocaleKeys.linuxDiscNavigationPopup: 'Menu popup Blu-ray',
      LocaleKeys.linuxDiscNavigationPrevious: 'Kembali / lanjutkan pemutaran',
      LocaleKeys.linuxDiscNavigationSelect: 'Pilih',
      LocaleKeys.linuxDiscNavigationUp: 'Atas',
      LocaleKeys.linuxDiscNavigationDown: 'Bawah',
      LocaleKeys.linuxDiscNavigationLeft: 'Kiri',
      LocaleKeys.linuxDiscNavigationRight: 'Kanan',
      LocaleKeys.linuxDiscAudioLanguages: 'Bahasa audio pilihan',
      LocaleKeys.linuxDiscAudioLanguagesHelp:
          'Kode bahasa dipisahkan koma (contoh: eng,ind). Preferensi ini berlaku untuk pemutaran DVD/Blu-ray dengan mpv. Pemilihan bahasa subtitle menggunakan Pengaturan Subtitle yang sudah ada.',
      LocaleKeys.linuxDiscSubtitlesEnabled: 'Tampilkan subtitle disc',
      LocaleKeys.linuxDiscSubtitlesHelp:
          'Berlaku untuk pemutaran DVD/Blu-ray. Pengaturan lama mengikuti preferensi subtitle yang sudah ada.',
      LocaleKeys.linuxDiscBluRayMinimumTitleLength:
          'Durasi minimum playlist Blu-ray (detik)',
      LocaleKeys.linuxDiscBluRayMinimumTitleLengthHelp:
          'Hanya untuk mpv. Isi 0 agar pemilihan judul otomatis tidak berubah kecuali pemilihan judul utama diaktifkan. Nilai di atas 0 menyaring playlist relevan yang lebih pendek; jika tidak ada yang memenuhi, semua playlist relevan dipertimbangkan. Saat memilih otomatis, metadata judul utama libbluray diutamakan; jika tidak tersedia, playlist yang memenuhi syarat dengan durasi terpanjang digunakan. File MPLS yang dipilih manual selalu diputar langsung.',
      LocaleKeys.linuxDiscBluRayMinimumTitleLengthInvalid:
          'Masukkan bilangan bulat dari 0 hingga 3600 detik.',
      LocaleKeys.linuxDiscSelectMainBluRayPlaylist:
          'Pilih playlist utama Blu-ray langsung (mpv)',
      LocaleKeys.linuxDiscSelectMainBluRayPlaylistHelp:
          'Menggunakan metadata judul utama libbluray, lalu memakai playlist relevan terpanjang sebagai cadangan. Ini dapat melewati menu interaktif, tetapi tidak menjamin logo dilewati atau film utama selalu teridentifikasi. File MPLS yang dipilih manual tidak terpengaruh.',
      LocaleKeys.linuxDiscPromptForBluRayPlaylist:
          'Pilih playlist Blu-ray setiap membuka disc (mpv)',
      LocaleKeys.linuxDiscPromptForBluRayPlaylistHelp:
          'Menampilkan judul, durasi, bab, dan klip dari libbluray sebelum pemutaran disc otomatis. Membatalkan tidak mengubah pemutaran. MPLS yang dipilih manual tetap dibuka langsung.',
      LocaleKeys.linuxBluRayPlaylistNavigatorTitle: 'Pilih playlist Blu-ray',
      LocaleKeys.linuxBluRayPlaylistNavigatorItem: 'Playlist @id',
      LocaleKeys.linuxBluRayPlaylistNavigatorEmpty:
          'Playlist Blu-ray yang dapat diputar tidak ditemukan.',
      LocaleKeys.linuxBluRayPlaylistNavigatorFailed:
          'Tidak dapat menampilkan playlist Blu-ray: @error',
      LocaleKeys.linuxBluRayMainTitle: 'Judul utama libbluray',
      LocaleKeys.linuxDiscResumeBehavior: 'Perilaku melanjutkan pemutaran',
      LocaleKeys.linuxDiscResumeAutomatic: 'Lanjutkan otomatis',
      LocaleKeys.linuxDiscResumePrompt: 'Tanya sebelum melanjutkan',
      LocaleKeys.linuxDiscStartFromBeginning: 'Selalu mulai dari awal',
      LocaleKeys.linuxDiscResumePromptTitle: 'Lanjutkan DVD/Blu-ray?',
      LocaleKeys.linuxDiscResumePromptMessage:
          'Posisi pemutaran tersimpan tersedia untuk disc ini.',
      LocaleKeys.linuxDiscResumeNow: 'Lanjutkan',
      LocaleKeys.linuxDiscStartOver: 'Mulai dari awal',
      LocaleKeys.linuxDiscSettingsSaved: 'Pengaturan DVD/Blu-ray disimpan.',
      LocaleKeys.linuxDeviceDriver: 'Driver Linux: @driver',
      LocaleKeys.linuxNoAdjustableControls:
          'Perangkat ini tidak menyediakan kontrol integer yang dapat diubah.',
      LocaleKeys.linuxVideoFormats: 'Format tangkapan yang didukung',
      LocaleKeys.linuxNoVideoFormats:
          'Perangkat ini tidak menyediakan format video diskret.',
      LocaleKeys.linuxVideoFormatsUnavailable:
          'Tidak dapat membaca format video V4L2: @error',
      LocaleKeys.linuxSelectVideoFormat: 'Pilih format terlebih dahulu.',
      LocaleKeys.linuxApplyVideoFormat: 'Terapkan format',
      LocaleKeys.linuxVideoFormatApplied: 'Format video diterapkan: @mode',
      LocaleKeys.linuxVideoFormatSetFailed:
          'Tidak dapat menerapkan format video: @error',
      LocaleKeys.linuxPreviewAudio: 'Pratinjau audio',
      LocaleKeys.linuxEnableV4l2Timeshift: 'Aktifkan timeshift',
      LocaleKeys.linuxTimeshiftAudio: 'Sertakan audio dalam timeshift',
      LocaleKeys.linuxAudioCaptureSource: 'Sumber tangkapan audio',
      LocaleKeys.linuxNoAudioCaptureDevices:
          'Sumber tangkapan audio GStreamer tidak ditemukan.',
      LocaleKeys.linuxAudioCaptureUnavailable:
          'Tidak dapat mendeteksi sumber tangkapan audio: @error',
      LocaleKeys.linuxAudioCaptureRequiresGStreamer:
          'Pratinjau audio memerlukan backend GStreamer. Pilih GStreamer di Pengaturan Pemutaran.',
      LocaleKeys.linuxDeviceControlsUnavailable:
          'Tidak dapat membaca kontrol V4L2. Pastikan v4l-utils terpasang dan perangkat dapat diakses: @error',
      LocaleKeys.linuxControlSetFailed: 'Tidak dapat mengubah @control: @error',
      LocaleKeys.linuxTunerFrequency: 'Frekuensi tuner (MHz)',
      LocaleKeys.linuxSetTunerFrequency: 'Atur',
      LocaleKeys.linuxNoDvbFrontends:
          'Perangkat frontend DVB Linux tidak ditemukan.',
      LocaleKeys.linuxDvbDevice: 'Perangkat DVB',
      LocaleKeys.linuxDvbFrontend:
          'Adaptor @adapter / Frontend @frontend (@driver, @path)',
      LocaleKeys.linuxNoDvbScanTables:
          'Tabel frekuensi DVB tidak ditemukan. Pasang dvb-tools atau pilih file pemindaian.',
      LocaleKeys.linuxSelectDvbScanTable: 'Tabel pemindaian frekuensi',
      LocaleKeys.linuxChooseDvbScanTable: 'Pilih file pemindaian',
      LocaleKeys.linuxDvbScan: 'Pindai kanal',
      LocaleKeys.linuxDvbScanning: 'Memindai frekuensi DVB…',
      LocaleKeys.linuxDvbChannels: 'Kanal ditemukan',
      LocaleKeys.linuxDvbSavedScans: 'Hasil pemindaian tersimpan',
      LocaleKeys.linuxDvbNoChannels: 'Pemindaian tidak menemukan layanan.',
      LocaleKeys.linuxDvbScanFailed: 'Pemindaian DVB gagal: @error',
      LocaleKeys.linuxDvbScanHint:
          'Pilih tabel frekuensi wilayah/standar yang didukung tuner. Pemindaian DVB memerlukan akses perangkat.',
      LocaleKeys.linuxDvbTimeshiftFailed: 'Timeshift DVB gagal: @error',
      LocaleKeys.linuxDvbTimeshiftStarting:
          'Menyetel kanal dan menyiapkan buffer timeshift 2 GiB / 60 menit…',
      LocaleKeys.linuxDvbNoServiceId:
          'File kanal ini tidak berisi ID layanan yang diperlukan untuk pemutaran DVB.',
      LocaleKeys.linuxDvbProgramGuide: 'Panduan acara (EPG)',
      LocaleKeys.linuxDvbNoEpgEvents:
          'Informasi acara EIT belum diterima untuk layanan ini.',
      LocaleKeys.linuxDvbEpgWaiting:
          'Menunggu informasi acara EIT dari siaran…',
      LocaleKeys.linuxDvbContentCodes: 'Kode konten DVB',
      LocaleKeys.linuxDvbParentalRatings: 'Peringkat usia',
      LocaleKeys.linuxMediaInputFailed:
          'Tidak dapat membuka perangkat. Periksa dukungan backend, izin perangkat, dan pustaka media yang terpasang: @error',
      LocaleKeys.subtitleBackendRequired:
          'Pemuatan subtitle memerlukan backend pemutaran mpv.',
      LocaleKeys.subtitleLoadFailed: 'Tidak dapat memuat subtitle: @error',
      LocaleKeys.subtitleCombineSelectTwo:
          'Pilih setidaknya dua file subtitle SRT, WebVTT, ASS, atau SSA.',
      LocaleKeys.subtitleTrackBackendRequired:
          'Kontrol track subtitle tidak tersedia untuk backend pemutaran ini.',
      LocaleKeys.subtitleOperationFailed:
          'Tidak dapat memperbarui subtitle: @error',
      LocaleKeys.subtitleTrackChanged: 'Subtitle dipilih: @track',
      LocaleKeys.subtitleTrackFallback: 'Track subtitle %s',
      LocaleKeys.subtitleSyncUpdated: 'Jeda subtitle: @delay dtk',
      LocaleKeys.subtitleEditorTitle: 'Editor Subtitle',
      LocaleKeys.subtitleBrowserTitle: 'Penjelajah Subtitle',
      LocaleKeys.subtitleBrowserOpen: 'Buka file subtitle',
      LocaleKeys.subtitleBrowserSearch: 'Cari cue subtitle',
      LocaleKeys.subtitleBrowserHelp:
          'Pilih cue untuk memindahkan playback. Membuka file di sini tidak mengubah track subtitle aktif.',
      LocaleKeys.subtitleBrowserNoFile: 'Buka file subtitle untuk melihat cue.',
      LocaleKeys.subtitleEditorOpen: 'Buka subtitle',
      LocaleKeys.subtitleEditorAddCue: 'Tambah cue',
      LocaleKeys.subtitleEditorDeleteCue: 'Hapus cue',
      LocaleKeys.subtitleEditorShiftAll: 'Geser semua waktu cue',
      LocaleKeys.subtitleEditorShiftOffset: 'Offset (milidetik)',
      LocaleKeys.subtitleEditorShiftOffsetHelp:
          'Nilai positif menampilkan subtitle lebih lambat; nilai negatif lebih awal.',
      LocaleKeys.subtitleEditorShiftOffsetInvalid:
          'Masukkan bilangan bulat milidetik.',
      LocaleKeys.subtitleEditorShiftInvalid: 'Cue tidak dapat digeser: @error',
      LocaleKeys.subtitleEditorStart: 'Waktu mulai',
      LocaleKeys.subtitleEditorEnd: 'Waktu selesai',
      LocaleKeys.subtitleEditorText: 'Teks subtitle',
      LocaleKeys.subtitleEditorNoCues:
          'Belum ada cue subtitle. Buka file untuk memulai.',
      LocaleKeys.subtitleEditorDiscardChanges:
          'Buang perubahan subtitle yang belum disimpan?',
      LocaleKeys.subtitleEditorOpenFailed:
          'Tidak dapat membuka subtitle: @error',
      LocaleKeys.subtitleEditorSaveFailed:
          'Tidak dapat menyimpan subtitle: @error',
      LocaleKeys.subtitleEditorInvalidTime:
          'Masukkan waktu mulai dan selesai yang valid; waktu selesai tidak boleh mendahului waktu mulai.',
      LocaleKeys.subtitleEditorCueNumber: 'Cue @number',
      LocaleKeys.subtitleEditorSaveAs: 'Simpan sebagai',
      LocaleKeys.subtitleEditorSaved: 'Subtitle disimpan.',
      LocaleKeys.subtitleOnlineSearchTitle: 'Cari OpenSubtitles',
      LocaleKeys.subtitleOnlineQuery: 'Judul atau nama rilis',
      LocaleKeys.subtitleOnlineLanguage: 'Kode bahasa',
      LocaleKeys.subtitleOnlineLanguageHint: 'Kode tiga huruf, mis. eng',
      LocaleKeys.subtitleOnlineSearch: 'Cari',
      LocaleKeys.subtitleOnlineHashSearchHelp:
          'Cari file lokal saat ini berdasarkan hash. Hanya hash, ukuran, dan bahasa yang dipilih yang dikirim, bukan isi media.',
      LocaleKeys.subtitleOnlineNoResults: 'Subtitle tidak ditemukan.',
      LocaleKeys.subtitleOnlineDownload: 'Unduh dan muat',
      LocaleKeys.subtitleOnlineSettings: 'Pengaturan API',
      LocaleKeys.subtitleOnlineApiKey: 'Kunci API OpenSubtitles',
      LocaleKeys.subtitleOnlineUsername: 'Nama pengguna OpenSubtitles',
      LocaleKeys.subtitleOnlinePassword: 'Kata sandi OpenSubtitles',
      LocaleKeys.subtitleOnlineSettingsSaved:
          'Kredensial OpenSubtitles disimpan di keyring Linux.',
      LocaleKeys.subtitleOnlineFailed: 'Permintaan OpenSubtitles gagal: @error',
      LocaleKeys.subtitleOnlineManualSites: 'Situs subtitle manual',
      LocaleKeys.subtitleTranslationManualSites: 'Situs terjemahan manual',
      LocaleKeys.subtitleManualSitesNotice:
          'Tautan ini dibuka di browser. Rein Player tidak mencari, '
              'mengunggah, mengunduh, atau mengirim teks subtitle melalui '
              'situs tersebut.',
      LocaleKeys.subtitleManualOpenWebsite: 'Buka situs',
      LocaleKeys.subtitleManualOpenFailed: 'Tidak dapat membuka situs: @error',
      LocaleKeys.subtitleTranslationTitle: 'Terjemahkan file subtitle',
      LocaleKeys.subtitleTranslationProvider: 'Penyedia terjemahan',
      LocaleKeys.subtitleTranslationSource: 'Bahasa sumber',
      LocaleKeys.subtitleTranslationTarget: 'Bahasa tujuan',
      LocaleKeys.subtitleTranslationApiKey: 'Kunci/token API penyedia',
      LocaleKeys.subtitleTranslationEndpoint: 'Endpoint penyedia',
      LocaleKeys.subtitleTranslationModel: 'ID model LM Studio',
      LocaleKeys.subtitleTranslationRegion: 'Wilayah Microsoft Translator',
      LocaleKeys.subtitleTranslationFolderId: 'ID folder Yandex Cloud',
      LocaleKeys.subtitleTranslationTranslate: 'Terjemahkan file SRT/VTT',
      LocaleKeys.subtitleTranslationManualHelp:
          'Gunakan endpoint JSON /translate yang kompatibel dengan '
              'LibreTranslate. Endpoint eksternal harus memakai HTTPS; HTTP hanya '
              'diizinkan untuk localhost.',
      LocaleKeys.subtitleTranslationDeepLHelp:
          'Kosongkan endpoint agar API Free atau Pro dipilih dari kunci.',
      LocaleKeys.subtitleTranslationNaverUnavailable:
          'API Terjemahan Naver Papago dihentikan pada 29 Februari 2024 dan '
              'tidak tersedia.',
      LocaleKeys.subtitleTranslationFailed: 'Terjemahan subtitle gagal: @error',
      LocaleKeys.subtitleTranscriptionTitle: 'Buat subtitle dari audio',
      LocaleKeys.subtitleTranscriptionEngine: 'Mesin transkripsi',
      LocaleKeys.subtitleTranscriptionMedia: 'File audio atau video',
      LocaleKeys.subtitleTranscriptionAudio: 'Stream audio',
      LocaleKeys.subtitleTranscriptionAudioAutomatic:
          'Otomatis (file) / stream pertama (real-time)',
      LocaleKeys.subtitleTranscriptionAudioTrack: 'Track audio @number',
      LocaleKeys.subtitleTranscriptionInspectAudio: 'Periksa stream audio',
      LocaleKeys.subtitleTranscriptionWhisper: 'whisper.cpp',
      LocaleKeys.subtitleTranscriptionWhisperCpu: 'whisper.cpp (CPU)',
      LocaleKeys.subtitleTranscriptionWhisperBlas: 'whisper.cpp (BLAS)',
      LocaleKeys.subtitleTranscriptionWhisperVulkan: 'whisper.cpp (Vulkan)',
      LocaleKeys.subtitleTranscriptionWhisperCuda: 'whisper.cpp (CUDA)',
      LocaleKeys.subtitleTranscriptionCustom: 'CLI lokal kustom',
      LocaleKeys.subtitleTranscriptionOpenAi: 'OpenAI (jarak jauh)',
      LocaleKeys.subtitleTranscriptionExecutable:
          'Executable atau nama perintah',
      LocaleKeys.subtitleTranscriptionModel: 'Path file model',
      LocaleKeys.subtitleTranscriptionArguments: 'Argumen (satu per baris)',
      LocaleKeys.subtitleTranscriptionArgumentsHelp:
          'Gunakan {input}, {output} (awalan output; hasilkan {output}.srt), '
              '{model}, dan {language}; shell tidak digunakan.',
      LocaleKeys.subtitleTranscriptionLanguage:
          'Kode bahasa (auto atau ISO-639-1)',
      LocaleKeys.subtitleTranscriptionModelVariant: 'Model Whisper',
      LocaleKeys.subtitleTranscriptionModelHelp:
          'Pilih varian, lalu pilih file model ggml-*.bin yang cocok. Model '
              'tidak disertakan atau diunduh oleh aplikasi.',
      LocaleKeys.subtitleTranscriptionBackendHelp:
          'Setiap backend menyimpan path executable sendiri. Binary harus '
              'dibangun untuk backend yang dipilih; pilihan ini tidak '
              'memasang atau mengaktifkan dukungan CPU, BLAS, Vulkan, atau '
              'CUDA.',
      LocaleKeys.subtitleTranscriptionRealtimeHelp:
          'Mode real-time memproses ulang potongan 5 detik dari file media '
              'lokal yang sedang diputar dan menampilkan caption bertanda '
              'waktu pada semua backend. Mode ini memakai track audio pertama '
              'dan dapat menggunakan CPU/GPU secara intensif.',
      LocaleKeys.subtitleTranscriptionRealtimeStart: 'Mulai subtitle real-time',
      LocaleKeys.subtitleTranscriptionRealtimeStop: 'Hentikan dan finalisasi',
      LocaleKeys.subtitleTranscriptionRealtimeSave: 'Simpan SRT real-time',
      LocaleKeys.subtitleTranscriptionRealtimeRunning:
          'Mentranskripsikan pemutaran…',
      LocaleKeys.subtitleTranscriptionRealtimeLagging:
          'Transkripsi tertinggal dari pemutaran; mengejar…',
      LocaleKeys.subtitleTranscriptionRealtimeComplete:
          'Transkripsi real-time selesai.',
      LocaleKeys.subtitleTranscriptionApiKey: 'Kunci API OpenAI',
      LocaleKeys.subtitleTranscriptionRemoteConsent:
          'Saya setuju mengirim audio hasil ekstraksi ke OpenAI untuk '
              'ditranskripsikan.',
      LocaleKeys.subtitleTranscriptionGenerate: 'Buat SRT',
      LocaleKeys.subtitleTranscriptionSaved:
          'Subtitle hasil transkripsi disimpan sebagai file SRT.',
      LocaleKeys.subtitleTranscriptionFailed:
          'Transkripsi subtitle gagal: @error',
      LocaleKeys.subtitleTabLoading: 'Pemuatan',
      LocaleKeys.subtitleAutoLoadMode: 'Pencocokan subtitle otomatis',
      LocaleKeys.subtitleAutoLoadOff: 'Nonaktif',
      LocaleKeys.subtitleAutoLoadExact: 'Nama file video persis',
      LocaleKeys.subtitleAutoLoadFuzzy: 'Nama file serupa (default)',
      LocaleKeys.subtitleAutoLoadAll: 'Semua subtitle dalam folder',
      LocaleKeys.subtitlePreferredLanguages: 'Bahasa subtitle pilihan',
      LocaleKeys.subtitlePreferredLanguagesHint: 'mis. eng,en,ja',
      LocaleKeys.subtitlePreferredLanguagesHelp:
          'Kode bahasa dipisahkan koma dan dicoba berurutan. Kosongkan untuk pemilihan otomatis.',
      LocaleKeys.subtitleCodepage: 'Encoding subtitle eksternal',
      LocaleKeys.subtitleCodepageHelp:
          'Dipakai mpv saat membaca file subtitle eksternal. Auto mempertahankan deteksi backend.',
      LocaleKeys.subtitleClipboardCopied: 'Subtitle saat ini disalin.',
      LocaleKeys.subtitleClipboardNoText:
          'Tidak ada teks subtitle yang sedang terlihat.',
      LocaleKeys.subtitleClipboardBackendRequired:
          'Penyalinan teks subtitle tersedia dengan backend mpv.',
      LocaleKeys.subtitleSearchPaths: 'Folder subtitle tambahan',
      LocaleKeys.subtitleAddSearchPath: 'Tambah folder',
      LocaleKeys.subtitleRemoveSearchPath: 'Hapus folder',
      LocaleKeys.subtitleAutoReload: 'Muat ulang subtitle saat berubah',
      LocaleKeys.subtitleAutoReloadHelp:
          'Memantau file subtitle yang dimuat manual selama dipilih.',
      LocaleKeys.subtitleLoadingSave: 'Simpan',
      LocaleKeys.subtitleLoadingSaved: 'Preferensi pemuatan subtitle disimpan.',
      LocaleKeys.subtitleLoadingInvalidLanguages:
          'Daftar bahasa tidak valid: @error',
      LocaleKeys.subtitleLoadingApplyOnNextOpen:
          'Pencocokan dan folder pencarian berlaku saat media berikutnya dibuka. Pemantauan file berlaku sekarang.',
      LocaleKeys.subtitleLoadingBackendRequired:
          'Preferensi pemuatan ini saat ini hanya didukung oleh backend mpv.',
      LocaleKeys.subtitleResetToDefaults: 'Atur ulang gaya subtitle ke default',
      LocaleKeys.subtitleResetMsg: 'Gaya subtitle dikembalikan ke default',
      LocaleKeys.snackSubtitleCombined: 'File subtitle digabungkan dan dimuat.',
      LocaleKeys.snackNoSupportedFilesToOpen:
          'Tidak ada file media atau daftar putar yang didukung dipilih.',
      LocaleKeys.openPlaylistTooLarge:
          'Ukuran file daftar putar terlalu besar untuk dibuka.',
      LocaleKeys.openPlaylistReadFailed:
          'Tidak dapat membaca daftar putar @file: @error',
      LocaleKeys.menuOpenUrl: 'Buka URL',
      LocaleKeys.menuOpenFolder: 'Buka Folder',
      LocaleKeys.menuOpenClipboard: 'Buka File/URL dari Clipboard',
      LocaleKeys.menuShowBookmarkListInMenu:
          'Tampilkan daftar bookmark di menu ini',
      LocaleKeys.menuLoadExternalAudio: 'Muat Audio Eksternal',
      LocaleKeys.menuReopenCurrentItem: 'Buka Ulang Item Terakhir',
      LocaleKeys.keyboardHoldAlt: 'Tekan Alt + tombol',
      LocaleKeys.keyboardHoldCtrlAlt: 'Tekan Ctrl + Alt + tombol',
      LocaleKeys.keyboardHoldCtrlAltShift: 'Tekan Ctrl + Alt + Shift + tombol',
      LocaleKeys.kbdOpenFile: 'Buka File',
      LocaleKeys.kbdRemoveUnavailablePlaylistItems:
          'Hapus Item Lokal Playlist yang Tidak Tersedia',
      LocaleKeys.kbdAddCurrentItemToFavorites:
          'Tambahkan Item Saat Ini ke Favorit',
      LocaleKeys.kbdAddCurrentFolderToFavorites:
          'Tambahkan Folder Saat Ini ke Favorit',
      LocaleKeys.kbdDefaultOpenAction: 'Aksi Buka Default',
      LocaleKeys.kbdOpenVideoDevice: 'Buka Webcam/Perangkat Video',
      LocaleKeys.kbdOpenAnalogTv: 'Buka TV Analog',
      LocaleKeys.kbdOpenDigitalTv: 'Buka TV Digital (DVB)',
      LocaleKeys.kbdOpenDeviceSettings: 'Buka Pengaturan Perangkat',
      LocaleKeys.kbdOpenBluRay: 'Buka Blu-ray',
      LocaleKeys.kbdToggleVideoColorControls:
          'Nonaktifkan/Pulihkan Kontrol Warna',
      LocaleKeys.kbdDecreaseVideoBrightness: 'Kurangi Kecerahan 1%',
      LocaleKeys.kbdIncreaseVideoBrightness: 'Tambah Kecerahan 1%',
      LocaleKeys.kbdDecreaseVideoContrast: 'Kurangi Kontras 1%',
      LocaleKeys.kbdIncreaseVideoContrast: 'Tambah Kontras 1%',
      LocaleKeys.kbdDecreaseVideoSaturation: 'Kurangi Saturasi 1%',
      LocaleKeys.kbdIncreaseVideoSaturation: 'Tambah Saturasi 1%',
      LocaleKeys.kbdDecreaseVideoHue: 'Kurangi Rona 1%',
      LocaleKeys.kbdIncreaseVideoHue: 'Tambah Rona 1%',
      LocaleKeys.kbdCycleVideoBottomMargin: 'Ganti margin bawah video',
      LocaleKeys.kbdToggleVideoDeinterlace:
          'Aktifkan/nonaktifkan deinterlace video',
      LocaleKeys.kbdFrameSizeCyclePresets: 'Ganti preset ukuran bingkai',
      LocaleKeys.kbdFrameSizeZoomIn: 'Perbesar bingkai video',
      LocaleKeys.kbdFrameSizeZoomOut: 'Perkecil bingkai video',
      LocaleKeys.kbdFrameSizeStretchHorizontal:
          'Regangkan bingkai video secara horizontal',
      LocaleKeys.kbdFrameSizeCompressHorizontal:
          'Kompres bingkai video secara horizontal',
      LocaleKeys.kbdFrameSizeStretchVertical:
          'Regangkan bingkai video secara vertikal',
      LocaleKeys.kbdFrameSizeCompressVertical:
          'Kompres bingkai video secara vertikal',
      LocaleKeys.kbdFrameSizeMoveRight: 'Pindahkan bingkai video ke kanan',
      LocaleKeys.kbdFrameSizeMoveLeft: 'Pindahkan bingkai video ke kiri',
      LocaleKeys.kbdFrameSizeMoveUp: 'Pindahkan bingkai video ke atas',
      LocaleKeys.kbdFrameSizeMoveDown: 'Pindahkan bingkai video ke bawah',
      LocaleKeys.kbdFrameSizeActualPosition: 'Atur ulang posisi bingkai video',
      LocaleKeys.kbdOpenUrl: 'Buka URL',
      LocaleKeys.kbdOpenFolder: 'Buka Folder',
      LocaleKeys.kbdOpenRemote: 'Buka Penyimpanan Jarak Jauh',
      LocaleKeys.kbdOpenClipboard: 'Buka File/URL dari Clipboard',
      LocaleKeys.kbdReopenCurrentItem: 'Buka Ulang Item Saat Ini/Terakhir',
      LocaleKeys.kbdLoadSubtitle: 'Muat Subtitle',
      LocaleKeys.kbdCycleSubtitleTrack: 'Ganti Track Subtitle',
      LocaleKeys.kbdReloadSubtitle: 'Muat Ulang Subtitle',
      LocaleKeys.kbdToggleSubtitleBold: 'Ubah Ketebalan Subtitle',
      LocaleKeys.kbdIncreaseSubtitleSize: 'Perbesar Ukuran Subtitle',
      LocaleKeys.kbdDecreaseSubtitleSize: 'Perkecil Ukuran Subtitle',
      LocaleKeys.kbdOpenScreenCapture: 'Buka Tangkapan Layar',
      LocaleKeys.kbdBrowserWindow: 'Jendela Browser',
      LocaleKeys.kbdOpenControlPanel: 'Buka Panel Kontrol',
      LocaleKeys.kbdOpenPreferences: 'Buka Preferensi',
      LocaleKeys.kbdToggleAudioEqualizer:
          'Aktifkan/nonaktifkan equalizer audio',
      LocaleKeys.kbdIncreaseSystemVolume: 'Naikkan volume sistem',
      LocaleKeys.kbdOpenMenuNavigator: 'Buka Navigator Menu',
      LocaleKeys.kbdOpenSubtitleNavigator: 'Buka Navigator Subtitle',
      LocaleKeys.kbdScreenCaptureSettings: 'Pengaturan Tangkapan Layar',
      LocaleKeys.kbdSelectCaptureArea1: 'Atur Area Tangkapan 1',
      LocaleKeys.kbdSelectCaptureArea2: 'Atur Area Tangkapan 2',
      LocaleKeys.kbdCapturePipArea1: 'Atur Area Tangkapan 1 sebagai Utama PIP',
      LocaleKeys.kbdCapturePipArea2: 'Atur Area Tangkapan 2 sebagai Utama PIP',
      LocaleKeys.snackSubtitleReloadUnavailable:
          'Tidak ada file subtitle yang dapat dimuat ulang.',
      LocaleKeys.menuAlbumFavorites: 'Album/Favorit',
      LocaleKeys.menuAddCurrentItemToFavorites:
          'Tambahkan Item Saat Ini ke Favorit',
      LocaleKeys.menuAddCurrentFolderToFavorites:
          'Tambahkan Folder Saat Ini ke Favorit',
      LocaleKeys.menuEditFavorites: 'Edit Favorit',
      LocaleKeys.favoriteEditorTitle: 'Editor Favorit',
      LocaleKeys.favoriteEditorEmpty: 'Belum ada favorit yang disimpan.',
      LocaleKeys.favoriteTitle: 'Judul',
      LocaleKeys.favoritePath: 'Jalur',
      LocaleKeys.favoriteAddFiles: 'Tambahkan file...',
      LocaleKeys.favoriteAddFolder: 'Tambahkan folder...',
      LocaleKeys.favoriteAddUrl: 'Tambahkan URL...',
      LocaleKeys.favoriteEdit: 'Edit...',
      LocaleKeys.favoriteMoveUp: 'Naik',
      LocaleKeys.favoriteMoveDown: 'Turun',
      LocaleKeys.favoriteAddToPlaylist: 'Tambahkan ke daftar putar',
      LocaleKeys.favoritePlay: 'Putar',
      LocaleKeys.favoriteRename: 'Ubah Nama Favorit',
      LocaleKeys.favoriteName: 'Nama',
      LocaleKeys.favoriteNameRequired: 'Nama favorit tidak boleh kosong.',
      LocaleKeys.favoriteInvalidUrl: 'Masukkan URL valid dengan skema.',
      LocaleKeys.favoriteAlreadyExists: 'Favorit ini sudah ada dalam daftar.',
      LocaleKeys.favoriteActionFailed: 'Aksi favorit gagal: @error',
      LocaleKeys.menuTools: 'Alat',
      LocaleKeys.menuBrowserWindow: 'Jendela Browser',
      LocaleKeys.menuCaptureFullScreen: 'Tangkap Layar Penuh',
      LocaleKeys.menuCaptureArea1: 'Tangkap Area 1',
      LocaleKeys.menuCaptureArea2: 'Tangkap Area 2',
      LocaleKeys.menuSelectCaptureArea1: 'Atur Area Tangkapan 1...',
      LocaleKeys.menuSelectCaptureArea2: 'Atur Area Tangkapan 2...',
      LocaleKeys.menuCapturePip: 'Tangkap Layar PIP',
      LocaleKeys.menuOpenLivePipCapture: 'Buka Tangkapan PIP Langsung...',
      LocaleKeys.menuCapturePipArea1: 'PIP Layar Utama: Area Tangkapan 1',
      LocaleKeys.menuCapturePipArea2: 'PIP Layar Utama: Area Tangkapan 2',
      LocaleKeys.menuScreenCaptureSettings: 'Pengaturan Tangkapan Layar',
      LocaleKeys.browserWindowTitle: 'Buka Jendela Browser',
      LocaleKeys.browserAddress: 'Alamat web',
      LocaleKeys.browserInvalidAddress:
          'Masukkan alamat HTTP atau HTTPS yang valid.',
      LocaleKeys.browserCancel: 'Batal',
      LocaleKeys.browserOpen: 'Buka',
      LocaleKeys.browserOpenFailed:
          'Tidak dapat membuka alamat browser: @error',
      LocaleKeys.captureSelectOnScreen: 'Pilih dari layar',
      LocaleKeys.captureUsePip: 'Gunakan komposisi PIP',
      LocaleKeys.captureSettingsSaved: 'Pengaturan tangkapan layar disimpan.',
      LocaleKeys.captureSettingsSave: 'Simpan',
      LocaleKeys.captureAreaDisableValidation:
          'Atur lebar dan tinggi ke 0 untuk menonaktifkan area.',
      LocaleKeys.captureAreaNumberValidation: 'Masukkan angka nol atau lebih',
      LocaleKeys.captureOutputFolder:
          'Folder keluaran (kosongkan untuk ~/Pictures/ReinPlayer)',
      LocaleKeys.captureOutputFolderHint: 'Folder Pictures bawaan',
      LocaleKeys.captureChooseOutputFolder: 'Pilih folder keluaran',
      LocaleKeys.captureAreaCoordinatesHelp:
          'Area memakai koordinat piksel desktop: X, Y, lebar, dan tinggi. Atur lebar dan tinggi ke 0 untuk menonaktifkan area.',
      LocaleKeys.captureLiveSettingsTitle: 'Tangkapan desktop langsung (Linux)',
      LocaleKeys.captureLiveFrameRate: 'Laju bingkai maksimum',
      LocaleKeys.captureLiveSmoothingEnabled: 'Penghalusan Gaussian GStreamer',
      LocaleKeys.captureLiveIncludeCursor:
          'Sertakan kursor mouse pada tangkapan langsung',
      LocaleKeys.captureLiveSplitEnabled:
          'Bagi tangkapan langsung menjadi dua bingkai (siaran)',
      LocaleKeys.captureLiveSettingsHelp:
          'Opsi ini hanya berlaku untuk Tangkapan Layar Langsung, bukan tangkapan gambar diam. Penghalusan dapat meningkatkan penggunaan CPU.',
      LocaleKeys.capturePipPrimaryScreen: 'Layar utama',
      LocaleKeys.capturePipPrimaryAreaSelected:
          'Area utama PIP diatur ke Area Tangkapan @area.',
      LocaleKeys.capturePipWindowSize: 'Ukuran jendela PIP',
      LocaleKeys.capturePipHorizontalPosition: 'Posisi horizontal PIP',
      LocaleKeys.capturePipVerticalPosition: 'Posisi vertikal PIP',
      LocaleKeys.captureLivePipHelp:
          'PIP langsung merekam satu monitor. Kedua area tersimpan harus berada di monitor tersebut.',
      LocaleKeys.captureSelectionTitle: 'Pilih area layar',
      LocaleKeys.captureSelectionInstructions:
          'Seret pada tangkapan layar untuk menentukan area.',
      LocaleKeys.captureSelectionLoadFailed:
          'Tidak dapat memuat tangkapan layar: @error',
      LocaleKeys.captureUseSelection: 'Gunakan Pilihan',
      LocaleKeys.captureAreaSaved:
          'Area tangkapan @area disimpan (@width × @height px).',
      LocaleKeys.capturePipDisabled:
          'Aktifkan komposisi PIP di Pengaturan Tangkapan Layar.',
      LocaleKeys.capturePipConfigureAreas:
          'Atur kedua area tangkapan sebelum memulai tangkapan PIP.',
      LocaleKeys.capturePipSaved: 'Tangkapan PIP disimpan ke @path',
      LocaleKeys.capturePipFailed: 'Tangkapan layar PIP gagal: @error',
      LocaleKeys.captureAreaSelectionFailed:
          'Tidak dapat memilih area tangkapan: @error',
      LocaleKeys.captureAreaSelectionUnsupported:
          'Pemilihan area layar hanya tersedia di Linux.',
      LocaleKeys.capturePipUnsupported:
          'Tangkapan layar PIP hanya tersedia di Linux.',
      LocaleKeys.menuCaptureVideoFrame: 'Ambil Bingkai Video',
      LocaleKeys.menuCopyVideoFrameToClipboard:
          'Salin Bingkai Video ke Clipboard',
      LocaleKeys.menuVideoFrameImageFormat: 'Format Gambar Bingkai Video',
      LocaleKeys.videoFrameImageFormatPng: 'PNG',
      LocaleKeys.videoFrameImageFormatJpeg: 'JPEG (kualitas 100)',
      LocaleKeys.videoFrameImageFormatBmp: 'BMP',
      LocaleKeys.videoFrameImageFormatWebp: 'WebP (FFmpeg)',
      LocaleKeys.videoFrameImageFormatSaveFailed:
          'Gagal menyimpan pengaturan format tangkapan: @error',
      LocaleKeys.menuCaptureVideoFrameSequence: 'Ambil @count Bingkai Video',
      LocaleKeys.menuVideoFrameSequenceSettings: 'Pengaturan Urutan Bingkai...',
      LocaleKeys.menuCreateVideoThumbnailSheet: 'Buat Lembar Thumbnail Video',
      LocaleKeys.menuStartStreamRecording: 'Mulai Rekam Stream (mpv)',
      LocaleKeys.menuStopStreamRecording: 'Hentikan Perekaman Stream',
      LocaleKeys.videoFrameSaved: 'Bingkai video disimpan ke @path',
      LocaleKeys.videoFrameCaptureFailed:
          'Tidak dapat mengambil bingkai video: @error',
      LocaleKeys.videoFrameCopiedToClipboard:
          'Bingkai video disalin ke clipboard',
      LocaleKeys.videoFrameClipboardFailed:
          'Tidak dapat menyalin bingkai video ke clipboard: @error',
      LocaleKeys.videoFrameClipboardCleanupFailed:
          'Tidak dapat menghapus tangkapan bingkai sementara: @error',
      LocaleKeys.videoFrameSequenceSaved:
          'Menyimpan @count bingkai video di @path',
      LocaleKeys.videoFrameSequenceFailed:
          'Tidak dapat mengambil urutan bingkai video: @error',
      LocaleKeys.videoFrameSequenceNeedsPlayback:
          'Mulai pemutaran video sebelum mengambil urutan bingkai.',
      LocaleKeys.videoFrameSequenceSettingsTitle:
          'Pengaturan Urutan Bingkai Video',
      LocaleKeys.videoFrameSequenceCount: 'Jumlah bingkai',
      LocaleKeys.videoFrameSequenceInterval: 'Jeda pengambilan',
      LocaleKeys.videoFrameSequenceIntervalMode: 'Satuan jeda',
      LocaleKeys.videoFrameSequenceIntervalMilliseconds: 'Milidetik',
      LocaleKeys.videoFrameSequenceIntervalFrames: 'Bingkai video (mpv)',
      LocaleKeys.videoFrameSequenceFrameModeMpvOnly:
          'Jeda berdasarkan jumlah bingkai memerlukan backend mpv.',
      LocaleKeys.videoFrameSequenceFilenameConflict:
          'Pola nama menghasilkan nama tangkapan yang sama atau sudah ada. Sertakan {index} atau pilih pola lain.',
      LocaleKeys.videoFrameSequenceFilenameTemplate: 'Pola nama berkas',
      LocaleKeys.videoFrameSequenceFilenameTemplateHelp:
          'Token: {date}, {time}, {media}, {index}. Ekstensi gambar ditambahkan otomatis.',
      LocaleKeys.videoFrameSequenceFilenameTemplateValidation:
          'Gunakan maksimal 120 karakter dan hanya token nama berkas yang didukung.',
      LocaleKeys.videoFrameSequenceCountValidation:
          'Masukkan bilangan bulat dari 1 sampai 30.',
      LocaleKeys.videoFrameSequenceIntervalValidation:
          'Masukkan bilangan bulat dari 100 sampai 5000 ms.',
      LocaleKeys.videoFrameSequenceFrameIntervalValidation:
          'Masukkan bilangan bulat dari 1 sampai 300 bingkai.',
      LocaleKeys.videoFrameSequenceSettingsSaved:
          'Pengaturan urutan bingkai disimpan.',
      LocaleKeys.videoFrameSequenceSettingsFailed:
          'Gagal menyimpan pengaturan urutan bingkai: @error',
      LocaleKeys.videoThumbnailSheetSaved:
          'Lembar thumbnail video disimpan ke @path',
      LocaleKeys.videoThumbnailSheetFailed:
          'Tidak dapat membuat lembar thumbnail video: @error',
      LocaleKeys.menuVideoThumbnailSettings: 'Pengaturan Lembar Thumbnail...',
      LocaleKeys.videoThumbnailSettingsTitle:
          'Pengaturan Lembar Thumbnail Video',
      LocaleKeys.videoThumbnailSheetWidth: 'Lebar keluaran (320-4096 px)',
      LocaleKeys.videoThumbnailSheetColumns: 'Kolom (1–6)',
      LocaleKeys.videoThumbnailSheetMargin: 'Margin (0-64 px)',
      LocaleKeys.videoThumbnailSheetShowTimestamps: 'Tampilkan waktu bingkai',
      LocaleKeys.videoThumbnailSheetShowMediaName: 'Tampilkan nama file media',
      LocaleKeys.videoThumbnailSheetLabelFontSize:
          'Ukuran font label (8-32 px)',
      LocaleKeys.videoThumbnailSheetBoldLabels: 'Gunakan label tebal',
      LocaleKeys.videoThumbnailSheetShowPlayerMark:
          'Tampilkan tanda Rein Player',
      LocaleKeys.videoThumbnailSettingsValidation:
          'Masukkan tata letak yang valid; lebar setiap bingkai minimal 80 px.',
      LocaleKeys.videoThumbnailSettingsSaved:
          'Pengaturan lembar thumbnail disimpan.',
      LocaleKeys.videoThumbnailSettingsFailed:
          'Gagal menyimpan pengaturan lembar thumbnail: @error',
      LocaleKeys.videoThumbnailRestoreFailed:
          'Tidak dapat memulihkan pemutaran setelah mengambil thumbnail: @error',
      LocaleKeys.videoRecordingUnsupported:
          'Sumber media ini tidak dapat direkam oleh backend yang dipilih.',
      LocaleKeys.videoRecordingNoMedia: 'Buka media sebelum mulai merekam.',
      LocaleKeys.videoRecordingStarted: 'Perekaman stream dimulai: @path',
      LocaleKeys.videoRecordingStopped: 'Rekaman disimpan ke @path',
      LocaleKeys.videoRecordingStoppedSegments:
          '@count segmen rekaman disimpan di @path',
      LocaleKeys.videoRecordingCaution:
          'Hindari mencari posisi atau mengganti stream selama perekaman.',
      LocaleKeys.videoRecordingSourceCaution:
          'Perekaman sumber FFmpeg membuka ulang input (berkas lokal dimulai dari posisi saat ini); efek, subtitle, dan overlay player tidak disertakan.',
      LocaleKeys.videoRecordingAudioOnlyCaution:
          'FFmpeg membuka ulang sumber dan menyalin audionya saja; berkas lokal dimulai dari posisi saat ini. Video, filter, subtitle, dan overlay tidak disertakan.',
      LocaleKeys.videoRecordingNotStarted: 'Tidak ada perekaman stream aktif.',
      LocaleKeys.videoRecordingStartFailed:
          'Gagal memulai perekaman stream: @error',
      LocaleKeys.videoRecordingStopFailed:
          'Gagal menyelesaikan perekaman stream: @error',
      LocaleKeys.menuVideoRecordingCodec: 'Codec video rekaman FFmpeg',
      LocaleKeys.menuVideoRecordingCodecCopy:
          'Salin sumber (tanpa enkode ulang)',
      LocaleKeys.menuVideoRecordingCodecMpeg4: 'MPEG-4 Part 2 (2000 kb/s)',
      LocaleKeys.menuVideoRecordingCodecH264: 'H.264 / AVC (x264, CRF 23)',
      LocaleKeys.menuVideoRecordingAudioOnly:
          'Rekam audio saja (sumber FFmpeg)',
      LocaleKeys.menuStartAudioOnlyRecording: 'Mulai rekam audio saja',
      LocaleKeys.menuVideoRecordingSegments: 'Pisahkan rekaman',
      LocaleKeys.menuVideoRecordingSegmentsOff: 'Mati (satu file Matroska)',
      LocaleKeys.menuVideoRecordingSegmentsHour: 'Setiap 60 menit',
      LocaleKeys.menuClosePlayback: 'Tutup Pemutaran',
      LocaleKeys.menuFullscreenKeepAspect: 'Layar Penuh (Pertahankan Rasio)',
      LocaleKeys.menuFullscreenStretch: 'Layar Penuh (Regangkan)',
      LocaleKeys.menuWindowSizeMinimum: 'Ukuran minimum',
      LocaleKeys.menuWindowSizeVideoScale: '@scale× ukuran keluaran video',
      LocaleKeys.menuWindowSizeDesktopPercent: '@percent% ukuran desktop',
      LocaleKeys.menuWindowSizeMaximum: 'Ukuran maksimum',
      LocaleKeys.menuWindowSizeFitVideo: 'Sesuaikan dengan rasio video',
      LocaleKeys.menuWindowSizeCustom: 'Ukuran kustom...',
      LocaleKeys.menuWindowSizeControl: 'Pengaturan Ukuran Jendela...',
      LocaleKeys.menuWindowSizeIncrease: 'Perbesar Jendela',
      LocaleKeys.menuWindowSizeDecrease: 'Perkecil Jendela',
      LocaleKeys.menuWindowSizeMove: 'Pindahkan Jendela',
      LocaleKeys.menuWindowSizeMoveLeft: 'Pindahkan ke Kiri',
      LocaleKeys.menuWindowSizeMoveRight: 'Pindahkan ke Kanan',
      LocaleKeys.menuWindowSizeMoveUp: 'Pindahkan ke Atas',
      LocaleKeys.menuWindowSizeMoveDown: 'Pindahkan ke Bawah',
      LocaleKeys.menuWindowSizeCenter: 'Tempatkan di Tengah Layar',
      LocaleKeys.menuWindowSizeTopLeft: 'Tempatkan di Sudut Kiri Atas',
      LocaleKeys.menuWindowSizeTopRight: 'Tempatkan di Sudut Kanan Atas',
      LocaleKeys.menuWindowSizeBottomLeft: 'Tempatkan di Sudut Kiri Bawah',
      LocaleKeys.menuWindowSizeBottomRight: 'Tempatkan di Sudut Kanan Bawah',
      LocaleKeys.windowSizePresetSlot: 'Prasetel ukuran desktop @number',
      LocaleKeys.windowSizeControlDescription:
          'Pilih empat persentase area kerja layar saat ini untuk menu Ukuran Jendela.',
      LocaleKeys.windowSizeReset: 'Default',
      LocaleKeys.windowSizeApply: 'Terapkan',
      LocaleKeys.windowSizeWidth: 'Lebar',
      LocaleKeys.windowSizeHeight: 'Tinggi',
      LocaleKeys.windowSizeInvalid:
          'Masukkan ukuran atau persentase valid dalam rentang yang didukung.',
      LocaleKeys.windowSizeVideoRequired:
          'Buka video dengan dimensi yang diketahui untuk memakai ukuran ini.',
      LocaleKeys.windowSizeOperationFailed:
          'Ukuran atau posisi jendela gagal diubah: @error',
      LocaleKeys.windowSizeSaveFailed:
          'Pengaturan Ukuran Jendela gagal disimpan: @error',
      LocaleKeys.kbdFullscreenStretch: 'Layar Penuh (Regangkan)',
      LocaleKeys.fullscreenStretchUnavailableWithExternalSink:
          'Layar penuh regang tidak tersedia dengan keluaran video eksternal.',
      LocaleKeys.menuPlayback: 'Pemutaran',
      LocaleKeys.menuControlPanel: 'Panel Kontrol',
      LocaleKeys.menuEnableCustomMpvVideoFilter:
          'Aktifkan filter video mpv kustom',
      LocaleKeys.menuDisableCustomMpvVideoFilter:
          'Nonaktifkan filter video mpv kustom',
      LocaleKeys.menuEnableCustomMpvAudioFilter:
          'Aktifkan filter audio mpv kustom',
      LocaleKeys.menuDisableCustomMpvAudioFilter:
          'Nonaktifkan filter audio mpv kustom',
      LocaleKeys.menuAudio: 'Audio',
      LocaleKeys.controlPanelVolume: 'Volume',
      LocaleKeys.controlPanelSystemVolume: 'Volume sistem',
      LocaleKeys.controlPanelUseEqualizer: 'Gunakan equalizer',
      LocaleKeys.controlPanelEqualizerPreset: 'Prasetel equalizer',
      LocaleKeys.controlPanelAudioOutput: 'Perangkat keluaran audio',
      LocaleKeys.controlPanelDefaultAudioOutput: 'Keluaran sistem default',
      LocaleKeys.controlPanelAudioOutputNextMedia:
          'Perubahan GStreamer dan VLC berlaku saat media berikutnya dibuka.',
      LocaleKeys.controlPanelUnavailableAudioOutput: 'Perangkat tidak tersedia',
      LocaleKeys.controlPanelSystemVolumeUnavailable:
          'Volume sistem memerlukan pactl dan server yang kompatibel dengan PulseAudio.',
      LocaleKeys.kbdSystemVolumeLinuxOnly:
          'Pintasan volume sistem hanya tersedia di Linux.',
      LocaleKeys.controlPanelRefreshAudioOutputs: 'Muat ulang perangkat audio',
      LocaleKeys.controlPanelBrightness: 'Kecerahan',
      LocaleKeys.controlPanelContrast: 'Kontras',
      LocaleKeys.controlPanelSaturation: 'Saturasi',
      LocaleKeys.controlPanelHue: 'Rona',
      LocaleKeys.controlPanelReset: 'Atur Ulang',
      LocaleKeys.controlPanelPlaybackSpeed: 'Kecepatan pemutaran',
      LocaleKeys.controlPanelMoveSubtitleUp: 'Geser subtitle ke atas',
      LocaleKeys.controlPanelMoveSubtitleDown: 'Geser subtitle ke bawah',
      LocaleKeys.controlPanelMoveSubtitleLeft: 'Geser subtitle ke kiri',
      LocaleKeys.controlPanelMoveSubtitleRight: 'Geser subtitle ke kanan',
      LocaleKeys.playbackRepeatMode: 'Ulangi Pemutaran',
      LocaleKeys.playbackRepeatOff: 'Nonaktif',
      LocaleKeys.playbackRepeatPlaylist: 'Ulangi Daftar Putar',
      LocaleKeys.playbackRepeatCurrentItem: 'Ulangi Item Saat Ini',
      LocaleKeys.playbackShuffleMode: 'Mode Pemutaran Acak',
      LocaleKeys.playlistRename: 'Ganti nama',
      LocaleKeys.playlistRenameTitle: 'Ganti nama daftar putar',
      LocaleKeys.playlistSort: 'Urutkan daftar putar',
      LocaleKeys.playlistSortName: 'Nama',
      LocaleKeys.playlistSortExtension: 'Ekstensi',
      LocaleKeys.playlistSortDuration: 'Durasi',
      LocaleKeys.playlistSortSize: 'Ukuran file',
      LocaleKeys.playlistSortModified: 'Tanggal diubah',
      LocaleKeys.playlistSortRandom: 'Acak',
      LocaleKeys.playlistSortAscending: 'Urutkan daftar putar: menaik',
      LocaleKeys.playlistSortDescending: 'Urutkan daftar putar: menurun',
      LocaleKeys.playlistSortByName: 'Urutkan daftar putar berdasarkan nama',
      LocaleKeys.playlistSortByExtension:
          'Urutkan daftar putar berdasarkan ekstensi',
      LocaleKeys.playlistSortBySize:
          'Urutkan daftar putar berdasarkan ukuran file',
      LocaleKeys.playlistSortByDuration:
          'Urutkan daftar putar berdasarkan durasi',
      LocaleKeys.playlistSortByModifiedDate:
          'Urutkan daftar putar berdasarkan tanggal diubah',
      LocaleKeys.playlistSortRandomly: 'Acak urutan daftar putar',
      LocaleKeys.playlistSearch: 'Cari daftar putar',
      LocaleKeys.playlistSearchHint: 'Cari nama dan lokasi',
      LocaleKeys.playlistSelectionMode: 'Pilih item daftar putar',
      LocaleKeys.playlistSelectedCount: 'Dipilih: @count',
      LocaleKeys.playlistSelectAllVisible: 'Pilih semua item yang terlihat',
      LocaleKeys.playlistInvertVisibleSelection: 'Balik pilihan yang terlihat',
      LocaleKeys.playlistRemoveDuplicates:
          'Hapus entri duplikat dari daftar saat ini',
      LocaleKeys.playlistRemoveMissingLocalItems:
          'Hapus item lokal yang tidak tersedia dari daftar saat ini',
      LocaleKeys.playlistMoreRemoveActions: 'Aksi penghapusan lainnya',
      LocaleKeys.playlistRemoveAll: 'Hapus semua dari daftar saat ini',
      LocaleKeys.playlistRemoveAllConfirmTitle: 'Hapus semua item?',
      LocaleKeys.playlistRemoveAllConfirmMessage:
          'Item hanya dihapus dari tampilan saat ini. Berkas dan sumber album atau playlist tersimpan tidak diubah.',
      LocaleKeys.playlistRemoveSelected: 'Hapus pilihan dari daftar saat ini',
      LocaleKeys.playlistRemoveUnselected:
          'Hapus item yang tidak dipilih dari daftar saat ini',
      LocaleKeys.playlistAddFiles: 'Tambah berkas ke daftar putar',
      LocaleKeys.playlistAddFolder: 'Tambah folder ke daftar putar',
      LocaleKeys.playlistMoveUp: 'Pindahkan pilihan ke atas',
      LocaleKeys.playlistMoveDown: 'Pindahkan pilihan ke bawah',
      LocaleKeys.playlistCopyLocations: 'Salin lokasi pilihan',
      LocaleKeys.playlistCopiedLocations: 'Lokasi pilihan disalin',
      LocaleKeys.playbackSettingsTitle: 'Pengaturan Pemutaran',
      LocaleKeys.playbackSkipIntroSeconds: 'Lewati intro (0–3600 detik)',
      LocaleKeys.playbackSkipOutroSeconds: 'Lewati outro (0–3600 detik)',
      LocaleKeys.playbackHideMouseCursor: 'Sembunyikan kursor saat memutar',
      LocaleKeys.playbackSeekThumbnailPreview:
          'Tampilkan pratinjau gambar saat mencari',
      LocaleKeys.playbackSeekTimeTooltip:
          'Tampilkan waktu pada pratinjau pencarian',
      LocaleKeys.playbackPauseWhenSeekingWithMouse:
          'Jeda saat mencari dengan tetikus',
      LocaleKeys.playbackSeamless: 'Pemutaran tanpa jeda (mpv/GStreamer)',
      LocaleKeys.playbackSeamlessHelp:
          'Upaya terbaik di mpv dan GStreamer jika item selanjutnya tersedia; VLC dan sumber yang tidak didukung memakai transisi normal.',
      LocaleKeys.playbackSeamlessPrepareFailed:
          'Tidak dapat menyiapkan transisi tanpa jeda: @error',
      LocaleKeys.playbackNextChapter: 'Bab Berikutnya',
      LocaleKeys.playbackPreviousChapter: 'Bab Sebelumnya',
      LocaleKeys.playbackChapterUnavailable:
          'Navigasi bab tidak tersedia untuk media ini.',
      LocaleKeys.playbackJumpMenu: 'Lompat',
      LocaleKeys.playbackJumpToStart: 'Lompat ke awal',
      LocaleKeys.playbackJumpToMiddle: 'Lompat ke tengah',
      LocaleKeys.playbackJumpBeforeEnd: '30 detik sebelum akhir',
      LocaleKeys.playbackJumpBackwardSeconds: 'Mundur %s detik',
      LocaleKeys.playbackJumpForwardSeconds: 'Maju %s detik',
      LocaleKeys.playbackJumpToTime: 'Lompat ke waktu...',
      LocaleKeys.playbackJumpToTimeTitle: 'Lompat ke waktu',
      LocaleKeys.playbackJumpTimeLabel: 'Waktu (detik, MM:SS, atau HH:MM:SS)',
      LocaleKeys.playbackJumpTimeInvalid:
          'Masukkan detik, MM:SS, atau HH:MM:SS dengan nilai menit dan detik yang valid.',
      LocaleKeys.playbackPreviousFrame: 'Frame sebelumnya (mpv)',
      LocaleKeys.playbackNextFrame: 'Frame berikutnya (mpv)',
      LocaleKeys.playbackPreviousKeyframe: 'Keyframe sebelumnya',
      LocaleKeys.playbackNextKeyframe: 'Keyframe berikutnya',
      LocaleKeys.keyframePositionUnavailable:
          'Posisi pemutaran saat ini tidak tersedia.',
      LocaleKeys.keyframeBoundaryReached:
          'Tidak ada keyframe ke arah tersebut.',
      LocaleKeys.keyframeIndexFailed: 'Tidak dapat memuat keyframe: @error',
      LocaleKeys.keyframeIndexEmpty: 'Keyframe tidak ditemukan di video ini.',
      LocaleKeys.navigatorScenesKeyframeBased: 'Keyframe',
      LocaleKeys.navigatorKeyframeIndex: 'Keyframe @index dari @count',
      LocaleKeys.subtitleRepeatMenu: 'Ulangi cue subtitle',
      LocaleKeys.subtitleRepeatLoadFile: 'Muat file subtitle...',
      LocaleKeys.subtitleRepeatLoaded:
          'Memuat @count cue subtitle dari @source.',
      LocaleKeys.subtitleRepeatNoCues:
          'File subtitle tidak memiliki cue yang valid.',
      LocaleKeys.subtitleRepeatLoadFirst:
          'Muat file subtitle sebelum mengulangi cue.',
      LocaleKeys.subtitleRepeatLoadFailed:
          'Tidak dapat memuat cue subtitle: @error',
      LocaleKeys.subtitleRepeatSectionLabel: 'Cue subtitle @index',
      LocaleKeys.subtitleRepeatPrevious: 'Ulangi cue sebelumnya',
      LocaleKeys.subtitleRepeatCurrent: 'Ulangi cue saat ini',
      LocaleKeys.subtitleRepeatNext: 'Ulangi cue berikutnya',
      LocaleKeys.markedSectionRepeatMenu: 'Ulangi bagian bertanda',
      LocaleKeys.markedSectionRepeatNone:
          'Tidak ada bagian bertanda untuk diulangi.',
      LocaleKeys.markedSectionRepeatLabel: 'Bagian bertanda @index',
      LocaleKeys.markedSectionRepeatPrevious:
          'Ulangi bagian bertanda sebelumnya',
      LocaleKeys.markedSectionRepeatCurrent: 'Ulangi bagian bertanda saat ini',
      LocaleKeys.markedSectionRepeatNext: 'Ulangi bagian bertanda berikutnya',
      LocaleKeys.playbackSectionNotFound:
          'Bagian yang sesuai tidak ditemukan pada posisi ini.',
      LocaleKeys.playbackSectionRepeatStop: 'Hentikan pengulangan bagian',
      LocaleKeys.playbackSectionRepeatFailed:
          'Tidak dapat mengulangi bagian ini: @error',
      LocaleKeys.playbackSectionRepeatSettingsTitle:
          'Pengaturan pengulangan bagian',
      LocaleKeys.playbackSubtitleSectionRepeatSettingsTitle:
          'Pengulangan bagian subtitle',
      LocaleKeys.playbackMarkedSectionRepeatSettingsTitle:
          'Pengulangan bagian bertanda',
      LocaleKeys.playbackSectionRepeatSettingsHelp:
          'Jumlah loop mencakup pemutaran awal; 0 berarti berulang tanpa batas. Pergeseran mengubah batas cue atau bagian bertanda. Lanjut ke bagian berikutnya berlaku setelah jumlah terbatas selesai.',
      LocaleKeys.playbackSectionRepeatLoopCount:
          'Jumlah loop (0 = tanpa batas)',
      LocaleKeys.playbackSectionRepeatDelay: 'Jeda pengulangan',
      LocaleKeys.playbackSectionRepeatStartShift: 'Pergeseran awal',
      LocaleKeys.playbackSectionRepeatEndShift: 'Pergeseran akhir',
      LocaleKeys.playbackSectionRepeatDelayAtEnd: 'Jeda di akhir pengulangan',
      LocaleKeys.playbackSectionRepeatNextSection:
          'Ulangi bagian berikutnya setelah selesai',
      LocaleKeys.playbackSectionRepeatLoopCountInvalid:
          'Masukkan jumlah loop dari 0 sampai 1000.',
      LocaleKeys.playbackSectionRepeatDelayInvalid:
          'Masukkan jeda dari 0 sampai 600000 milidetik.',
      LocaleKeys.playbackSectionRepeatShiftInvalid:
          'Masukkan pergeseran batas dari -600000 sampai 600000 milidetik.',
      LocaleKeys.playbackKeepSpeedChanges:
          'Ingat perubahan kecepatan pemutaran',
      LocaleKeys.playbackSpeed: 'Kecepatan: %s',
      LocaleKeys.playbackSpeedOption: '%s×',
      LocaleKeys.playbackSpeedDecrease: 'Kurangi kecepatan',
      LocaleKeys.playbackSpeedIncrease: 'Tambah kecepatan',
      LocaleKeys.playbackSkipEnabled: 'Aktifkan fitur lewati',
      LocaleKeys.playbackSkipIntervals: 'Interval lewati khusus',
      LocaleKeys.playbackSkipIntervalStart: 'Mulai (detik)',
      LocaleKeys.playbackSkipIntervalEnd: 'Akhir (detik)',
      LocaleKeys.playbackSkipIntervalBackward:
          'Lewati interval ini saat mencari mundur',
      LocaleKeys.playbackSkipIntervalAdd: 'Tambah interval lewati',
      LocaleKeys.playbackSkipIntervalRemove: 'Hapus interval lewati',
      LocaleKeys.playbackSkipIntervalInvalid:
          'Masukkan interval valid dari 0 hingga 86400 detik; waktu akhir harus setelah waktu mulai.',
      LocaleKeys.playbackSkipIntervalsOverlap:
          'Interval lewati khusus tidak boleh tumpang tindih.',
      LocaleKeys.playbackSkipIntervalFailed:
          'Tidak dapat melewati interval ini: @error',
      LocaleKeys.playbackRememberVideoPosition: 'Ingat posisi pemutaran video',
      LocaleKeys.playbackRememberAudioPosition: 'Ingat posisi pemutaran audio',
      LocaleKeys.playbackShowBookmarkMarkers:
          'Tampilkan penanda bookmark pada bilah progres',
      LocaleKeys.playbackPromptBeforeBookmark:
          'Konfirmasi sebelum menambahkan bookmark',
      LocaleKeys.playbackDeleteBookmarkAfterJump:
          'Hapus bookmark setelah melompat ke posisinya',
      LocaleKeys.playbackBookmarkThumbnailView:
          'Tampilkan bookmark sebagai thumbnail di editor',
      LocaleKeys.bookmarkMoveUp: 'Pindahkan ke atas',
      LocaleKeys.bookmarkMoveDown: 'Pindahkan ke bawah',
      LocaleKeys.bookmarkLoadFailed: 'Tidak dapat memuat bookmark: @error',
      LocaleKeys.playbackAutoLoadExternalAudio:
          'Muat otomatis audio eksternal yang cocok (mpv saja)',
      LocaleKeys.playbackBookmarkPbfStorage:
          'Baca dan tulis sidecar bookmark PBF yang kompatibel dengan PotPlayer',
      LocaleKeys.playbackAudioTimeStretchMode:
          'Pemrosesan kecepatan audio (mpv)',
      LocaleKeys.playbackAudioTimeStretchPreservePitch:
          'Pertahankan nada (time-stretch)',
      LocaleKeys.playbackAudioTimeStretchShiftPitch:
          'Ubah nada mengikuti kecepatan pemutaran',
      LocaleKeys.playbackAudioTimeStretchRubberband:
          'Time-stretch Rubber Band berkualitas tinggi',
      LocaleKeys.playbackAudioTimeStretchFfmpegAtempo:
          'Time-stretch FFmpeg atempo',
      LocaleKeys.playbackAudioAlgorithmUnavailable:
          'Algoritma audio tidak dapat diterapkan: @error',
      LocaleKeys.playbackAudioTimeStretchMpvOnly:
          'Pilihan ini diterapkan oleh mpv. GStreamer dan VLC menggunakan perilaku laju bawaannya.',
      LocaleKeys.playbackABQuickRepeatInterval: 'Interval ulang cepat',
      LocaleKeys.playbackABQuickRepeatValidation:
          'Masukkan nilai 100 sampai 600000 milidetik.',
      LocaleKeys.playbackABQuickRepeatMpvOnly:
          'Ulang cepat saat ini memerlukan backend mpv.',
      LocaleKeys.playbackABStopBeforeQuickRepeat:
          'Hentikan pengulangan A-B aktif sebelum memulai ulang cepat.',
      LocaleKeys.playbackABRepeatMenu: 'Ulangi A-B',
      LocaleKeys.playbackABQuickRepeat: 'Ulangi interval terakhir yang diatur',
      LocaleKeys.playbackABStart: 'Mulai pengulangan A-B',
      LocaleKeys.playbackABStop: 'Hentikan pengulangan A-B',
      LocaleKeys.playbackABPointEarlier:
          'Geser titik A dan B 0,1 detik lebih awal',
      LocaleKeys.playbackABPointLater:
          'Geser titik A dan B 0,1 detik lebih akhir',
      LocaleKeys.playbackABPointAEarlier: 'Geser titik A 0,1 detik lebih awal',
      LocaleKeys.playbackABPointALater: 'Geser titik A 0,1 detik lebih akhir',
      LocaleKeys.playbackABPointBEarlier: 'Geser titik B 0,1 detik lebih awal',
      LocaleKeys.playbackABPointBLater: 'Geser titik B 0,1 detik lebih akhir',
      LocaleKeys.abLoopInvalidPointAdjustment:
          'Perubahan ini membuat rentang A-B tidak valid.',
      LocaleKeys.playbackSkipHelp:
          'Skip intro berlaku saat memulai item baru, kecuali posisi tersimpan dipulihkan. Skip outro melanjutkan pemutaran sesuai mode ulang. Isi 0 untuk menonaktifkan.',
      LocaleKeys.playbackSecondsValidation:
          'Masukkan bilangan bulat dari 0 sampai 3600.',
      LocaleKeys.playbackSettingsSaved: 'Pengaturan pemutaran disimpan.',
      LocaleKeys.menuSubtitles: 'Subtitle',
      LocaleKeys.menuVideo: 'Video',
      LocaleKeys.menuPreferences: 'Preferensi',
      LocaleKeys.preferencesOpen: 'Buka Preferensi...',
      LocaleKeys.preferencesGeneral: 'Umum',
      LocaleKeys.preferencesKeyboard: 'Keyboard',
      LocaleKeys.preferencesPlayback: 'Pemutaran',
      LocaleKeys.preferencesSubtitles: 'Subtitle',
      LocaleKeys.preferencesVideo: 'Video',
      LocaleKeys.preferencesAudio: 'Audio',
      LocaleKeys.preferencesWindow: 'Jendela & Navigasi',
      LocaleKeys.preferencesLocations: 'Lokasi & Penyimpanan',
      LocaleKeys.preferencesDevices: 'Perangkat Linux',
      LocaleKeys.preferencesAdvanced: 'Lanjutan',
      LocaleKeys.preferencesPlayLastLocalMedia:
          'Putar media lokal terakhir saat startup',
      LocaleKeys.preferencesPlayLastLocalMediaHelp:
          'Hanya memulihkan berkas lokal; item dari baris perintah dan desktop didahulukan.',
      LocaleKeys.preferencesPauseOnMinimize:
          'Jeda pemutaran saat jendela diminimalkan',
      LocaleKeys.preferencesPauseOnFocusLost:
          'Jeda pemutaran saat jendela kehilangan fokus',
      LocaleKeys.preferencesRestoreLastWindowState:
          'Pulihkan ukuran dan status maksimum jendela terakhir saat startup',
      LocaleKeys.preferencesRestoreLastWindowStateHelp:
          'Posisi jendela tidak dipulihkan karena pengaturannya dikendalikan oleh compositor Wayland.',
      LocaleKeys.preferencesWindowStateSaveFailed:
          'Tidak dapat menyimpan status jendela saat ini: @error',
      LocaleKeys.preferencesWindowPauseFailed:
          'Tidak dapat menjeda pemutaran: @error',
      LocaleKeys.preferencesCheckUpdatesAtStartup:
          'Periksa pembaruan otomatis (instal dengan apt)',
      LocaleKeys.preferencesCheckUpdatesNow: 'Periksa pembaruan sekarang',
      LocaleKeys.preferencesUpdateAvailable: 'Pembaruan tersedia',
      LocaleKeys.preferencesUpdateAvailableHelp:
          'Rein Player @version tersedia. Buka halaman rilis untuk meninjau pembaruan; instal melalui pengelola paket sistem.',
      LocaleKeys.preferencesUpdateCurrent: 'Rein Player sudah mutakhir.',
      LocaleKeys.preferencesUpdateCheckFailed:
          'Tidak dapat memeriksa pembaruan: @error',
      LocaleKeys.preferencesUpdateOpenFailed:
          'Tidak dapat membuka halaman rilis.',
      LocaleKeys.preferencesOpenRelease: 'Buka halaman rilis',
      LocaleKeys.preferencesTrayIcon:
          'Tampilkan ikon tray; menutup jendela akan menyembunyikan aplikasi',
      LocaleKeys.preferencesTrayIconHelp:
          'Menggunakan Linux StatusNotifier. Panel yang kompatibel diperlukan; GNOME mungkin memerlukan ekstensi AppIndicator.',
      LocaleKeys.preferencesTrayFailed:
          'Tidak dapat mengaktifkan tray sistem: @error',
      LocaleKeys.preferencesTrayQuit: 'Keluar dari Rein Player',
      LocaleKeys.preferencesPreventScreenSaver:
          'Cegah screensaver saat media diputar',
      LocaleKeys.preferencesPreventScreenSaverHelp:
          'Menggunakan layanan inhibisi sesi desktop yang aktif; desktop yang tidak mendukung akan melaporkan kesalahan.',
      LocaleKeys.preferencesScreenSaverInhibitFailed:
          'Tidak dapat memperbarui inhibisi screensaver: @error',
      LocaleKeys.preferencesSystemMediaControls:
          'Integrasikan dengan kontrol media desktop (MPRIS)',
      LocaleKeys.preferencesSystemMediaControlsHelp:
          'Mengizinkan tombol media dan panel desktop mengontrol pemutaran. Memerlukan D-Bus sesi.',
      LocaleKeys.preferencesSystemMediaFailed:
          'Tidak dapat mengaktifkan kontrol media desktop: @error',
      LocaleKeys.preferencesMouseClickAction: 'Aksi klik tunggal',
      LocaleKeys.preferencesMouseDoNothing: 'Tidak melakukan apa pun',
      LocaleKeys.preferencesMouseSwitchToPlayer: 'Beralih ke tampilan pemutar',
      LocaleKeys.preferencesMouseWheelAction: 'Aksi roda mouse',
      LocaleKeys.preferencesMouseWheelVolume: 'Atur volume',
      LocaleKeys.preferencesMouseWheelSeek: 'Geser 5 detik',
      LocaleKeys.preferencesGlobalMediaShortcuts:
          'Aktifkan pintasan media global (portal desktop)',
      LocaleKeys.preferencesGlobalMediaShortcutsHelp:
          'Portal desktop meminta Anda mengikat pintasan putar/jeda, berikutnya, sebelumnya, dan volume. Tidak ada fallback X11.',
      LocaleKeys.preferencesGlobalShortcutsFailed:
          'Tidak dapat mengaktifkan pintasan global: @error',
      LocaleKeys.preferencesTheme: 'Tampilan',
      LocaleKeys.preferencesThemeDark: 'Gelap',
      LocaleKeys.preferencesThemeLight: 'Terang',
      LocaleKeys.preferencesThemeSystem: 'Ikuti tema sistem',
      LocaleKeys.preferencesTouchGestures: 'Aktifkan aksi usap layar sentuh',
      LocaleKeys.preferencesTouchGesturesHelp:
          'Usap kiri/kanan untuk menggeser 5 detik dan atas/bawah untuk mengatur volume.',
      LocaleKeys.preferencesTouchGesturesDuringPlayback:
          'Jalankan usap sentuh hanya saat pemutaran',
      LocaleKeys.preferencesTouchGestureFailed:
          'Tidak dapat menerapkan gestur sentuh: @error',
      LocaleKeys.menuMpvHardwareDecoding:
          'Dekode perangkat keras (mpv; perlu dimulai ulang)',
      LocaleKeys.menuMpvHardwareDecodingOff: 'Mati (dekode perangkat lunak)',
      LocaleKeys.menuMpvHardwareDecodingAutoSafe:
          'Auto-safe (gunakan dekoder perangkat keras yang tersedia)',
      LocaleKeys.menuGStreamerVideoOutput: 'Keluaran video GStreamer',
      LocaleKeys.menuGStreamerGlslShader: 'Shader piksel GLSL pra-ubah ukuran',
      LocaleKeys.menuGStreamerShaderOff: 'Nonaktif',
      LocaleKeys.menuGStreamerShaderGrayscale: 'Skala abu-abu',
      LocaleKeys.menuGStreamerShaderInvert: 'Balik warna',
      LocaleKeys.menuGStreamerShaderCustom: 'Muat shader GLSL kustom...',
      LocaleKeys.menuGStreamerShaderStack:
          'Muat stack shader pra-ubah ukuran...',
      LocaleKeys.menuGStreamerShaderStackTitle:
          'Stack shader GStreamer pra-ubah ukuran',
      LocaleKeys.menuGStreamerShaderStackHelp:
          'Fragmen dijalankan sesuai urutan sebelum keluaran diubah ukurannya. Hentikan pemutaran sebelum menerapkan perubahan.',
      LocaleKeys.menuGStreamerShaderStackReload: 'Muat ulang berkas shader',
      LocaleKeys.menuGStreamerShaderStackSaved:
          'Stack shader GStreamer dimuat.',
      LocaleKeys.menuGStreamerShaderRemove: 'Hapus shader',
      LocaleKeys.menuGStreamerPostResizeShaderStack:
          'Muat stack shader pasca-ubah ukuran...',
      LocaleKeys.menuGStreamerPostResizeShaderStackTitle:
          'Stack shader GStreamer pasca-ubah ukuran',
      LocaleKeys.menuGStreamerPostResizeShaderStackHelp:
          'Fragmen dijalankan sesuai urutan setelah keluaran diubah ukurannya. Ini memerlukan plugin shader OpenGL GStreamer. Hentikan pemutaran sebelum menerapkan perubahan.',
      LocaleKeys.menuGStreamerPostResizeShaderStackReload:
          'Muat ulang shader pasca-ubah ukuran',
      LocaleKeys.menuGStreamerPostResizeShaderStackClear:
          'Hapus stack shader pasca-ubah ukuran',
      LocaleKeys.menuGStreamerPostResizeShaderCleared:
          'Stack shader GStreamer pasca-ubah ukuran dihapus.',
      LocaleKeys.menuShaderStackTooMany: 'Pilih maksimal 16 fragmen shader.',
      LocaleKeys.menuShaderFileTooLarge:
          'Ukuran berkas shader melebihi batas 256 KiB.',
      LocaleKeys.menuShaderLoadFailed: 'Gagal memuat shader GLSL kustom',
      LocaleKeys.menuVideoGeometry: 'Geometri dan deinterlace',
      LocaleKeys.menuFrameSize: 'Ukuran Bingkai',
      LocaleKeys.frameSizeActualSize: 'Ukuran Aktual',
      LocaleKeys.frameSizePresets: 'Preset Ukuran Bingkai',
      LocaleKeys.frameSizeCyclePresets: 'Ganti Preset Ukuran Bingkai',
      LocaleKeys.frameSizePresetManager: 'Tambah/Edit Preset Ukuran Bingkai...',
      LocaleKeys.frameSizeZoomIn: 'Perbesar',
      LocaleKeys.frameSizeZoomOut: 'Perkecil',
      LocaleKeys.frameSizeStretchHorizontal: 'Regangkan Horizontal',
      LocaleKeys.frameSizeCompressHorizontal: 'Kompres Horizontal',
      LocaleKeys.frameSizeStretchVertical: 'Regangkan Vertikal',
      LocaleKeys.frameSizeCompressVertical: 'Kompres Vertikal',
      LocaleKeys.frameSizeMove: 'Pindahkan Bingkai',
      LocaleKeys.frameSizeMoveUp: 'Pindah ke Atas',
      LocaleKeys.frameSizeMoveDown: 'Pindah ke Bawah',
      LocaleKeys.frameSizeMoveLeft: 'Pindah ke Kiri',
      LocaleKeys.frameSizeMoveRight: 'Pindah ke Kanan',
      LocaleKeys.frameSizeActualPosition: 'Posisi Aktual',
      LocaleKeys.frameSizeMargins: 'Pengaturan Margin Layar...',
      LocaleKeys.frameSizeMarginsTitle: 'Pengaturan Margin Layar',
      LocaleKeys.frameSizeMarginTop: 'Atas',
      LocaleKeys.frameSizeMarginLeft: 'Kiri',
      LocaleKeys.frameSizeMarginRight: 'Kanan',
      LocaleKeys.frameSizeMarginBottom: 'Bawah',
      LocaleKeys.frameSizeMarginsOnlyFullscreen:
          'Terapkan margin hanya dalam layar penuh',
      LocaleKeys.frameSizeRememberSizePosition:
          'Ingat perubahan ukuran dan posisi',
      LocaleKeys.frameSizeRememberMargins: 'Ingat perubahan margin layar',
      LocaleKeys.frameSizePresetDefault: 'Default',
      LocaleKeys.frameSizePresetZoom1: 'Zoom 1',
      LocaleKeys.frameSizePresetZoom2: 'Zoom 2',
      LocaleKeys.frameSizePresetZoom3: 'Zoom 3',
      LocaleKeys.frameSizePresetWidth1: 'Tambah lebar 1',
      LocaleKeys.frameSizePresetWidth2: 'Tambah lebar 2',
      LocaleKeys.frameSizePresetWidth3: 'Tambah lebar 3',
      LocaleKeys.frameSizePresetHeight1: 'Tambah tinggi 1',
      LocaleKeys.frameSizePresetHeight2: 'Tambah tinggi 2',
      LocaleKeys.frameSizePresetHeight3: 'Tambah tinggi 3',
      LocaleKeys.frameSizePresetAdd: 'Tambah preset',
      LocaleKeys.frameSizePresetRename: 'Ubah nama preset',
      LocaleKeys.frameSizePresetUpdate: 'Perbarui dari bingkai saat ini',
      LocaleKeys.frameSizePresetMoveUp: 'Pindahkan preset ke atas',
      LocaleKeys.frameSizePresetMoveDown: 'Pindahkan preset ke bawah',
      LocaleKeys.frameSizePresetName: 'Nama preset',
      LocaleKeys.frameSizePresetApply: 'Terapkan',
      LocaleKeys.frameSizePresetNameInvalid:
          'Nama preset harus unik dan berisi 1-64 karakter.',
      LocaleKeys.frameSizeMarginsInvalid:
          'Masukkan setiap margin sebagai angka dari 0 hingga 30%.',
      LocaleKeys.frameSizeTransformInvalid:
          'Ukuran atau posisi bingkai berada di luar rentang yang didukung.',
      LocaleKeys.frameSizeExternalSinkWarning:
          'Penskalaan dan posisi tidak tersedia dengan sink video GStreamer eksternal. Pilih keluaran tekstur Flutter.',
      LocaleKeys.frameSizeSaveFailed:
          'Gagal menyimpan pengaturan ukuran bingkai: @error',
      LocaleKeys.menuAspectRatio: 'Rasio Aspek',
      LocaleKeys.aspectRatioSettings: 'Pengaturan Rasio Aspek...',
      LocaleKeys.aspectRatioCycleMode: 'Ganti Mode Rasio Aspek',
      LocaleKeys.aspectRatioCycleOverride: 'Ganti Rasio Aspek',
      LocaleKeys.aspectRatioMode: 'Mode rasio aspek',
      LocaleKeys.aspectRatioOverride: 'Ganti rasio aspek',
      LocaleKeys.aspectRatioKeepAspect: 'Pertahankan Rasio Aspek (Disarankan)',
      LocaleKeys.aspectRatioStretchKeepAspect:
          'Regangkan dengan Mempertahankan Rasio Aspek',
      LocaleKeys.aspectRatioStretch: 'Regangkan',
      LocaleKeys.aspectRatioHalfOutputSize:
          'Pertahankan Bingkai Video pada Ukuran Output 0,5x',
      LocaleKeys.aspectRatioOutputSize:
          'Pertahankan Bingkai Video pada Ukuran Output 1,0x',
      LocaleKeys.aspectRatioOneAndHalfOutputSize:
          'Pertahankan Bingkai Video pada Ukuran Output 1,5x',
      LocaleKeys.aspectRatioDoubleOutputSize:
          'Pertahankan Bingkai Video pada Ukuran Output 2,0x',
      LocaleKeys.aspectRatioDisplay: 'Rasio Aspek Layar',
      LocaleKeys.aspectRatioOriginal: 'Rasio Aspek Asli',
      LocaleKeys.aspectRatioCustom: 'Kustom',
      LocaleKeys.aspectRatioWidth: 'Lebar',
      LocaleKeys.aspectRatioHeight: 'Tinggi',
      LocaleKeys.aspectRatioInvalid:
          'Masukkan bilangan bulat dari 1 hingga 10000.',
      LocaleKeys.aspectRatioMpvOnly:
          'Kontrol tampilan rasio aspek saat ini memerlukan backend mpv.',
      LocaleKeys.aspectRatioSaveFailed:
          'Gagal menyimpan pengaturan rasio aspek: @error',
      LocaleKeys.kbdAspectRatioCycleMode: 'Ganti mode rasio aspek',
      LocaleKeys.kbdAspectRatioCycleOverride: 'Ganti rasio aspek tampilan',
      LocaleKeys.kbdWindowSizeDesktop1: 'Atur prasetel ukuran desktop 1',
      LocaleKeys.kbdWindowSizeDesktop2: 'Atur prasetel ukuran desktop 2',
      LocaleKeys.kbdWindowSizeDesktop3: 'Atur prasetel ukuran desktop 3',
      LocaleKeys.kbdWindowSizeDesktop4: 'Atur prasetel ukuran desktop 4',
      LocaleKeys.kbdWindowSizeIncrease: 'Perbesar jendela',
      LocaleKeys.kbdWindowSizeDecrease: 'Perkecil jendela',
      LocaleKeys.kbdWindowSizeMoveLeft: 'Pindahkan jendela ke kiri',
      LocaleKeys.kbdWindowSizeMoveRight: 'Pindahkan jendela ke kanan',
      LocaleKeys.kbdWindowSizeMoveUp: 'Pindahkan jendela ke atas',
      LocaleKeys.kbdWindowSizeMoveDown: 'Pindahkan jendela ke bawah',
      LocaleKeys.kbdWindowSizePlaceCenter: 'Tempatkan jendela di tengah layar',
      LocaleKeys.kbdWindowSizePlaceTopLeft:
          'Tempatkan jendela di sudut kiri atas',
      LocaleKeys.kbdWindowSizePlaceTopRight:
          'Tempatkan jendela di sudut kanan atas',
      LocaleKeys.kbdWindowSizePlaceBottomLeft:
          'Tempatkan jendela di sudut kiri bawah',
      LocaleKeys.kbdWindowSizePlaceBottomRight:
          'Tempatkan jendela di sudut kanan bawah',
      LocaleKeys.menuVideoPanScan: 'Pan & Scan (mpv)...',
      LocaleKeys.menuVideoPanScanTitle: 'Pan & Scan',
      LocaleKeys.menuVideoPanScanZoom: 'Zoom',
      LocaleKeys.menuVideoPanScanHorizontal: 'Geser horizontal',
      LocaleKeys.menuVideoPanScanVertical: 'Geser vertikal',
      LocaleKeys.menuVideoPanScanReset: 'Atur ulang',
      LocaleKeys.menuMpvIccProfile: 'Muat profil layar ICC...',
      LocaleKeys.menuMpvIccProfileClear: 'Hapus profil layar ICC',
      LocaleKeys.menuMpvIccProfileMissing:
          'Profil ICC yang dipilih tidak ditemukan.',
      LocaleKeys.menuMpvIccProfileFailed: 'Tidak dapat menerapkan profil ICC',
      LocaleKeys.menuMpvIccProfileMpvOnly:
          'Kontrol profil ICC saat ini memerlukan mpv.',
      LocaleKeys.menuVideoDisplayScalingQuality: 'Kualitas scaling tekstur',
      LocaleKeys.menuVideoScalingBackendDefault: 'Default backend',
      LocaleKeys.menuVideoScalingNearest: 'Tetangga terdekat',
      LocaleKeys.menuVideoScalingLow: 'Rendah',
      LocaleKeys.menuVideoScalingMedium: 'Sedang',
      LocaleKeys.menuVideoScalingHigh: 'Tinggi',
      LocaleKeys.menuVideoResize: 'Ubah ukuran video',
      LocaleKeys.menuVideoResizeCondition: 'Kondisi pengubahan ukuran',
      LocaleKeys.menuVideoResizeNever: 'Jangan ubah ukuran',
      LocaleKeys.menuVideoResizeSmaller:
          'Ubah hanya jika lebih kecil dari target',
      LocaleKeys.menuVideoResizeLarger:
          'Ubah hanya jika lebih besar dari target',
      LocaleKeys.menuVideoResizeAlways: 'Selalu ubah ke ukuran target',
      LocaleKeys.menuVideoResizeSettings: 'Pengaturan ukuran video...',
      LocaleKeys.menuVideoResizeSettingsTitle: 'Pengaturan ukuran video',
      LocaleKeys.menuVideoResizeWidth: 'Lebar target (px)',
      LocaleKeys.menuVideoResizeHeight: 'Tinggi target (px)',
      LocaleKeys.menuVideoResizeDimensionsInvalid:
          'Masukkan bilangan bulat dari 16 sampai 8192.',
      LocaleKeys.menuVideoResizeAppliesNextOpen:
          'VLC menerapkan perubahan ukuran saat media berikutnya dibuka.',
      LocaleKeys.menuVideoResizer: 'Metode pengubahan ukuran',
      LocaleKeys.menuVideoResizerBackendDefault: 'Bawaan backend',
      LocaleKeys.menuVideoResizerFastBilinear: 'Bilinear cepat',
      LocaleKeys.menuVideoResizerBilinear: 'Bilinear',
      LocaleKeys.menuVideoResizerBicubic: 'Bicubic',
      LocaleKeys.menuVideoResizerGauss: 'Gauss',
      LocaleKeys.menuVideoResizerLanczos: 'Lanczos',
      LocaleKeys.menuVideoResizerSpline: 'Spline',
      LocaleKeys.menuVideoEffects: 'Efek Video',
      LocaleKeys.menuVideoGamma: 'Koreksi gamma: @value',
      LocaleKeys.menuVideoEffectStrength: 'Buram / tajam',
      LocaleKeys.menuVideoEffectOff: 'Nonaktif',
      LocaleKeys.menuVideoEffectBlurLow: 'Buram ringan',
      LocaleKeys.menuVideoEffectBlurHigh: 'Buram kuat',
      LocaleKeys.menuVideoEffectSharpenLow: 'Tajamkan',
      LocaleKeys.menuVideoEffectSharpenHigh: 'Tajamkan kuat',
      LocaleKeys.menuVideoStereoConversion: 'Sumber 3D ke tampilan 2D',
      LocaleKeys.menuVideoStereoLayout: 'Tata letak sumber',
      LocaleKeys.menuVideoStereoDetectMetadata:
          'Deteksi dan pilih tata letak input (mpv)',
      LocaleKeys.videoStereoMetadataUnavailable:
          'Metadata stereo side-by-side atau atas-bawah yang didukung tidak tersedia.',
      LocaleKeys.videoStereoMetadataMpvOnly:
          'Deteksi metadata stereo hanya tersedia pada backend mpv.',
      LocaleKeys.menuVideoStereoEye: 'Mata untuk tampilan 2D',
      LocaleKeys.menuVideoStereoDisabled: 'Nonaktif',
      LocaleKeys.menuVideoStereoSideBySide: 'Berdampingan (SBS)',
      LocaleKeys.menuVideoStereoTopBottom: 'Atas dan bawah (TAB)',
      LocaleKeys.menuVideoStereoSwapEyes: 'Tukar mata kiri/kanan',
      LocaleKeys.menuVideoStereoLeftEye: 'Mata kiri',
      LocaleKeys.menuVideoStereoRightEye: 'Mata kanan',
      LocaleKeys.menuMpvStereoOutput: 'Keluaran stereo (mpv)',
      LocaleKeys.menuMpvStereoMono: '2D (mata terpilih)',
      LocaleKeys.menuMpvStereoSideBySide: 'Berdampingan (lebar penuh)',
      LocaleKeys.menuMpvStereoTopBottom: 'Atas dan bawah (tinggi penuh)',
      LocaleKeys.menuMpvStereoRedCyan: 'Merah / sian (Dubois)',
      LocaleKeys.menuMpvStereoRedCyanGray: 'Merah / sian (abu-abu)',
      LocaleKeys.menuMpvStereoRedCyanHalfColor: 'Merah / sian (warna parsial)',
      LocaleKeys.menuMpvStereoRedCyanColor: 'Merah / sian (warna)',
      LocaleKeys.menuMpvStereoGreenMagentaGray: 'Hijau / magenta (abu-abu)',
      LocaleKeys.menuMpvStereoGreenMagentaHalfColor:
          'Hijau / magenta (warna parsial)',
      LocaleKeys.menuMpvStereoGreenMagentaColor: 'Hijau / magenta (warna)',
      LocaleKeys.menuMpvStereoGreenMagentaDubois: 'Hijau / magenta (Dubois)',
      LocaleKeys.menuMpvStereoYellowBlueGray: 'Kuning / biru (abu-abu)',
      LocaleKeys.menuMpvStereoYellowBlueHalfColor:
          'Kuning / biru (warna parsial)',
      LocaleKeys.menuMpvStereoYellowBlueColor: 'Kuning / biru (warna)',
      LocaleKeys.menuMpvStereoYellowBlueDubois: 'Kuning / biru (Dubois)',
      LocaleKeys.menuMpvStereoRedGreenGray: 'Merah / hijau (abu-abu)',
      LocaleKeys.menuMpvStereoRowInterleaved: 'Selang-seling per baris',
      LocaleKeys.menuMpvStereoColumnInterleaved: 'Selang-seling per kolom',
      LocaleKeys.menuMpvStereoCheckerboard: 'Papan catur',
      LocaleKeys.menuVideo360: 'Proyeksi 360° (mpv)',
      LocaleKeys.menuVideo360Enable: 'Aktifkan tampilan 360°',
      LocaleKeys.menuVideo360AutoDetect:
          'Deteksi proyeksi otomatis (perkiraan resolusi)',
      LocaleKeys.menuVideo360Projection: 'Proyeksi input',
      LocaleKeys.menuVideo360Equirectangular: 'Equirectangular',
      LocaleKeys.menuVideo360CubeMap3x2: 'Cubemap 3×2',
      LocaleKeys.menuVideo360CubeMap6x1: 'Cubemap 6×1',
      LocaleKeys.menuVideo360EquiAngular: 'Cubemap equi-angular',
      LocaleKeys.menuVideo360DualFisheye: 'Fisheye ganda',
      LocaleKeys.menuVideo360YawLeft: 'Lihat ke kiri (30°)',
      LocaleKeys.menuVideo360YawRight: 'Lihat ke kanan (30°)',
      LocaleKeys.menuVideo360PitchUp: 'Lihat ke atas (15°)',
      LocaleKeys.menuVideo360PitchDown: 'Lihat ke bawah (15°)',
      LocaleKeys.menuVideo360Reset: 'Atur ulang tampilan',
      LocaleKeys.menuMpvVideoProcessing: 'Pemrosesan Video (mpv)',
      LocaleKeys.menuMpvVideoProcessingMpvOnly:
          'Opsi pemrosesan video ini saat ini memerlukan mpv.',
      LocaleKeys.menuHdrToneMapping: 'Pemetaan HDR ke SDR (CPU)',
      LocaleKeys.menuMpvHdrAutoDetect:
          'Deteksi HDR otomatis dan pemetaan warna (mpv, CPU)',
      LocaleKeys.menuHdr10PlusToneMapping:
          'Pemetaan HDR10+ dinamis (mpv/libplacebo, Vulkan)',
      LocaleKeys.menuMpvHdr10PlusToneMappingFailed:
          'Pemetaan HDR10+ gagal diterapkan. Periksa dukungan Vulkan dan ketersediaan libplacebo.',
      LocaleKeys.menuMpvYcgcoConversion: 'Konversi warna YCgCo (mpv)',
      LocaleKeys.menuMpvYcgcoFailed:
          'Konversi YCgCo gagal diterapkan: metadata warna sumber tidak tersedia atau tidak didukung.',
      LocaleKeys.menuMpvYcgcoMetadataUnavailable:
          'Konversi YCgCo memerlukan metadata matriks, primari, transfer, dan rentang sumber yang didukung.',
      LocaleKeys.menuSdrLuminance: 'Luminansi nominal pemetaan warna',
      LocaleKeys.menuSdrLuminanceHelp:
          'Mengatur puncak nominal zscale untuk filter HDR-ke-SDR CPU, bukan kalibrasi monitor. 100 nit mempertahankan nilai bawaan sebelumnya.',
      LocaleKeys.menuVideoEffectStrengthInvalid:
          'Kekuatan efek harus antara 0% dan 200%.',
      LocaleKeys.menuSdrLuminanceInvalid:
          'Luminansi referensi SDR harus antara 50 dan 300 nit.',
      LocaleKeys.menuMpvSoftwareEffect:
          'Stack efek perangkat lunak (libavfilter)',
      LocaleKeys.menuMpvEffectNone: 'Nonaktif',
      LocaleKeys.menuMpvEffectGrayscale: 'Skala abu-abu',
      LocaleKeys.menuMpvEffectInvert: 'Balik warna',
      LocaleKeys.menuMpvEffectSharpen: 'Tajamkan',
      LocaleKeys.menuMpvEffectDenoise: 'Kurangi noise',
      LocaleKeys.menuMpvEffectDeblock: 'Hilangkan blok',
      LocaleKeys.menuMpvEffectDeband: 'Hilangkan banding',
      LocaleKeys.menuMpvEffectSoften: 'Lembutkan',
      LocaleKeys.menuMpvEffectAutoLevels: 'Level otomatis (dihaluskan)',
      LocaleKeys.menuMpvEffectStackTitle: 'Stack efek video',
      LocaleKeys.menuMpvEffectStackHelp:
          'Pilih efek dan seret untuk mengatur urutan pemrosesan. Efek perangkat lunak dapat meningkatkan penggunaan CPU.',
      LocaleKeys.menuMpvEffectStrength:
          'Kekuatan efek yang dapat diatur (0–200%)',
      LocaleKeys.menuMpvEffectCas: 'Penajaman adaptif CAS (bukan WarpSharp)',
      LocaleKeys.menuMpvEffectCasHelp:
          'Contrast Adaptive Sharpen adalah alternatif penajaman terpisah; efek ini tidak meniru WarpSharp.',
      LocaleKeys.menuMpvEffectFrameDoubler: 'Pengganda frame (2× FPS sumber)',
      LocaleKeys.menuMpvEffectFrameDoublerHelp:
          'Menggunakan interpolasi kompensasi gerak dan dapat membebani CPU. Memerlukan FPS sumber hingga 60; hasil untuk frame rate variabel bersifat perkiraan.',
      LocaleKeys.menuMpvFrameDoublerFpsUnavailable:
          'Pengganda frame memerlukan FPS sumber valid maksimal 60. Media ini tidak melaporkan FPS tersebut.',
      LocaleKeys.menuMpvVapourSynth: 'Muat skrip VapourSynth (.vpy)',
      LocaleKeys.menuMpvVapourSynthDisable: 'Nonaktifkan skrip VapourSynth',
      LocaleKeys.menuMpvVapourSynthWarningTitle: 'Jalankan skrip VapourSynth?',
      LocaleKeys.menuMpvVapourSynthWarning:
          'Berkas .vpy terpilih menjalankan kode Python di dalam mpv dengan izin pengguna Anda. Muat hanya skrip tepercaya.',
      LocaleKeys.menuMpvVapourSynthUnavailable:
          'Skrip VapourSynth gagal dimuat. Pastikan mpv mendukung VapourSynth dan runtimenya terpasang.',
      LocaleKeys.menuMpvVapourSynthMpvOnly:
          'Skrip VapourSynth hanya didukung oleh backend mpv.',
      LocaleKeys.menuMpvVapourSynthInvalidScript:
          'Pilih skrip VapourSynth .vpy yang sudah ada.',
      LocaleKeys.menuVideoCropAspect: 'Pangkas ke rasio aspek',
      LocaleKeys.menuVideoCropMargins: 'Margin crop kustom (piksel)...',
      LocaleKeys.menuVideoCropMarginsTitle: 'Margin crop kustom (piksel)',
      LocaleKeys.menuVideoCropMarginsInvalid:
          'Masukkan bilangan bulat dari 0 sampai 4096.',
      LocaleKeys.menuVideoBottomMargin: 'Margin bawah',
      LocaleKeys.menuVideoBottomMarginNone: 'Tanpa margin',
      LocaleKeys.menuVideoBottomMargin5: '5%',
      LocaleKeys.menuVideoBottomMargin10: '10%',
      LocaleKeys.menuVideoBottomMargin15: '15%',
      LocaleKeys.menuVideoBottomMargin20: '20%',
      LocaleKeys.menuVideoBottomMargin25: '25%',
      LocaleKeys.menuVideoBottomMargin30: '30%',
      LocaleKeys.menuVideoBottomMarginSubtitleOnly:
          'Hanya subtitle (tanpa memotong video)',
      LocaleKeys.menuVideoBottomMarginInvalid:
          'Pilih margin bawah dari 0% sampai 30% dengan langkah 5%.',
      LocaleKeys.menuVideoBottomMarginSelected: 'Margin bawah: @percent%',
      LocaleKeys.menuVideoCropLeft: 'Kiri',
      LocaleKeys.menuVideoCropRight: 'Kanan',
      LocaleKeys.menuVideoCropTop: 'Atas',
      LocaleKeys.menuVideoCropBottom: 'Bawah',
      LocaleKeys.menuVideoCropOriginal: 'Asli (tanpa pemangkasan)',
      LocaleKeys.menuVideoCrop4x3: 'Pangkas ke 4:3',
      LocaleKeys.menuVideoCrop16x9: 'Pangkas ke 16:9',
      LocaleKeys.menuVideoCrop21x9: 'Pangkas ke 21:9',
      LocaleKeys.menuVideoCrop16x10: 'Pangkas ke 16:10',
      LocaleKeys.menuVideoCrop185: 'Pangkas ke 1,85:1',
      LocaleKeys.menuVideoCrop235: 'Pangkas ke 2,35:1',
      LocaleKeys.menuVideoCropSquare: 'Pangkas menjadi persegi',
      LocaleKeys.menuVideoIdentity: 'Tanpa transformasi',
      LocaleKeys.menuVideoRotate90: 'Putar 90° searah jarum jam',
      LocaleKeys.menuVideoRotate180: 'Putar 180°',
      LocaleKeys.menuVideoRotate270: 'Putar 90° berlawanan arah jarum jam',
      LocaleKeys.menuVideoFlipHorizontal: 'Balik horizontal',
      LocaleKeys.menuVideoFlipVertical: 'Balik vertikal',
      LocaleKeys.menuVideoTranspose: 'Transpose',
      LocaleKeys.menuVideoTransverse: 'Transverse',
      LocaleKeys.menuVideoDeinterlace: 'Deinterlace',
      LocaleKeys.videoDeinterlaceBackendRequired:
          'Deinterlace video hanya tersedia dengan mpv dan GStreamer.',
      LocaleKeys.menuColorAdjustments: 'Penyesuaian Warna',
      LocaleKeys.menuDisableRestoreColorControls:
          'Nonaktifkan/Pulihkan Kontrol Warna',
      LocaleKeys.menuDecreaseBrightness: 'Kurangi Kecerahan 1%',
      LocaleKeys.menuIncreaseBrightness: 'Tambah Kecerahan 1%',
      LocaleKeys.menuDecreaseContrast: 'Kurangi Kontras 1%',
      LocaleKeys.menuIncreaseContrast: 'Tambah Kontras 1%',
      LocaleKeys.menuDecreaseSaturation: 'Kurangi Saturasi 1%',
      LocaleKeys.menuIncreaseSaturation: 'Tambah Saturasi 1%',
      LocaleKeys.menuDecreaseHue: 'Kurangi Rona 1%',
      LocaleKeys.menuIncreaseHue: 'Tambah Rona 1%',
      LocaleKeys.menuAddSubtitle: 'Tambah Subtitle',
      LocaleKeys.menuCombineSubtitle: 'Gabungkan Subtitle',
      LocaleKeys.menuDisableSubtitle: 'Nonaktifkan Subtitle',
      LocaleKeys.menuSubtitleTrack: 'Track Subtitle',
      LocaleKeys.menuSubtitleTrackAuto: 'Otomatis',
      LocaleKeys.menuCycleSubtitle: 'Ganti Subtitle',
      LocaleKeys.menuSubtitleSync: 'Sinkronisasi Subtitle',
      LocaleKeys.menuSubtitleSyncEarlier: 'Tampilkan lebih awal (-0,5 dtk)',
      LocaleKeys.menuSubtitleSyncLater: 'Tampilkan lebih lambat (+0,5 dtk)',
      LocaleKeys.menuSubtitleSyncEarlier5: 'Tampilkan lebih awal (-5 dtk)',
      LocaleKeys.menuSubtitleSyncLater5: 'Tampilkan lebih lambat (+5 dtk)',
      LocaleKeys.menuSubtitleSyncEarlier50: 'Tampilkan lebih awal (-50 dtk)',
      LocaleKeys.menuSubtitleSyncLater50: 'Tampilkan lebih lambat (+50 dtk)',
      LocaleKeys.menuSubtitleSyncReset: 'Atur ulang jeda subtitle',
      LocaleKeys.menuCopyCurrentSubtitle: 'Salin subtitle saat ini',
      LocaleKeys.menuSubtitleSettings: 'Pengaturan Subtitle',
      LocaleKeys.navigatorFile: 'Penjelajah File',
      LocaleKeys.navigatorScenes: 'Adegan',
      LocaleKeys.navigatorScenesTimeBased: 'Waktu',
      LocaleKeys.navigatorScenesMarkerBased: 'Penanda',
      LocaleKeys.navigatorScenesSubtitleBased: 'Subtitle',
      LocaleKeys.navigatorScenesNoSubtitle: 'Belum ada file subtitle dipilih',
      LocaleKeys.navigatorScenesChooseSubtitle: 'Buka subtitle',
      LocaleKeys.navigatorScenesChooseSubtitleHelp:
          'Pilih file subtitle lokal untuk menelusuri cue bertimestamp.',
      LocaleKeys.navigatorScenesNoSubtitleCues:
          'Tidak ada cue subtitle yang cocok dengan pencarian.',
      LocaleKeys.navigatorSearchSubtitleCues: 'Cari cue subtitle',
      LocaleKeys.navigatorCouldNotSeekScene:
          'Tidak dapat menuju adegan ini: @error',
      LocaleKeys.navigatorAlbum: 'Penjelajah Album',
      LocaleKeys.navigatorUrl: 'Penjelajah URL',
      LocaleKeys.navigatorMenu: 'Penjelajah Menu',
      LocaleKeys.navigatorSubtitles: 'Penjelajah Subtitle',
      LocaleKeys.navigatorRemoteServers: 'Server FTP/WebDAV/HTTP',
      LocaleKeys.navigatorBookmarks: 'Penanda',
      LocaleKeys.navigatorCurrentFile: 'File Saat Ini',
      LocaleKeys.navigatorChapters: 'Bab',
      LocaleKeys.navigatorNoCurrentFile: 'Tidak ada media yang sedang diputar.',
      LocaleKeys.navigatorNoBookmarks:
          'Tidak ada penanda untuk media saat ini.',
      LocaleKeys.navigatorNoSubtitleTracks:
          'Tidak ada track subtitle untuk media saat ini.',
      LocaleKeys.navigatorNoChapters: 'Tidak ada bab yang tersedia.',
      LocaleKeys.navigatorChaptersMpvOnly:
          'Judul bab saat ini hanya tersedia dengan backend mpv.',
      LocaleKeys.navigatorCouldNotLoadChapters:
          'Tidak dapat memuat daftar bab: @error',
      LocaleKeys.navigatorCouldNotSeekChapter: 'Tidak dapat menuju bab: @error',
      LocaleKeys.navigatorCouldNotAutoSkipChapter:
          'Tidak dapat melewati bab yang cocok: @error',
      LocaleKeys.navigatorOpenContainingFolder: 'Buka folder yang memuat file',
      LocaleKeys.navigatorOpenSubtitleNavigator:
          'Buka Navigator Subtitle di jendela terpisah',
      LocaleKeys.navigatorAutoSkipMatchingChapters:
          'Lewati otomatis bab yang judulnya cocok (mpv)',
      LocaleKeys.navigatorChapterSkipKeywords: 'Kata kunci judul bab',
      LocaleKeys.navigatorChapterSkipKeywordsHint:
          'Pisahkan dengan koma atau baris baru; bab yang cocok akan dilewati ke bab berikutnya. Hanya mpv.',
      LocaleKeys.navigatorPreviewOnHover: 'Pratinjau media saat diarahkan',
      LocaleKeys.navigatorThumbnailFailed:
          'Tidak dapat membuat thumbnail video ini: @error',
      LocaleKeys.navigatorHome: 'Beranda',
      LocaleKeys.navigatorDesktop: 'Desktop',
      LocaleKeys.navigatorDownloads: 'Unduhan',
      LocaleKeys.navigatorVideos: 'Video',
      LocaleKeys.navigatorMusic: 'Musik',
      LocaleKeys.navigatorPictures: 'Gambar',
      LocaleKeys.navigatorDocuments: 'Dokumen',
      LocaleKeys.navigatorParentFolder: 'Folder induk',
      LocaleKeys.navigatorLocation: 'Lokasi',
      LocaleKeys.navigatorGoToLocation: 'Buka lokasi',
      LocaleKeys.navigatorAddSupportedFiles:
          'Tambahkan file yang didukung ke daftar putar',
      LocaleKeys.navigatorSearchFilesFolders: 'Cari file dan folder',
      LocaleKeys.navigatorNoSupportedItems:
          'Tidak ada file atau folder yang didukung.',
      LocaleKeys.navigatorCouldNotList:
          'Tidak dapat menampilkan @path:\n@error',
      LocaleKeys.navigatorCouldNotListMountedLocations:
          'Tidak dapat membaca lokasi mount: @error',
      LocaleKeys.navigatorNoMediaInFolder:
          'Tidak ada file media yang didukung di folder ini.',
      LocaleKeys.navigatorAddedFilesToPlaylist:
          '@count file media ditambahkan ke daftar putar.',
      LocaleKeys.navigatorCouldNotOpenFile: 'Tidak dapat membuka @file: @error',
      LocaleKeys.navigatorMediaUrl: 'URL Media',
      LocaleKeys.navigatorOpen: 'Buka',
      LocaleKeys.navigatorNoSavedNavigators:
          'Tidak ada penjelajah URL atau jarak jauh yang tersimpan.',
      LocaleKeys.navigatorNoAlbumItems: 'Tidak ada item di album ini.',
      LocaleKeys.navigatorCouldNotOpenUrl: 'Tidak dapat membuka URL: @error',
      LocaleKeys.navigatorSettings: 'Pengaturan Penjelajah',
      LocaleKeys.navigatorHomeFolder: 'Folder beranda',
      LocaleKeys.navigatorHomeFolderHint:
          'Kosongkan untuk menggunakan folder beranda sistem.',
      LocaleKeys.navigatorSidebarWidth: 'Lebar panel navigasi',
      LocaleKeys.navigatorOpacity: 'Opasitas jendela',
      LocaleKeys.navigatorFontScale: 'Ukuran teks',
      LocaleKeys.navigatorQuickLocations: 'Lokasi cepat',
      LocaleKeys.navigatorShowSearch: 'Tampilkan pencarian file',
      LocaleKeys.navigatorMountedLocations: 'Lokasi terpasang dan jaringan',
      LocaleKeys.navigatorSections: 'Bagian Navigator',
      LocaleKeys.navigatorImagePreviewOnHover:
          'Pratinjau gambar saat diarahkan',
      LocaleKeys.navigatorListView: 'Daftar',
      LocaleKeys.navigatorTileView: 'Ubin',
      LocaleKeys.navigatorDetailsView: 'Detail',
      LocaleKeys.navigatorThumbnailView: 'Miniatur',
      LocaleKeys.navigatorView: 'Tampilan file',
      LocaleKeys.navigatorFolderItem: 'Folder',
      LocaleKeys.navigatorWindowSize: 'Ukuran jendela',
      LocaleKeys.navigatorWindowSizeAutomatic: 'Otomatis',
      LocaleKeys.navigatorWindowSizeFullscreen: 'Layar penuh',
      LocaleKeys.navigatorWindowSizeCustom: 'Kustom',
      LocaleKeys.navigatorCustomSizePercent: 'Ukuran kustom',
      LocaleKeys.navigatorBackgroundColor: 'Warna latar Navigator',
      LocaleKeys.navigatorSidebarColor: 'Warna panel navigasi',
      LocaleKeys.navigatorTextColor: 'Warna teks Navigator',
      LocaleKeys.navigatorSecondaryTextColor: 'Warna teks sekunder Navigator',
      LocaleKeys.navigatorFontFamily: 'Keluarga font',
      LocaleKeys.navigatorFontFamilyHint:
          'Kosongkan untuk font default aplikasi; masukkan font yang terpasang di sistem.',
      LocaleKeys.navigatorChooseHomeFolder: 'Pilih folder beranda',
      LocaleKeys.navigatorCouldNotChooseFolder:
          'Tidak dapat memilih folder: @error',
      LocaleKeys.navigatorUseSystemHome: 'Gunakan folder beranda sistem',
      LocaleKeys.navigatorSettingsSaved: 'Pengaturan penjelajah disimpan.',
      LocaleKeys.navigatorSettingsSaveFailed:
          'Tidak dapat menyimpan pengaturan penjelajah: @error',
      LocaleKeys.subtitleBold: 'Tebal',
      LocaleKeys.subtitleItalic: 'Miring',
      LocaleKeys.subtitleUnderline: 'Garis bawah',
      LocaleKeys.subtitleStrikethrough: 'Coret',
      LocaleKeys.subtitleLetterSpacing: 'Jarak antarhuruf',
      LocaleKeys.subtitleLetterSpacingHelp:
          'Atur jarak tambahan antarhuruf dalam piksel logis.',
      LocaleKeys.subtitleStyleBackendHelp:
          'Gaya berlaku untuk subtitle mpv dan teks langsung hasil transkripsi. Subtitle bawaan backend lain mungkin tidak menerapkan pengaturan ini.',
      LocaleKeys.aboutViewOnGitHub: 'Lihat di GitHub',
      LocaleKeys.aboutVersion: 'Versi %s',
      LocaleKeys.aboutPlatform: 'Platform',
      LocaleKeys.aboutDartRuntime: 'Runtime Dart',
      LocaleKeys.aboutViewLicense: 'Lisensi',
      LocaleKeys.aboutCopyInfo: 'Salin info aplikasi',
    });
}
