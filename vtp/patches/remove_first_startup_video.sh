#!/usr/bin/env bash
# PATCHNAME: Remove first startup introduction video
# shellcheck disable=SC1091
. "$DIRPATH"/common.sh

rm -f 'vtpapk/vtpapk_unpacked/res/raw/src_video_intro.mp4'

sed -i 's|<public type="raw" name="src_video_intro" id="0x7f12000b" />||g' 'vtpapk/vtpapk_unpacked/res/values/public.xml'
