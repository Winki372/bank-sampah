import 'db.dart';
import 'models.dart';

/// Query yang dipakai bersama oleh banyak halaman.
class Repo {
  static const _selSetoran =
      '*, jenis_sampah(nama), jadwal(tanggal,jam,area), '
      'nasabah:profiles!user_id(nama,no_hp,alamat)';

  static Future<List<JenisSampah>> jenisSampah() async {
    final r = await db
        .from('jenis_sampah')
        .select('*, kategori(nama,kelompok,ketentuan)')
        .eq('aktif', true)
        .order('nama');
    return r.map((e) => JenisSampah.fromJson(e)).toList();
  }

  static Future<List<Kategori>> kategori() async {
    final r = await db.from('kategori').select().order('nama');
    return r.map((e) => Kategori.fromJson(e)).toList();
  }

  static Future<List<Jadwal>> jadwal() async {
    final r = await db.from('jadwal').select().order('tanggal');
    return r.map((e) => Jadwal.fromJson(e)).toList();
  }

  /// Setoran milik nasabah yang sedang login.
  static Future<List<Setoran>> setoranSaya() async {
    final r = await db
        .from('setoran')
        .select(_selSetoran)
        .eq('user_id', db.auth.currentUser!.id)
        .order('tanggal', ascending: false);
    return r.map((e) => Setoran.fromJson(e)).toList();
  }

  /// Semua setoran (untuk petugas), boleh disaring per status.
  static Future<List<Setoran>> setoranSemua() async {
    final r = await db
        .from('setoran')
        .select(_selSetoran)
        .order('tanggal', ascending: false);
    return r.map((e) => Setoran.fromJson(e)).toList();
  }

  static Future<List<Pencairan>> pencairanSaya() async {
    final r = await db
        .from('pencairan')
        .select('*, nasabah:profiles!user_id(nama)')
        .eq('user_id', db.auth.currentUser!.id)
        .order('tanggal', ascending: false);
    return r.map((e) => Pencairan.fromJson(e)).toList();
  }

  static Future<List<Pencairan>> pencairanSemua() async {
    final r = await db
        .from('pencairan')
        .select('*, nasabah:profiles!user_id(nama)')
        .order('tanggal', ascending: false);
    return r.map((e) => Pencairan.fromJson(e)).toList();
  }

  static Future<int> saldo() async {
    final r = await db.rpc('get_saldo');
    return (r as num).toInt();
  }

  static Future<Profil> profilSaya() async {
    final r = await db
        .from('profiles')
        .select()
        .eq('id', db.auth.currentUser!.id)
        .single();
    return Profil.fromJson(r);
  }
}
