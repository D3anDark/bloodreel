#!/bin/sh
# Installs the Blood compiler into $1: blood.sh DIR
set -eu
version=0.0.19
case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) target=linux-x86_64 sum=1ed9c1a22f26a5de04901a0cd2ac4e5dc86fc74dc1151231d30cc01f88a1b9c8 ;;
    Darwin-arm64) target=macos-arm64 sum=7cbb55dae59d7224e2d1fb1c6a204a4d360105c258f7a8a0e463637ced922128 ;;
    *) echo "no Blood compiler for this system" >&2; exit 1 ;;
esac
mkdir -p "$1"
curl -fsSL --retry 3 -o "$1/blood.tar.gz" "https://github.com/anomalyco/blood/releases/download/v$version/blood-$version-$target.tar.gz"
echo "$sum  $1/blood.tar.gz" | shasum -a 256 -c -
tar -xzf "$1/blood.tar.gz" -C "$1"
rm "$1/blood.tar.gz"
"$1/blood" --version
