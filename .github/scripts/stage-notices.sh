#!/bin/bash
# Copy the license notices that ship beside a release client into the artifact directory.
# bgfx, bx and bimg are fetched into the build directory, so their notices are read from there.
set -euo pipefail

dest="${1:?artifact directory}"
build="${2:-build}"
bgfx="${build}/_deps/bgfx-src"
bx="${build}/_deps/bx-src"
bimg="${build}/_deps/bimg-src"
mkdir -p "${dest}/OpenTS_THIRD_PARTY_LICENSES"
cp LICENSE.md THIRD_PARTY_NOTICES.md "${dest}/"
cp "${bgfx}/LICENSE" "${dest}/OpenTS_THIRD_PARTY_LICENSES/bgfx.txt"
cp "${bx}/LICENSE" "${dest}/OpenTS_THIRD_PARTY_LICENSES/bx.txt"
cp "${bimg}/LICENSE" "${dest}/OpenTS_THIRD_PARTY_LICENSES/bimg.txt"
cp "${bgfx}/3rdparty/directx-headers/LICENSE" "${dest}/OpenTS_THIRD_PARTY_LICENSES/directx-headers.txt"
cp "${bimg}/3rdparty/astc-encoder/LICENSE.txt" "${dest}/OpenTS_THIRD_PARTY_LICENSES/astc-encoder.txt"
cp thirdparty/licenses/khronos-opengl.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/khronos-opengl.txt"
cp thirdparty/miniaudio/LICENSE "${dest}/OpenTS_THIRD_PARTY_LICENSES/miniaudio.txt"
cp thirdparty/licenses/stb-vorbis.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/stb-vorbis.txt"
cp thirdparty/licenses/lzo.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/lzo.txt"
cat thirdparty/musl/COPYRIGHT thirdparty/licenses/musl-fdlibm.txt \
    > "${dest}/OpenTS_THIRD_PARTY_LICENSES/musl.txt"
cat thirdparty/licenses/khronos-vulkan-notice.txt \
    "${bimg}/3rdparty/astc-encoder/LICENSE.txt" \
    > "${dest}/OpenTS_THIRD_PARTY_LICENSES/khronos-vulkan.txt"
cp thirdparty/RmlUi/LICENSE.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/rmlui.txt"
cp thirdparty/RmlUi/Include/RmlUi/Core/Containers/LICENSE.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/rmlui-containers.txt"
cat thirdparty/freetype/LICENSE.TXT thirdparty/freetype/docs/FTL.TXT \
    > "${dest}/OpenTS_THIRD_PARTY_LICENSES/freetype.txt"
cp thirdparty/licenses/freetype-zlib.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/zlib.txt"
cp thirdparty/imgui/LICENSE.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/dear-imgui.txt"
cp thirdparty/licenses/stb-imgui.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/stb-imgui.txt"
cp thirdparty/licenses/stb-image.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/stb-image.txt"
cp "${bimg}/3rdparty/tinyexr/deps/miniz/LICENSE" "${dest}/OpenTS_THIRD_PARTY_LICENSES/miniz.txt"
cp thirdparty/SDL/LICENSE.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/sdl.txt"
cp thirdparty/SDL/src/video/yuv2rgb/LICENSE "${dest}/OpenTS_THIRD_PARTY_LICENSES/yuv2rgb.txt"
cp thirdparty/licenses/sdl-fdlibm.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/fdlibm.txt"
cp ui/OFL.txt "${dest}/OpenTS_THIRD_PARTY_LICENSES/arimo.txt"
