# ---- LUMEN Player 精简模式（方案 B+）----
# MPV_MINIMAL=ON 时：关闭 HTTP/3（ngtcp2/nghttp3），
# 因 shinchiro 的 OpenSSL 未编译 QUIC API，ngtcp2 无法构建。
# mpv 精简场景只需 http/https 播放，无需 HTTP/3。
if(MPV_MINIMAL)
    ExternalProject_Add(curl
        DEPENDS
            brotli
            libpsl
            openssl
            zlib
            zstd
        GIT_REPOSITORY https://github.com/curl/curl.git
        SOURCE_DIR ${SOURCE_LOCATION}
        GIT_CLONE_FLAGS "--filter=tree:0"
        GIT_CLONE_POST_COMMAND "sparse-checkout set --no-cone /* !tests !docs"
        UPDATE_COMMAND ""
        CONFIGURE_COMMAND ${EXEC} ${CMAKE_COMMAND} -H<SOURCE_DIR> -B<BINARY_DIR>
            -G Ninja
            -DCMAKE_BUILD_TYPE=Release
            -DCMAKE_TOOLCHAIN_FILE=${TOOLCHAIN_FILE}
            -DCMAKE_INSTALL_PREFIX=${MINGW_INSTALL_PREFIX}
            -DCMAKE_FIND_ROOT_PATH=${MINGW_INSTALL_PREFIX}
            -DBUILD_SHARED_LIBS=OFF
            -DBUILD_STATIC_LIBS=ON
            -DBUILD_STATIC_CURL=ON
            -DBUILD_LIBCURL_DOCS=OFF
            -DBUILD_EXAMPLES=OFF
            -DBUILD_MISC_DOCS=OFF
            -DCURL_CA_NATIVE=ON
            -DCURL_BROTLI=ON
            -DCURL_USE_LIBPSL=ON
            -DCURL_USE_LIBSSH=OFF
            -DCURL_USE_LIBSSH2=OFF
            -DCURL_USE_OPENSSL=ON
            -DCURL_ZSTD=ON
            -DENABLE_ARES=OFF
            -DCURL_DISABLE_ARES=ON
            -DENABLE_CURL_MANUAL=OFF
            -DENABLE_UNICODE=ON
            -DENABLE_THREADED_RESOLVER=ON
            -DUSE_NGHTTP2=OFF
            -DUSE_NGHTTP3=OFF
            -DUSE_NGTCP2=OFF
            -DUSE_WIN32_IDN=ON
            -DUSE_WINDOWS_SSPI=ON
            -DUSE_ECH=OFF
            -DUSE_HTTPSRR=OFF
            -DUSE_SSLS_EXPORT=ON
            -DUSE_PROXY_HTTP3=OFF
            -DCURL_USE_PKGCONFIG=ON
            -DCMAKE_DISABLE_FIND_PACKAGE_Perl=ON
            "-DCMAKE_C_FLAGS='-lz -lbrotlienc -lbrotlidec -lbrotlicommon -lzstd -lcrypt32 -lsecur32'"
        BUILD_COMMAND ${EXEC} ninja -C <BINARY_DIR>
        INSTALL_COMMAND ${EXEC} ninja -C <BINARY_DIR> install
        LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
    )
else()
    ExternalProject_Add(curl
        DEPENDS
            brotli
            c-ares
            libpsl
            libssh
            ngtcp2
            nghttp2
            nghttp3
            openssl
            zlib
            zstd
        GIT_REPOSITORY https://github.com/curl/curl.git
        SOURCE_DIR ${SOURCE_LOCATION}
        GIT_CLONE_FLAGS "--filter=tree:0"
        GIT_CLONE_POST_COMMAND "sparse-checkout set --no-cone /* !tests !docs"
        PATCH_COMMAND ${EXEC} git am --3way ${CMAKE_CURRENT_SOURCE_DIR}/curl-*.patch
        UPDATE_COMMAND ""
        CONFIGURE_COMMAND ${EXEC} ${CMAKE_COMMAND} -H<SOURCE_DIR> -B<BINARY_DIR>
            -G Ninja
            -DCMAKE_BUILD_TYPE=Release
            -DCMAKE_TOOLCHAIN_FILE=${TOOLCHAIN_FILE}
            -DCMAKE_INSTALL_PREFIX=${MINGW_INSTALL_PREFIX}
            -DCMAKE_FIND_ROOT_PATH=${MINGW_INSTALL_PREFIX}
            -DBUILD_SHARED_LIBS=OFF
            -DBUILD_STATIC_LIBS=ON
            -DBUILD_STATIC_CURL=ON
            -DBUILD_LIBCURL_DOCS=OFF
            -DBUILD_EXAMPLES=OFF
            -DBUILD_MISC_DOCS=OFF
            -DCURL_CA_NATIVE=ON
            -DCURL_BROTLI=ON
            -DCURL_USE_LIBPSL=ON
            -DCURL_USE_LIBSSH=ON
            -DCURL_USE_LIBSSH2=OFF
            -DCURL_USE_OPENSSL=ON
            -DCURL_ZSTD=ON
            -DENABLE_ARES=ON
            -DENABLE_CURL_MANUAL=OFF
            -DENABLE_UNICODE=ON
            -DENABLE_THREADED_RESOLVER=ON
            -DUSE_NGHTTP2=ON
            -DUSE_NGHTTP3=ON
            -DUSE_NGTCP2=ON
            -DUSE_WIN32_IDN=ON
            -DUSE_WINDOWS_SSPI=ON
            -DUSE_ECH=ON
            -DUSE_HTTPSRR=ON
            -DUSE_SSLS_EXPORT=ON
            -DUSE_PROXY_HTTP3=ON
            -DCURL_USE_PKGCONFIG=ON
            -DCMAKE_DISABLE_FIND_PACKAGE_Perl=ON
            "-DCMAKE_C_FLAGS='-DNGHTTP3_STATICLIB -DNGHTTP2_STATICLIB -DNGTCP2_STATICLIB -lz -lbrotlienc -lbrotlidec -lbrotlicommon -lzstd -lcrypt32 -lsecur32'"
        BUILD_COMMAND ${EXEC} ninja -C <BINARY_DIR>
        INSTALL_COMMAND ${EXEC} ninja -C <BINARY_DIR> install
        LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
    )
endif()

force_rebuild_git(curl)
cleanup(curl install)
