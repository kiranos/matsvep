import 'dart:io';

void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml');
  if (!manifest.existsSync()) {
    throw StateError('Generate the Android platform files before configuring them.');
  }
  var xml = manifest.readAsStringSync();
  if (!xml.contains('android.permission.INTERNET')) {
    xml = xml.replaceFirst(
      '<application',
      '<uses-permission android:name="android.permission.INTERNET" />\n    <application',
    );
  }
  if (!xml.contains('android:usesCleartextTraffic="false"')) {
    xml = xml.replaceFirst(
      '<application',
      '<application android:usesCleartextTraffic="false"',
    );
  }
  manifest.writeAsStringSync(xml);
}
