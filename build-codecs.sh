#!/usr/bin/env bash
# Build the small FFmpeg 4.4 set Proton needs to show the game's H.264 videos.
# Installs only into ~/.local/share/rok-linux/codecs; delete that folder to undo.
set -euo pipefail
V=ffmpeg-4.4.9 SHA=c85dc1f9f35c34bcd1bbba3fdbb44ece296e13769f822534b28b7b1c7be302a1
OUT="${ROK_CODECS:-${XDG_DATA_HOME:-$HOME/.local/share}/rok-linux/codecs}"
T=$(mktemp -d); trap 'rm -rf -- "$T"' EXIT; cd "$T"
curl -fSL -o "$V.tar.xz" "https://ffmpeg.org/releases/$V.tar.xz"
echo "$SHA  $V.tar.xz" | sha256sum -c -
tar xf "$V.tar.xz"; cd "$V"
asm=(); command -v nasm >/dev/null || asm=(--disable-x86asm)
./configure --prefix="$T/out" "${asm[@]}" --disable-autodetect --disable-programs --disable-doc --disable-debug \
  --disable-static --enable-shared --disable-network --disable-devices --disable-everything \
  --enable-decoder='h264,hevc,aac,mp3,vorbis,flac,vp8,vp9,mpeg4,pcm*' \
  --enable-parser='h264,hevc,aac,mpegaudio,vp8,vp9,vorbis,flac,mpeg4video' \
  --enable-demuxer='mov,matroska,aac,mp3,ogg,flac,wav,avi' --enable-bsf='*' --enable-protocol=file
make -j"$(nproc)"; make install
mkdir -p "$OUT"
for l in avutil.so.56 swresample.so.3 swscale.so.5 avcodec.so.58 avformat.so.58 avfilter.so.7; do cp -L "$T/out/lib/lib$l" "$OUT/"; done
echo "Done: $OUT"
