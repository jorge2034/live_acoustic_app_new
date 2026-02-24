package bo.com.studio94.radio

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun provideFlutterEngine(context: android.content.Context): FlutterEngine? {
        return (context.applicationContext as MainApplication).flutterEngine
    }
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // No llamar a super.configureFlutterEngine() para evitar registro duplicado
        // Los plugins ya están registrados en la Application
    }
}
