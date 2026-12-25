#!/usr/bin/env python3
"""Додає deep link зі схемою `library://app/...` до платформних файлів.

Запускається після `flutter create .` (локально й у CI). Скрипт ідемпотентний:
повторний запуск нічого не дублює.
"""
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent

ANDROID = ROOT / "android/app/src/main/AndroidManifest.xml"
ANDROID_FILTER = """
            <!-- Deep link: library://app/catalog/book/<id> -->
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="library" android:host="app" />
            </intent-filter>
"""

IOS = ROOT / "ios/Runner/Info.plist"
IOS_BLOCK = """	<key>FlutterDeepLinkingEnabled</key>
	<true/>
	<key>CFBundleURLTypes</key>
	<array>
		<dict>
			<key>CFBundleTypeRole</key>
			<string>Editor</string>
			<key>CFBundleURLName</key>
			<string>ua.edu.student.libraryRouter</string>
			<key>CFBundleURLSchemes</key>
			<array>
				<string>library</string>
			</array>
		</dict>
	</array>
"""


def patch_android() -> None:
    if not ANDROID.exists():
        sys.exit(f"немає {ANDROID}: спочатку виконайте flutter create .")
    text = ANDROID.read_text(encoding="utf-8")
    if 'android:scheme="library"' in text:
        print("AndroidManifest.xml: вже налаштовано")
        return
    marker = "</activity>"
    index = text.index(marker)  # перша activity - MainActivity
    text = text[:index].rstrip() + "\n" + ANDROID_FILTER + "        " + text[index:]
    ANDROID.write_text(text, encoding="utf-8")
    print("AndroidManifest.xml: додано intent-filter")


def patch_ios() -> None:
    if not IOS.exists():
        sys.exit(f"немає {IOS}: спочатку виконайте flutter create .")
    text = IOS.read_text(encoding="utf-8")
    if "CFBundleURLTypes" in text:
        print("Info.plist: вже налаштовано")
        return
    marker = "</dict>\n</plist>"
    index = text.rindex(marker)
    text = text[:index] + IOS_BLOCK + text[index:]
    IOS.write_text(text, encoding="utf-8")
    print("Info.plist: додано CFBundleURLTypes")


if __name__ == "__main__":
    patch_android()
    patch_ios()
