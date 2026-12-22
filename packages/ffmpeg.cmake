# ---- LUMEN Player 精简模式（方案 B+）----
# FFMPEG_MINIMAL=ON 时：白名单裁剪 FFmpeg，只保留常见格式解码器，
# 关闭全部 encoder/muxer/冷门库，体积从 ~40MB 压到 ~8-15MB。
option(FFMPEG_MINIMAL "Build minimal FFmpeg with whitelist decoders (LUMEN B+)" OFF)

if(FFMPEG_MINIMAL)
    # =====================================================================
    # 精简模式：--disable-everything 白名单，只编常见格式
    # =====================================================================
    ExternalProject_Add(ffmpeg
        DEPENDS
            dav1d
            libass
            fontconfig
            harfbuzz
            fribidi
            freetype2
            openssl
        GIT_REPOSITORY https://github.com/FFmpeg/FFmpeg.git
        SOURCE_DIR ${SOURCE_LOCATION}
        GIT_CLONE_FLAGS "--sparse --filter=tree:0"
        GIT_CLONE_POST_COMMAND "sparse-checkout set --no-cone /* !tests/ref/fate"
        UPDATE_COMMAND ""
        CONFIGURE_COMMAND ${EXEC} CONF=1 <SOURCE_DIR>/configure
            --cross-prefix=${TARGET_ARCH}-
            --prefix=${MINGW_INSTALL_PREFIX}
            --arch=${TARGET_CPU}
            --target-os=mingw32
            --pkg-config-flags=--static
            --enable-cross-compile
            --enable-runtime-cpudetect
            --enable-small
            --disable-everything
            --disable-programs
            --disable-doc
            --disable-debug
            --disable-network
            --disable-avdevice
            --disable-postproc
            --disable-autodetect
            --enable-decoder=h264,hevc,mpeg4,mpeg2video,mpeg1video,vc1,wmv3,vp8,vp9,av1,mjpeg,png,webp,gif,rawvideo
            --enable-decoder=aac,aac_latm,mp3,mp2,ac3,eac3,flac,alac,opus,vorbis,wmav1,wmav2,wmapro,pcm_s16le,pcm_s24le,pcm_f32le,pcm_f64le,pcm_alaw,pcm_mulaw
            --enable-decoder=ass,ssa,subrip,srt,webvtt,mov_text,dvdsub,hdmv_pgs_subtitle
            --enable-decoder=libdav1d
            --disable-decoder=libaom_av1
            --enable-demuxer=mov,matroska,avi,flv,mpegts,mpegps,wav,mp3,flac,ogg,aac,asf,webm,image2,image2pipe,concat,rtsp,sdp,rtp,data,rawvideo,m4v
            --enable-parser=h264,hevc,mpeg4video,mpegvideo,vp8,vp9,av1,aac,mpegaudio,ac3,flac,vorbis,opus
            --enable-protocol=file,http,https,tcp,udp,pipe,rtmp,rtp,rtsp,concat
            --enable-filter=scale,scale2ref,yadif,bwdif,aresample,format,copy,crop,trim,atrim,setpts,asetpts,fps,rotate,hflip,vflip,transpose,lut,null,anull
            --enable-bsf=h264_mp4toannexb,hevc_mp4toannexb,aac_adtstoasc,extract_extradata,av1_metadata,vp9_superframe
            --enable-swscale
            --enable-swresample
            --enable-avcodec
            --enable-avformat
            --enable-avutil
            --enable-avfilter
            --enable-libdav1d
            --enable-libass
            --enable-libfreetype
            --enable-libharfbuzz
            --enable-libfribidi
            --enable-libfontconfig
            --enable-openssl
            --enable-d3d11va
            --enable-hwaccel=h264_d3d11va,hevc_d3d11va,vp9_d3d11va,av1_d3d11va
            --extra-cflags=-Os
            --extra-cflags=-ffunction-sections
            --extra-cflags=-fdata-sections
            --extra-cflags=-Wno-error=int-conversion
            --extra-ldflags=-Wl,--gc-sections
        BUILD_COMMAND ${MAKE}
        INSTALL_COMMAND ${MAKE} install
        LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
    )
else()
    # =====================================================================
    # 默认模式：shinchiro 原版全量构建（不变）
    # =====================================================================
    ExternalProject_Add(ffmpeg
        DEPENDS
            amf-headers
            avisynth-headers
            nvcodec-headers
            bzip2
            lame
            lcms2
            openssl
            libssh
            libsrt
            libass
            libbluray
            libdvdnav
            libdvdread
            libmodplug
            libpng
            libsoxr
            libbs2b
            libvpx
            libwebp
            libzimg
            libmysofa
            fontconfig
            harfbuzz
            opus
            speex
            vorbis
            x264
            ${ffmpeg_x265}
            libxml2
            libvpl
            libopenmpt
            libjxl
            libplacebo
            libzvbi
            libaribcaption
            aom
            svtav1
            dav1d
            vapoursynth
            ${ffmpeg_uavs3d}
            ${ffmpeg_davs2}
            rubberband
            libva
            openal-soft
        GIT_REPOSITORY https://github.com/FFmpeg/FFmpeg.git
        SOURCE_DIR ${SOURCE_LOCATION}
        GIT_CLONE_FLAGS "--sparse --filter=tree:0"
        GIT_CLONE_POST_COMMAND "sparse-checkout set --no-cone /* !tests/ref/fate"
        UPDATE_COMMAND ""
        CONFIGURE_COMMAND ${EXEC} CONF=1 <SOURCE_DIR>/configure
            --cross-prefix=${TARGET_ARCH}-
            --prefix=${MINGW_INSTALL_PREFIX}
            --arch=${TARGET_CPU}
            --target-os=mingw32
            --pkg-config-flags=--static
            --enable-cross-compile
            --enable-runtime-cpudetect
            --enable-gpl
            --enable-version3
            --enable-avisynth
            --enable-vapoursynth
            --enable-libass
            --enable-libbluray
            --enable-libdvdnav
            --enable-libdvdread
            --enable-libfreetype
            --enable-libfribidi
            --enable-libfontconfig
            --enable-libharfbuzz
            --enable-libmodplug
            --enable-libopenmpt
            --enable-libmp3lame
            --enable-lcms2
            --enable-libopus
            --enable-libsoxr
            --enable-libspeex
            --enable-libvorbis
            --enable-libbs2b
            --enable-librubberband
            --enable-libvpx
            --enable-libwebp
            --enable-libx264
            --enable-libx265
            --enable-libaom
            --enable-libsvtav1
            --enable-libdav1d
            ${ffmpeg_davs2_cmd}
            ${ffmpeg_uavs3d_cmd}
            --enable-libzimg
            --enable-openssl
            --enable-libxml2
            --enable-libmysofa
            --enable-libssh
            --enable-libsrt
            --enable-libvpl
            --enable-libjxl
            --enable-libplacebo
            --enable-libzvbi
            --enable-libaribcaption
            --enable-cuda-llvm
            --enable-cuvid
            --enable-nvdec
            --enable-nvenc
            --enable-amf
            --enable-openal
            --disable-doc
            --disable-ffplay
            --disable-ffprobe
            --enable-vaapi
            --disable-vdpau
            --disable-videotoolbox
            --disable-decoder=libaom_av1
            ${ffmpeg_lto}
            --extra-cflags='-Wno-error=int-conversion'
            "--extra-libs='${ffmpeg_extra_libs}'" # -lstdc++ / -lc++ needs by libjxl and shaderc
        BUILD_COMMAND ${MAKE}
        INSTALL_COMMAND ${MAKE} install
        LOG_DOWNLOAD 1 LOG_UPDATE 1 LOG_CONFIGURE 1 LOG_BUILD 1 LOG_INSTALL 1
    )
endif()

force_rebuild_git(ffmpeg)
cleanup(ffmpeg install)
