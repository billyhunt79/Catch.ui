#!/bin/sh

VERSION=`cat LIBCWTCH-GO.version`
echo $VERSION

wget https://build.openprivacy.ca/libcwtch-go-$VERSION/cwtch.aar -O android/cwtch/cwtch.aar
wget https://build.openprivacy.ca/libcwtch-go-$VERSION/libCwtch.dll -O windows/libCwtch.dll
wget https://build.openprivacy.ca/libcwtch-go-$VERSION/libCwtch.so -O linux/libCwtch.so

