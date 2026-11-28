/// Credenciales de tu proyecto de Supabase.
///
/// Cómo llenarlas:
///   1. Entra a https://supabase.com y crea un proyecto (gratis).
///   2. Ve a "Project Settings" (ícono de engrane) → "API".
///   3. Copia "Project URL" y pégalo abajo en [supabaseUrl].
///   4. Copia la llave "anon public" y pégala en [supabaseAnonKey].
///
/// La "anon key" NO es secreta en el sentido de una contraseña: está
/// pensada para ir dentro de apps públicas (se protege con las políticas
/// de RLS que están en supabase/esquema.sql, no ocultándola).
library;

class SupabaseConfig {
  SupabaseConfig._();

  static const String supabaseUrl = 'https://zairougvkgzibqoslauw.supabase.co';

  static const String supabaseAnonKey = 'sb_publishable_pBQVj7ZdGKcQlsKuduPn9A_p-Ly4Iw2';
}
