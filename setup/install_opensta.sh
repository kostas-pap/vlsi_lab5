#!/usr/bin/env bash
# Install build dependencies first; see INSTALL.md. No sudo in this script.
# Run once per lab image, not once per design. Requires network access to GitHub.
set -euo pipefail
cd "$(dirname "$0")/.."
prefix="$PWD/tools/opensta"
sources="$PWD/tools/src"
jobs=${JOBS:-2}
cudd_rev=f54f533303640afd5dbe47a05ebeabb3066f2a25
sta_rev=a50641666c6e2fd19ff0226f9b6300d876bf8613
mkdir -p "$sources" "$prefix/bin"

fetch_revision() {
    local name=$1 url=$2 revision=$3
    if [[ ! -d "$sources/$name/.git" ]]; then
        git init "$sources/$name"
        git -C "$sources/$name" remote add origin "$url"
        git -C "$sources/$name" fetch --depth 1 origin "$revision"
        git -C "$sources/$name" checkout --detach FETCH_HEAD
    fi
    if [[ $(git -C "$sources/$name" rev-parse HEAD) != "$revision" ]]; then
        echo "Unexpected revision in $sources/$name; use a fresh tools/src directory." >&2
        exit 1
    fi
}
fetch_revision cudd https://github.com/cuddorg/cudd.git "$cudd_rev"
fetch_revision OpenSTA https://github.com/The-OpenROAD-Project/OpenSTA.git "$sta_rev"

(
    cd "$sources/cudd"
    # Regenerate autotools files so checkout timestamps do not require an old
    # automake/aclocal version on current Ubuntu distributions.
    autoreconf -fi
    # Skip CUDD HTML generation, which can fail with newer Doxygen versions.
    ./configure --prefix="$prefix" ac_cv_prog_DOXYGEN=
    make -j"$jobs"
    make install
)
cmake -S "$sources/OpenSTA" -B "$sources/OpenSTA/build" \
    -DCUDD_DIR="$prefix" -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTS=OFF
cmake --build "$sources/OpenSTA/build" --parallel "$jobs"
install -m 755 "$sources/OpenSTA/build/sta" "$prefix/bin/sta"
"$prefix/bin/sta" -version
printf 'Installed OpenSTA at %s/bin/sta\n' "$prefix"
