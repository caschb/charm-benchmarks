#!/bin/bash
#SBATCH --partition=kura
#SBATCH --nodes=1
#SBATCH --cpus-per-task=8
#SBATCH --time=0-00:45:00
#SBATCH --job-name=cvzbuild
#SBATCH --output=/data/casch/charm-stuff/rerun-ch7/build-%j.out
# Build charmvz-cpp at the pinned revision for the Chapter 7 rerun, plus three
# codec variants that differ from it only in the Parquet compression setting
# (for tab:ch7-compression). Toolchain and glibc shim as in
# /data/casch/tools/build-charmvz.sh; must run on a kura node.
set -eu
PIN=ecf5385bce58d377ac480006344dcd76d4296872
ROOT=/data/casch/charm-stuff/rerun-ch7
SRC=$ROOT/charmvz-cpp
ENV=/data/casch/tools/envs/charmvz
COMPAT_OBJ=/data/casch/tools/glibc228_compat.o
export PATH="$ENV/bin:$PATH" PKG_CONFIG_PATH="$ENV/lib/pkgconfig" CMAKE_PREFIX_PATH="$ENV"
export LD_LIBRARY_PATH="$ENV/lib:${LD_LIBRARY_PATH:-}"
export CC="$ENV/bin/x86_64-conda-linux-gnu-cc" CXX="$ENV/bin/x86_64-conda-linux-gnu-c++"
export LDFLAGS="$COMPAT_OBJ"

echo "node $(hostname) $(date -Is) $(ldd --version | head -1)"
$CXX --version | head -1; meson --version
pkg-config --modversion arrow parquet
test "$(git -C "$SRC" rev-parse HEAD)" = "$PIN"
test -z "$(git -C "$SRC" status --porcelain)"

build() {  # build <name> <srcdir>
  rm -rf "$ROOT/build-$1"
  meson setup "$ROOT/build-$1" "$2" --buildtype=release > "$ROOT/build-$1.log" 2>&1
  meson compile -C "$ROOT/build-$1" >> "$ROOT/build-$1.log" 2>&1
  sha256sum "$ROOT/build-$1/charmvz"
}

build pinned "$SRC"
meson test -C "$ROOT/build-pinned" 2>&1 | grep -E '^ *[0-9]+/[0-9]+ |^(Ok|Fail):' || true

# Codec variants: copies of the pinned tree with one setting changed.
for v in uncompressed snappy zstd9; do
  d=$ROOT/src-$v
  rm -rf "$d"; cp -a "$SRC" "$d"; rm -rf "$d/.git"
  case $v in
    uncompressed) sed -i 's/kDefaultCompression = parquet::Compression::ZSTD/kDefaultCompression = parquet::Compression::UNCOMPRESSED/' "$d/src/parquet_writer.h" ;;
    snappy)       sed -i 's/kDefaultCompression = parquet::Compression::ZSTD/kDefaultCompression = parquet::Compression::SNAPPY/' "$d/src/parquet_writer.h" ;;
    zstd9)        sed -i 's/compression(compression)->build()/compression(compression)->compression_level(9)->build()/' "$d/src/parquet_writer.cpp" ;;
  esac
  diff -ru "$SRC/src" "$d/src" > "$ROOT/codec-$v.patch" || true
  test -s "$ROOT/codec-$v.patch"
  build "$v" "$d"
done
"$ROOT/build-pinned/charmvz" --help | head -3
echo BUILD_OK
