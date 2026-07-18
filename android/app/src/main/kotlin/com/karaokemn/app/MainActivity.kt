package com.karaokemn.app

import io.flutter.embedding.android.FlutterFragmentActivity

// FlutterFragmentActivity (not FlutterActivity) is required by local_auth so the
// biometric prompt can attach to a FragmentActivity on Android.
class MainActivity: FlutterFragmentActivity() {
}
