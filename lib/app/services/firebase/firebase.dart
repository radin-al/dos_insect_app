import 'package:dos_insect_app/app/services/firebase/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

class FirebaseService {
  static Future<void> init() async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
}
