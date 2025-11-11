#!/usr/bin/env bash
# vim: expandtab tabstop=4 shiftwidth=4

FILEPATH=$(readlink -f "$0")
DIRPATH=$(dirname "$FILEPATH")
export DIRPATH

# Initial startup
cd "$DIRPATH"
mkdir -p "$DIRPATH"/vtpapk
mkdir -p "$DIRPATH"/vtpout_apk
mkdir -p "$DIRPATH"/tools
clear

. "$DIRPATH/common.sh"



# Check if user is trying to run under WSL (Windows Subsystem for Linux)
# Removing this detection part might cause project development to be STOPPED, You've been warned !
if [ -f /proc/sys/fs/binfmt_misc/WSLInterop* ]; then
    echo "WSL is not allowed. Sorry."
    exit
fi

# Workaround for another WSL debian
if [ -f /proc/sys/fs/binfmt_misc/WSLInterop-late ]; then
    echo "WSL is not allowed. Sorry."
    exit
fi

# Check if user is running on an actual Linux environment
if uname -a | grep -i Linux ; then
    info "You have Linux environment :)"
fi

# Check if figlet exists or not
if command -v figlet ; then
    FIGLET=figlet
else
    warn "figlet not found, ignoring banner !"
    FIGLET=:
fi

# Check if java exists
info 'Checking if Java exists...'
if ! java -version ; then
    err "Java not found !!!"
    info "Please install Java for your Linux distribution ! "
    exit 127
fi

# Check if user runs on macOS environment
if [[ $OSTYPE == 'darwin'* ]]; then
    info "You have macOS environment, which is not supported !"
    exit
fi

COMMIT="$(git rev-parse --short HEAD)"
clear

download_tools() {
    apktool_link="https://bitbucket.org/iBotPeaches/apktool/downloads/apktool_2.12.0.jar"
    apkeditor_link="https://github.com/REAndroid/APKEditor/releases/download/V1.4.5/APKEditor-1.4.5.jar"
    uber_apksigner_link="https://github.com/patrickfav/uber-apk-signer/releases/download/v1.3.0/uber-apk-signer-1.3.0.jar"

    cd tools && rm -rf ./*.jar
    wget -q --show-progress -O apktool.jar "$apktool_link" || err "downloading apktool failed"
    wget -q --show-progress -O apkeditor.jar "$apkeditor_link" || err "downloading apkeditor failed"
    wget -q --show-progress -O apksign.jar "$uber_apksigner_link" || err "downloading uber_apksigner failed"

    cd .. 
}

is_unpacked() {
    [ -d "$DIRPATH"/vtpapk/vtpapk_unpacked ] || {
        err "[vtpapk_unpacked] not found ! Please unpack APK first !" ; return 127
    }
}

apktool_exist() {
    [ -f "$DIRPATH"/tools/apktool.jar ] || { err "apktool not found" ; return 127 ; }
}
apkeditor_exist() {
    [ -f "$DIRPATH"/tools/apkeditor.jar ] || { err "apkeditor not found" ; return 127 ; }
}
vtp_apk_exist() {
    ls "$DIRPATH"/vtpapk/*.apk >/dev/null 2>&1 || {
        err "No *.apk found in [vtp] folder, please copy apk to [vtp] folder !"
        err "If you got apkm/apks from APKMirror, use [Convert apks to apk] option !"
    }
}

unpack_vtp() {
    local - ; set -e
    { apktool_exist && vtp_apk_exist ; } || return 1
    rm -rf 'vtpapk/vtpapk_unpacked'
    java -jar tools/apktool.jar d vtpapk/*.apk -o vtpapk/vtpapk_unpacked -j"$(nproc)" || { err "Unpacking failed !" ; return 1 ; }
    info "Creating [vtp_info] folder..."
    mkdir 'vtpapk/vtpapk_unpacked/assets/vtp_info/'
    info "Removing unused libraries..."
    rm -rf 'vtpapk/vtpapk_unpacked/lib/x86'
    rm -rf 'vtpapk/vtpapk_unpacked/lib/x86_64'
}

repack_vtp() {
    { apktool_exist && is_unpacked ; } || return 1
    info "Repacking APK..."
    echo "Compiled by ViettelPost Patcher on $(uname -s -r) with commit $COMMIT at $(date). That's all xD" > 'vtpapk/vtpapk_unpacked/assets/vtp_info/vtpinfo.txt'
    (
        set -e
        java -jar tools/apktool.jar b vtpapk/vtpapk_unpacked -o vtpout_apk/ViettelPost_SelfPatched_unsigned.apk -j"$(nproc)"
        java -jar tools/apksign.jar -a vtpout_apk/ViettelPost_SelfPatched_unsigned.apk --ks pubkey/publicvtp.jks --ksAlias publicvtp --ksKeyPass public123 --ksPass public123 -o vtpout_apk/ 
        rm -f 'vtpout_apk/ViettelPost_SelfPatched_unsigned-aligned-signed.apk.idsig'
        rm -f 'vtpout_apk/ViettelPost_SelfPatched_unsigned.apk'
        mv 'vtpout_apk/ViettelPost_SelfPatched_unsigned-aligned-signed.apk' 'vtpout_apk/ViettelPost_SelfPatched.apk'
    ) && {
        good 'Completed! Repacked APK are saved as [vtpout_apk/ViettelPost_SelfPatched.apk] !!!'
        good 'If you are facing issues, report it on Telegram [@vtp_patch] or Disroot Forgejo : viettelpost-patch !!'
    } || err 'ERROR : Repacking failed !'
}

convert_apkm() {
    local - ; set -e
    ls "$DIRPATH"/vtpapk/*.apkm >/dev/null 2>&1 || {
        err "APKm missing, cannot continue !"
        return 1
    }
    apkeditor_exist
    info "Converting apkm to apk..."
    java -jar tools/apkeditor.jar m -i vtpapk/*.apkm
    mv vtpapk/*.apk vtpapk/ViettelPost.apk
    info 'Cleaning left over [apks] files...'
    rm -f vtpapk/*.apkm
    info "You probably can continue to unpack APK!"
}

run_patcher() {
    vtp_apk_exist && bash ./parse.sh && bash ./patch.sh
}

# Banner 
$FIGLET "ViettelPost Patcher"
echo --------------------------------------------------------------------
echo "Patching tool for ViettelPost app with React Native engine"
echo "Original APK must be inside [vtpapk] folder !"
echo --------------------------------------------------------------------
echo "Current commit : $COMMIT (vtp)"
echo "Source code : https://git.disroot.org/cuynu/viettelpost-patch.git"
echo "Made possible by Cuynu with love <3"
echo --------------------------------------------------------------------

# Main functions      
PS3='Please select options to continue : '
select opt in 'Pull latest commit' 'Unpack APK' 'Convert apkm to apk' 'Repack APK' 'Install patched app' 'Patch App' 'Launch ViettelPost' 'Force close ViettelPost' 'Clear ViettelPost app data' 'Clean patched app' 'Download tools' 'Exit'
do
    case "$opt" in
        'Download tools' )   download_tools ;;
        'Unpack APK' )       unpack_vtp ;;
        'Repack APK' )       repack_vtp ;;
        'Patch App' )        run_patcher ;;
        'Convert apkm to apk' ) convert_apkm ;;
        'Clear ViettelPost app data' )
            info "Clearing [com.viettel.ViettelPost] data..."
            adb shell pm clear com.viettel.ViettelPost
            adb shell am start -n com.viettel.ViettelPost/com.viettel.viettelpost.RNActivity.ReactNativeActivity
            # Recent changes
            adb shell am start -n com.viettel.ViettelPost/com.viettel.viettelpost.MainActivity
            info "Cleared !"
        ;;
    
        'Pull latest commit' )
            git pull origin vtp
            info "Please run patcher again !"
            exit
        ;;
        'Launch ViettelPost' )
            adb shell am start -n com.viettel.ViettelPost/com.viettel.viettelpost.RNActivity.ReactNativeActivity
            adb shell am start -n com.viettel.ViettelPost/com.viettel.viettelpost.MainActivity
        ;;
        'Force close ViettelPost' )
            adb shell am force-stop com.viettel.ViettelPost
        ;;
        'Clean patched app' )
            info "Cleaning, please wait..." 
            rm -f vtpapk/*.apk
            rm -f vtpout_apk/*.zip
            rm -f vtpapk/*.apk
            rm -f vtpapk/*.apks
            rm -rf vtpapk/vtpapk_unpacked
            info "Cleared !"
        ;;
        'Install patched app' ) 
            info "Installing, please wait..."
            adb install 'vtpout_apk/ViettelPost_SelfPatched.apk'
        ;;


        'Exit' ) exit ;;
    esac
done
