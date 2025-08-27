#!/usr/bin/env bash
# PATCHNAME: Remove loading video animation 
# shellcheck disable=SC1091
. "$DIRPATH"/common.sh

rm -f 'vtpapk/vtpapk_unpacked/res/raw/splash.mp4'
rm -f 'vtpapk/vtpapk_unpacked/res/raw/splash_sw600.mp4'

sed -i 's|<public type="raw" name="splash" id="0x7f120007" />||g' 'vtpapk/vtpapk_unpacked/res/values/public.xml'
sed -i 's|<public type="raw" name="splash_sw600" id="0x7f120008" />||g' 'vtpapk/vtpapk_unpacked/res/values/public.xml'

