
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static Future<void> init() async {
    await Supabase.initialize(
      url: 'https://ykukwznvmrlnsyurgecz.supabase.co',
    anonKey: 'sb_publishable_IMnQGv37Ub9ABzhXBrC7nw_94QiLHuy',
    );
  }
}
