#!/usr/bin/env bash
# PATCHNAME: Remove loading video animation 
# shellcheck disable=SC1091
. "$DIRPATH"/common.sh

rm -f 'vtpapk/vtpapk_unpacked/res/raw/splash.mp4'
rm -f 'vtpapk/vtpapk_unpacked/res/raw/splash_sw600.mp4'

