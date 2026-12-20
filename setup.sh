set -e
mkdir -p www assets
cp index.html www/index.html
cp icon.png assets/icon-only.png
npx cap add android
npx capacitor-assets generate --android --iconBackgroundColor '#ffffff' --iconBackgroundColorDark '#ffffff'
npx cap sync android

python3 - <<'PY'
import re
m='android/app/src/main/AndroidManifest.xml'
s=open(m).read()
s=re.sub(r'\s*<uses-permission android:name="android.permission.INTERNET"\s*/>','',s)
perms=''.join('    <uses-permission android:name="android.permission.%s" />\n'%p for p in
 ['CAMERA','RECORD_AUDIO','ACCESS_FINE_LOCATION','ACCESS_COARSE_LOCATION','POST_NOTIFICATIONS'])
s=s.replace('</manifest>',perms+'</manifest>')
open(m,'w').write(s)
g='android/app/build.gradle'
t=open(g).read()
t=re.sub(r'versionCode \d+','versionCode 388',t)
t=re.sub(r'versionName "[^"]*"','versionName "38.8"',t)
open(g,'w').write(t)
PY

cat > android/app/src/main/java/com/leafdustbin/app/MainActivity.java <<'J'
package com.leafdustbin.app;

import android.Manifest;
import android.os.Bundle;
import android.view.WindowManager;
import androidx.core.app.ActivityCompat;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        // Screenshot / screen recording block
        getWindow().setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE);
        // Ask permissions on first launch
        ActivityCompat.requestPermissions(this, new String[]{
            Manifest.permission.CAMERA,
            Manifest.permission.RECORD_AUDIO,
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION,
            Manifest.permission.POST_NOTIFICATIONS
        }, 1);
    }
}
J

cd android
chmod +x gradlew
./gradlew assembleDebug
