package bo.com.studio94.radio

import io.flutter.app.FlutterApplication
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor

class MainApplication : FlutterApplication() {
    lateinit var flutterEngine: FlutterEngine
    
    override fun onCreate() {
        super.onCreate()
        
        // Crear y cachear el FlutterEngine
        flutterEngine = FlutterEngine(this)
        
        // Cachear el engine con un ID
        FlutterEngineCache
            .getInstance()
            .put("studio94_engine", flutterEngine)
    }
}

