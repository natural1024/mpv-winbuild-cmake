# ---- LUMEN Player 精简模式（方案 B+）----
option(MPV_MINIMAL "Build minimal mpv (LUMEN B+)" OFF)

if(MPV_MINIMAL)
    # 精简模式：关闭 lua/js/libarchive/dvdnav/bluray/cdda/libmpv，缩减依赖与体积
    ExternalProject_Add(mpv
        DEPENDS
            angle-headers
            ffmpeg
            libass
            fribidi
            lcms2
            libiconv
            libjpeg
            libpng
            libplacebo
            libsdl2
            curl
        GIT_REPOSITORY https://github.com/mpv-player/mpv.git
        SOURCE_DIR ${SOURCE_LOCATION}
        GIT_CLONE_FLAGS "--filter=tree:0"
        UPDATE_COMMAND ""
        CONFIGURE_COMMAND ${EXEC} CONF=1 meson setup <BINARY_DIR> <SOURCE_DIR>
            --prefix=${MINGW_INSTALL_PREFIX}
            --libdir=${MINGW_INSTALL_PREFIX}/lib
            --cross-file=${MESON_CROSS}
            --default-library=shared
            --prefer-static
            -Ddebug=true
            -Db_ndebug=true
            -Doptimization=3
            -Db_lto=true
            ${mpv_lto_mode}
            -Dlibmpv=false
            -Dlua=disabled
            -Djavascript=disabled
            -Dlibarchive=disabled
            -Dlibbluray=disabled
            -Ddvdnav=disabled
            -Duchardet=disabled
            -Dcdda=disabled
            -Drubberband=disabled
            -Dvapoursynth=disabled
            -Dsdl2-gamepad=enabled
            -Dlcms2=enabled
            -Dspirv-cross=enabled
            -Dshaderc=enabled
            -Dvulkan=disabled
            -Dd3d11=enabled
            -Dd3d-hwaccel=enabled
            ${mpv_gl}
            -Dlibcurl=enabled
            -Dc_args=-Os
            -Dc_args=-ffunction-sections
            -Dc_args=-fdata-sections
            -Dc_args=-Wno-error=int-conversion
        BUILD_COMMAND ${EXEC} LTO_JOB=1 ninja -C <BINARY_DIR>
        INSTALL_COMMAND ""
        LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
    )
else()
    # 默认模式：shinchiro 原版（不变）
    ExternalProject_Add(mpv
        DEPENDS
            angle-headers
            ffmpeg
            fribidi
            lcms2
            libarchive
            libass
            libdvdnav
            libdvdread
            libiconv
            libjpeg
            libpng
            luajit
            rubberband
            uchardet
            openal-soft
            mujs
            vulkan
            shaderc
            libplacebo
            spirv-cross
            vapoursynth
            libsdl2
            subrandr
            libsixel
            curl
        GIT_REPOSITORY https://github.com/mpv-player/mpv.git
        SOURCE_DIR ${SOURCE_LOCATION}
        GIT_CLONE_FLAGS "--filter=tree:0"
        UPDATE_COMMAND ""
        CONFIGURE_COMMAND ${EXEC} CONF=1 meson setup <BINARY_DIR> <SOURCE_DIR>
            --prefix=${MINGW_INSTALL_PREFIX}
            --libdir=${MINGW_INSTALL_PREFIX}/lib
            --cross-file=${MESON_CROSS}
            --default-library=shared
            --prefer-static
            -Ddebug=true
            -Db_ndebug=true
            -Doptimization=3
            -Db_lto=true
            ${mpv_lto_mode}
            -Dlibmpv=true
            -Dpdf-build=enabled
            -Dlua=enabled
            -Djavascript=enabled
            -Dsdl2-gamepad=enabled
            -Dlibarchive=enabled
            -Dlibbluray=enabled
            -Ddvdnav=enabled
            -Duchardet=enabled
            -Drubberband=enabled
            -Dlcms2=enabled
            -Dopenal=enabled
            -Dspirv-cross=enabled
            -Dvulkan=enabled
            -Dvapoursynth=enabled
            -Dsubrandr=enabled
            -Dsixel=enabled
            ${mpv_gl}
            -Dlibcurl=enabled
            -Dc_args='-Wno-error=int-conversion'
        BUILD_COMMAND ${EXEC} LTO_JOB=1 PDB=1 ninja -C <BINARY_DIR>
        INSTALL_COMMAND ""
        LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
    )
endif()

if(MPV_MINIMAL)
    # 精简模式：strip mpv.exe/mpv.com（去符号，体积大头），无 libmpv/dev/debug
    ExternalProject_Add_Step(mpv strip-binary
        DEPENDEES build
        COMMAND ${EXEC} ${TARGET_ARCH}-strip -s <BINARY_DIR>/mpv.exe
        COMMAND ${EXEC} ${TARGET_ARCH}-strip -s <BINARY_DIR>/mpv.com
        COMMENT "Stripping mpv binaries"
    )
    ExternalProject_Add_Step(mpv copy-binary
        DEPENDEES strip-binary
        COMMAND ${CMAKE_COMMAND} -E copy <BINARY_DIR>/mpv.exe                           ${CMAKE_CURRENT_BINARY_DIR}/mpv-package/mpv.exe
        COMMAND ${CMAKE_COMMAND} -E copy <BINARY_DIR>/mpv.com                           ${CMAKE_CURRENT_BINARY_DIR}/mpv-package/mpv.com
        COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/etc/mpv-register.bat              ${CMAKE_CURRENT_BINARY_DIR}/mpv-package/mpv-register.bat
        COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/etc/mpv-unregister.bat            ${CMAKE_CURRENT_BINARY_DIR}/mpv-package/mpv-unregister.bat
        COMMAND ${CMAKE_COMMAND} -E copy ${MINGW_INSTALL_PREFIX}/etc/fonts/fonts.conf   ${CMAKE_CURRENT_BINARY_DIR}/mpv-package/mpv/fonts.conf
        COMMENT "Copying mpv binaries"
    )

    set(RENAME ${CMAKE_CURRENT_BINARY_DIR}/mpv-prefix/src/rename.sh)
    file(WRITE ${RENAME}
"#!/bin/bash
cd $1
GIT=$(git rev-parse --short=10 HEAD)
mv $2 $2-git-\${GIT}")

    ExternalProject_Add_Step(mpv copy-package-dir
        DEPENDEES copy-binary
        COMMAND chmod 755 ${RENAME}
        COMMAND mv ${CMAKE_CURRENT_BINARY_DIR}/mpv-package ${CMAKE_BINARY_DIR}/mpv-minimal-${TARGET_CPU}${x86_64_LEVEL}-${BUILDDATE}
        COMMAND ${RENAME} <SOURCE_DIR> ${CMAKE_BINARY_DIR}/mpv-minimal-${TARGET_CPU}${x86_64_LEVEL}-${BUILDDATE}
        COMMENT "Moving mpv-minimal package folder"
        LOG 1
    )
else()
    ExternalProject_Add_Step(mpv strip-binary
        DEPENDEES build
        ${mpv_add_debuglink}
        COMMENT "Stripping mpv binaries"
    )

    ExternalProject_Add_Step(mpv copy-binary
        DEPENDEES strip-binary
        COMMAND ${CMAKE_COMMAND} -E copy <BINARY_DIR>/mpv.exe                           ${CMAKE_CURRENT_BINARY_DIR}/mpv-package/mpv.exe
        COMMAND ${CMAKE_COMMAND} -E copy <BINARY_DIR>/mpv.com                           ${CMAKE_CURRENT_BINARY_DIR}/mpv-package/mpv.com
        COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/etc/mpv-register.bat              ${CMAKE_CURRENT_BINARY_DIR}/mpv-package/mpv-register.bat
        COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/etc/mpv-unregister.bat            ${CMAKE_CURRENT_BINARY_DIR}/mpv-package/mpv-unregister.bat
        COMMAND ${CMAKE_COMMAND} -E copy <BINARY_DIR>/mpv.pdf                           ${CMAKE_CURRENT_BINARY_DIR}/mpv-package/doc/manual.pdf
        COMMAND ${CMAKE_COMMAND} -E copy ${MINGW_INSTALL_PREFIX}/etc/fonts/fonts.conf   ${CMAKE_CURRENT_BINARY_DIR}/mpv-package/mpv/fonts.conf
        ${mpv_copy_debug}
        COMMAND ${CMAKE_COMMAND} -E copy <BINARY_DIR>/libmpv-2.dll          ${CMAKE_CURRENT_BINARY_DIR}/mpv-dev/libmpv-2.dll
        COMMAND ${CMAKE_COMMAND} -E copy <BINARY_DIR>/libmpv.dll.a          ${CMAKE_CURRENT_BINARY_DIR}/mpv-dev/libmpv.dll.a
        COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/include/mpv/client.h       ${CMAKE_CURRENT_BINARY_DIR}/mpv-dev/include/mpv/client.h
        COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/include/mpv/stream_cb.h    ${CMAKE_CURRENT_BINARY_DIR}/mpv-dev/include/mpv/stream_cb.h
        COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/include/mpv/render.h       ${CMAKE_CURRENT_BINARY_DIR}/mpv-dev/include/mpv/render.h
        COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/include/mpv/render_gl.h    ${CMAKE_CURRENT_BINARY_DIR}/mpv-dev/include/mpv/render_gl.h
        COMMENT "Copying mpv binaries and manual"
    )

    set(RENAME ${CMAKE_CURRENT_BINARY_DIR}/mpv-prefix/src/rename.sh)
    file(WRITE ${RENAME}
"#!/bin/bash
cd $1
GIT=$(git rev-parse --short=10 HEAD)
mv $2 $2-git-\${GIT}")

    ExternalProject_Add_Step(mpv copy-package-dir
        DEPENDEES copy-binary
        COMMAND chmod 755 ${RENAME}
        COMMAND mv ${CMAKE_CURRENT_BINARY_DIR}/mpv-package ${CMAKE_BINARY_DIR}/mpv-${TARGET_CPU}${x86_64_LEVEL}-${BUILDDATE}
        COMMAND ${RENAME} <SOURCE_DIR> ${CMAKE_BINARY_DIR}/mpv-${TARGET_CPU}${x86_64_LEVEL}-${BUILDDATE}

        COMMAND mv ${CMAKE_CURRENT_BINARY_DIR}/mpv-debug ${CMAKE_BINARY_DIR}/mpv-debug-${TARGET_CPU}${x86_64_LEVEL}-${BUILDDATE}
        COMMAND ${RENAME} <SOURCE_DIR> ${CMAKE_BINARY_DIR}/mpv-debug-${TARGET_CPU}${x86_64_LEVEL}-${BUILDDATE}

        COMMAND mv ${CMAKE_CURRENT_BINARY_DIR}/mpv-dev ${CMAKE_BINARY_DIR}/mpv-dev-${TARGET_CPU}${x86_64_LEVEL}-${BUILDDATE}
        COMMAND ${RENAME} <SOURCE_DIR> ${CMAKE_BINARY_DIR}/mpv-dev-${TARGET_CPU}${x86_64_LEVEL}-${BUILDDATE}
        COMMENT "Moving mpv package folder"
        LOG 1
    )
endif()

force_rebuild_git(mpv)
force_meson_configure(mpv)
cleanup(mpv copy-package-dir)
