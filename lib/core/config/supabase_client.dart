import 'package:supabase_flutter/supabase_flutter.dart';

/// Acceso rápido al cliente de Supabase ya inicializado en main().
SupabaseClient get supabase => Supabase.instance.client;
