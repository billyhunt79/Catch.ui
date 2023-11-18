#!/bin/sh

cd linux
wget https://archive.torproject.org/tor-package-archive/torbrowser/13.0.1/tor-expert-bundle-linux-x86_64-13.0.1.tar.gz -O tor.tar.gz
tar -xzf tor.tar.gz
cd ..

mkdir -p android/app/src/main/jniLibs/arm64-v8a
wget https://archive.torproject.org/tor-package-archive/torbrowser/13.0.3/tor-expert-bundle-android-aarch64-13.0.3.tar.gz -O tor-aarch64.tar.gz
mkdir tor-aarch64
tar -xzf tor-aarch64.tar.gz -C tor-aarch64
cp tor-aarch64/tor/libTor.so android/app/src/main/jniLibs/arm64-v8a/libtor.so
chmod a+x android/app/src/main/jniLibs/arm64-v8a/libtor.so
rm -r tor-aarch64

mkdir -p android/app/src/main/jniLibs/armeabi-v7a
wget https://archive.torproject.org/tor-package-archive/torbrowser/13.0.3/tor-expert-bundle-android-armv7-13.0.3.tar.gz -O tor-armv7.tar.gz
mkdir tor-armv7
tar -xzf tor-armv7.tar.gz -C tor-armv7
cp tor-armv7/tor/libTor.so android/app/src/main/jniLibs/armeabi-v7a/libtor.so
chmod a+x android/app/src/main/jniLibs/armeabi-v7a/libtor.so
rm -r tor-armv7