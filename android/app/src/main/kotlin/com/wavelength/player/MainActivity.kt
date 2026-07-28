package com.wavelength.player

import com.ryanheise.audioservice.AudioServiceFragmentActivity

// just_audio_background (via audio_service) drives background playback
// through its own FlutterEngine, which requires the host Activity to route
// through AudioServicePlugin.getFlutterEngine() rather than the default
// FlutterActivity engine lifecycle.
class MainActivity : AudioServiceFragmentActivity()
