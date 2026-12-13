#!/bin/bash
# Build the pinned charmvz-cpp revision and its three codec variants on a
# Grid'5000 Nancy node, for the Chapter 7 throughput rerun. Run inside an OAR
# job, never on the frontend. The toolchain is a conda-forge environment with
# the same package set as the Kabre one (/data/casch/tools/mkenv.sh).
set -eu
PIN=1443668
ROOT=$HOME/thesis-ch7
ENV=$ROOT/env
SRC=$ROOT/src-$PIN
B=$ROOT/builds-$PIN
cd "$ROOT"
echo "node $(hostname) $(date -Is) $(ldd --version | head -1)"

if [ ! -x "$ENV/bin/meson" ]; then
  mkdir -p "$ROOT/mamba"
  curl -sSL https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xj -C "$ROOT/mamba" bin/micromamba
  export MAMBA_ROOT_PREFIX=$ROOT/mamba
  "$ROOT/mamba/bin/micromamba" create -y -q -p "$ENV" -c conda-forge \
    "libarrow>=15" libparquet "spdlog>=1.15.3" "cli11>=2.5.0" zlib \
    meson ninja pkg-config "gxx_linux-64>=13" catch2 python pyarrow
fi
export PATH="$ENV/bin:$PATH" PKG_CONFIG_PATH="$ENV/lib/pkgconfig" CMAKE_PREFIX_PATH="$ENV"
export LD_LIBRARY_PATH="$ENV/lib:${LD_LIBRARY_PATH:-}"
export CC="$ENV/bin/x86_64-conda-linux-gnu-cc" CXX="$ENV/bin/x86_64-conda-linux-gnu-c++"
$CXX --version | head -1; meson --version
pkg-config --modversion arrow parquet
"$ENV/bin/python" -I -c "import pyarrow, sys; print('python', sys.version.split()[0], 'pyarrow', pyarrow.__version__)"

rm -rf "$SRC" "$B"; mkdir -p "$SRC" "$B"
sha256sum "$ROOT/charmvz-cpp-$PIN.tar.gz"
tar -xzf "$ROOT/charmvz-cpp-$PIN.tar.gz" -C "$SRC"

# The conda sysroot predates glibc 2.32, so linking may need the same
# __libc_single_threaded definition as on Kabre. It is used only if the plain
# build fails, and the output says which happened.
build() {  # build <name> <srcdir>
  rm -rf "$B/build-$1"
  if ! { meson setup "$B/build-$1" "$2" --buildtype=release && meson compile -C "$B/build-$1"; } > "$B/build-$1.log" 2>&1; then
    echo "$1: plain build failed, rebuilding with the glibc shim"
    $CXX -O2 -fPIC -c "$ROOT/glibc228_compat.cpp" -o "$B/glibc228_compat.o"
    rm -rf "$B/build-$1"
    LDFLAGS="$B/glibc228_compat.o" meson setup "$B/build-$1" "$2" --buildtype=release > "$B/build-$1.log" 2>&1
    meson compile -C "$B/build-$1" >> "$B/build-$1.log" 2>&1
  fi
  sha256sum "$B/build-$1/charmvz"
}

build pinned "$SRC"
meson test -C "$B/build-pinned" 2>&1 | grep -E '^ *[0-9]+/[0-9]+ |^(Ok|Fail):' || true

for v in uncompressed snappy zstd9; do
  d=$B/src-$v
  rm -rf "$d"; cp -a "$SRC" "$d"
  case $v in
    uncompressed) sed -i 's/kDefaultCompression = parquet::Compression::ZSTD/kDefaultCompression = parquet::Compression::UNCOMPRESSED/' "$d/src/parquet_writer.h" ;;
    snappy)       sed -i 's/kDefaultCompression = parquet::Compression::ZSTD/kDefaultCompression = parquet::Compression::SNAPPY/' "$d/src/parquet_writer.h" ;;
    zstd9)        sed -i 's/compression(compression)->build()/compression(compression)->compression_level(9)->build()/' "$d/src/parquet_writer.cpp" ;;
  esac
  diff -ru "$SRC/src" "$d/src" > "$B/codec-$v.patch" || true
  test -s "$B/codec-$v.patch"
  build "$v" "$d"
done
"$B/build-pinned/charmvz" --help | head -3
df -hT /tmp | tail -1; nproc; free -g | head -2
echo BUILD_OK
