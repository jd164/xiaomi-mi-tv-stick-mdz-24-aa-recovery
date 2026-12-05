package pt.jd164.atalhonos;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.widget.Toast;

public class MainActivity extends Activity {

    private static final String NOS_PACKAGE = "pt.nos.iris.online";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        Intent launch = getPackageManager().getLaunchIntentForPackage(NOS_PACKAGE);
        if (launch == null) {
            Toast.makeText(this, "A app NOS TV não está instalada", Toast.LENGTH_LONG).show();
        } else {
            launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(launch);
        }
        finish();
    }
}
