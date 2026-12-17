/// Supabase connection settings, injected at build/run time.
///
/// The dashboard only ever receives the project URL and the publishable
/// (anon) key, via `--dart-define` -- never hard-coded, and never the
/// service-role/secret key. Row level security plus the `is_admin`
/// column are what protect the data; see `supabase/migrations/`.
///
/// ```powershell
/// flutter run -d chrome --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-key>
/// ```
///
/// Without both defines the app opens on a setup screen instead of
/// crashing.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
