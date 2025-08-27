#!/usr/bin/env bash
# PATCHNAME: Remove first startup introduction video
# shellcheck disable=SC1091
. "$DIRPATH"/common.sh

rm -f 'vtpapk/vtpapk_unpacked/res/raw/src_video_intro.mp4'
