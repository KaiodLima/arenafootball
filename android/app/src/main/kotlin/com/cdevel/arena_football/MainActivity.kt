package com.cdevel.arena_football

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity: FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Recorte do atleta nas artes (canal `arena/background_remover`).
        BackgroundRemoverPlugin.register(flutterEngine)
    }
}
