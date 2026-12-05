package pt.jd164.limparmemoria;

import android.app.Activity;
import android.app.ActivityManager;
import android.content.ComponentName;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.os.Bundle;
import android.os.Handler;
import android.provider.Settings;
import android.text.TextUtils;
import android.widget.Toast;

import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public class MainActivity extends Activity {

    // Killing these breaks casting, voice, the remote or the keyboard.
    private static final Set<String> PROTECTED = new HashSet<>(Arrays.asList(
            "com.google.android.apps.mediashell",
            "com.google.android.gms",
            "com.google.android.gsf",
            "com.google.android.katniss",
            "com.google.android.speech.pumpkin",
            "com.google.android.tv.remote.service",
            "com.google.android.inputmethod.latin",
            "com.android.bluetooth",
            "com.android.systemui",
            "com.droidlogic",
            "mitv.service"
    ));

    private static final long SETTLE_DELAY_MS = 1500;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        final ActivityManager am = (ActivityManager) getSystemService(ACTIVITY_SERVICE);
        final long before = availableMb(am);

        Set<String> skip = new HashSet<>(PROTECTED);
        skip.add(getPackageName());
        addHomePackages(skip);
        addPackagesFromSetting(skip, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES);
        addPackagesFromSetting(skip, Settings.Secure.ENABLED_INPUT_METHODS);

        int count = 0;
        for (String pkg : launchablePackages()) {
            if (skip.contains(pkg)) continue;
            am.killBackgroundProcesses(pkg);
            count++;
        }

        final int checked = count;
        new Handler().postDelayed(new Runnable() {
            @Override
            public void run() {
                long freed = Math.max(0, availableMb(am) - before);
                String msg = "Memória libertada: " + freed + " MB\n"
                        + "RAM disponível: " + availableMb(am) + " MB\n"
                        + "(" + checked + " apps verificadas)";
                Toast.makeText(MainActivity.this, msg, Toast.LENGTH_LONG).show();
                finish();
            }
        }, SETTLE_DELAY_MS);
    }

    private static long availableMb(ActivityManager am) {
        ActivityManager.MemoryInfo info = new ActivityManager.MemoryInfo();
        am.getMemoryInfo(info);
        return info.availMem / (1024 * 1024);
    }

    private Set<String> launchablePackages() {
        PackageManager pm = getPackageManager();
        Set<String> pkgs = new HashSet<>();
        for (String category : new String[]{Intent.CATEGORY_LAUNCHER, Intent.CATEGORY_LEANBACK_LAUNCHER}) {
            Intent intent = new Intent(Intent.ACTION_MAIN).addCategory(category);
            for (ResolveInfo ri : pm.queryIntentActivities(intent, 0)) {
                pkgs.add(ri.activityInfo.packageName);
            }
        }
        return pkgs;
    }

    private void addHomePackages(Set<String> skip) {
        Intent home = new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME);
        List<ResolveInfo> homes = getPackageManager().queryIntentActivities(home, 0);
        for (ResolveInfo ri : homes) {
            skip.add(ri.activityInfo.packageName);
        }
    }

    private void addPackagesFromSetting(Set<String> skip, String key) {
        String value = Settings.Secure.getString(getContentResolver(), key);
        if (TextUtils.isEmpty(value)) return;
        for (String entry : value.split(":")) {
            ComponentName cn = ComponentName.unflattenFromString(entry);
            if (cn != null) skip.add(cn.getPackageName());
        }
    }
}
