#!/bin/sh
set -e
J=/usr/lib/android-sdk/platforms/android-23/android.jar
cd "$(dirname "$0")"
rm -rf obj; mkdir -p obj assets
python3 mobile.py
javac --release 8 -cp $J -d obj java/ar/sextoset/MainActivity.java
dalvik-exchange --dex --output=classes.dex obj
aapt package -f -M AndroidManifest.xml -S res -A assets -I $J -F u.apk
aapt add u.apk classes.dex
zipalign -f 4 u.apk a.apk
[ -f sextoset.keystore ] || echo "AVISO: falta sextoset.keystore; se crea una firma NUEVA que no actualiza la app instalada"
[ -f sextoset.keystore ] || keytool -genkeypair -keystore sextoset.keystore -alias sexto -storepass sextoset1 -keypass sextoset1 -keyalg RSA -keysize 2048 -validity 10000 -dname CN=SextoSet
apksigner sign --ks sextoset.keystore --ks-pass pass:sextoset1 --out SextoSet.apk a.apk
apksigner verify SextoSet.apk
