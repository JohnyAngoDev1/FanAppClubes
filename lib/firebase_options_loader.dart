import 'package:firebase_core/firebase_core.dart';
import 'firebase_options_sdquito.dart' as sdq;
import 'firebase_options_cuencajrs.dart' as cjr;

/// club: "sdquito" | "cuencajrs"
FirebaseOptions firebaseOptionsFor(String club) {
  switch (club) {
    case 'sdquito':
      return sdq.DefaultFirebaseOptions.currentPlatform;
    case 'cuencajrs':
      return cjr.DefaultFirebaseOptions.currentPlatform;
    default:
      return sdq.DefaultFirebaseOptions.currentPlatform;
  }
}
