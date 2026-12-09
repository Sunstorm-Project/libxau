PKG_CODE="SSTxau"
VERSION="1.0.12"
URL="https://xorg.freedesktop.org/archive/individual/lib/libXau-1.0.12.tar.xz"
SHA256="74d0e4dfa3d39ad8939e99bda37f5967aba528211076828464d2777d477fc0fb"

build_libxau() {
    banner "Building: libXau ${VERSION}"
    local staging_destination="${STAGING}/libxau"
    rm -rf "$staging_destination" "${WORK}/libXau-${VERSION}"

    download "${URL}" "${SOURCES}/libXau-${VERSION}.tar.xz"
    verify_sha256 "${SOURCES}/libXau-${VERSION}.tar.xz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/libXau-${VERSION}.tar.xz"

    # Solaris 7 X11 headers live in /usr/openwin/include — tell configure
    # where to find xproto. Skip xorg-macros check (not needed at runtime).
    # ac_cv_file__usr_share_man_man7_attributes_7=no comes from sst-config.cache.
    std_cross_build libxau "${WORK}/libXau-${VERSION}" "$staging_destination" \
        --disable-static \
        XORG_MACROS_CFLAGS=" " \
        XORG_MACROS_LIBS=" " \
        XAU_CFLAGS="${COMMON_X11_CFLAGS}" \
        XAU_LIBS="${COMMON_X11_LDFLAGS}"

    # Stage for downstream (libxcb needs libXau)
    cp -rP "${staging_destination}${PREFIX}/lib"/libXau.* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/xau.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/libxau"
}
