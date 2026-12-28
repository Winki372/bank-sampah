import 'package:supabase_flutter/supabase_flutter.dart';

/// Jalan pintas ke klien Supabase yang sudah di-initialize di main().
SupabaseClient get db => Supabase.instance.client;
