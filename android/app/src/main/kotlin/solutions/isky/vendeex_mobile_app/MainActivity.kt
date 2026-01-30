package solutions.isky.vendeex_mobile_app

import android.graphics.drawable.Drawable
import android.widget.ImageView
import androidx.annotation.NonNull
import io.flutter.embedding.android.DrawableSplashScreen
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.android.SplashScreen
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.GeneratedPluginRegistrant

class MainActivity: FlutterFragmentActivity() {
    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        // SplashScreen.show(this, true);// here
        GeneratedPluginRegistrant.registerWith(flutterEngine)
    }

    override fun provideSplashScreen(): SplashScreen? {
        val splash: Drawable = resources.getDrawable(R.drawable.launch_background)

        // Construct a DrawableSplashScreen with the loaded splash
        // Drawable and return it.

        // Construct a DrawableSplashScreen with the loaded splash
        // Drawable and return it.
        return DrawableSplashScreen(splash,ImageView.ScaleType.CENTER, 300)
    }
}
