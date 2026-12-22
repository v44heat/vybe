#!/usr/bin/env bash
# Run once from mobile/. flutter create keeps the files that already exist.
set -e
flutter create --platforms=android --org com.vybe --project-name events .
flutter pub add flutter_riverpod go_router dio flutter_secure_storage
cp -r branding/res/. android/app/src/main/res/
M=android/app/src/main/AndroidManifest.xml
sed -i.bak 's/android:label="[^"]*"/android:label="VYBE"/' $M
grep -q 'permission.INTERNET' $M || sed -i.bak 's|<application|<uses-permission android:name="android.permission.INTERNET"/>\n    <application|' $M
rm $M.bak
# Plain HTTP is allowed in debug builds only
cat > android/app/src/debug/AndroidManifest.xml <<'X'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET"/>
    <application android:usesCleartextTraffic="true"/>
</manifest>
X
