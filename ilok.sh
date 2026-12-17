#!/usr/bin/env bash
[ $# -eq 1 ] || {
    echo "usage: [WINEPREFIX=<prefix>] $0 LicenseSupport.exe" >&2
    exit 1
}
[ -f "$1" ] || {
    echo "ERROR: provide a valid path to LicenseSupport.exe" >&2
    exit 1
}
command -v wine >/dev/null 2>&1 || {
    echo "ERROR: wine must be installed" >&2
    exit 1
}

prefix=${WINEPREFIX:-$HOME/.wine}
dir=$(mktemp -d "$prefix/drive_c/windows/temp/ilok.XXXXXX") || exit 1
win="C:\\windows\\temp\\${dir##*/}"
trap 'rm -rf "$dir"' EXIT

# the installer will fail, capture the files before they're deleted
wine "$1" /quiet &
while kill -0 $! 2>/dev/null; do
    find "$prefix/drive_c/ProgramData/Package Cache" -type f -exec ln -t "$dir" {} + 2>/dev/null
    sleep 0.02
done

# Patch the installer
# * Wine reports .NET's `Environment.OSVersion` major version as 6, iLok requires >= 10, setting
#   UILevel to 3 and forcing `COMPATIBLE_OS_VERSION` to True bypasses the check.
# * Wine's `QueryServiceConfig2W` doesn't support `SERVICE_CONFIG_FAILURE_ACTIONS`, setting
#   `VersionNT` <= 400 bypasses the check.
cat >"$dir/install.vbs" <<VBS
Set installer = CreateObject("WindowsInstaller.Installer")
installer.UILevel = 3
Set session = installer.OpenPackage("$win\LicenseSupport.msi")
session.Property("COMPATIBLE_OS_VERSION") = "True"
session.Property("VersionNT") = "400"
If session.DoAction("INSTALL") = 1 Then CreateObject("Scripting.FileSystemObject").CreateTextFile "$win\ok"
VBS

# kill the PACE service if it's running or the install will fail
wine taskkill /F /IM LDSvc.exe >/dev/null 2>&1 || true
wine wscript "$win\\install.vbs"
[ -f "$dir/ok" ] &&
    echo -e "\033[0;32miLok Manager installed\033[0m" ||
    {
        echo -e "\033[0;33miLok Manager install failed\033[0m"
        exit 1
    }
