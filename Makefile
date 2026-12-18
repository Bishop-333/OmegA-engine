
# OmegA Unix Makefile
#
# Nov '98 by Zoid <zoid@idsoftware.com>
#
# Loki Hacking by Bernd Kreimeier
#  and a little more by Ryan C. Gordon.
#  and a little more by Rafael Barrero
#  and a little more by the ioq3 cr3w
#
# GNU Make required
#
COMPILE_PLATFORM=$(shell uname | sed -e 's/_.*//' | tr '[:upper:]' '[:lower:]' | sed -e 's/\//_/g')
COMPILE_ARCH=$(shell uname -m | sed -e 's/i.86/x86/' | sed -e 's/^arm.*/arm/')

#arm64 hack!
ifeq ($(shell uname -m), arm64)
  COMPILE_ARCH=arm64
endif
ifeq ($(shell uname -m), aarch64)
  COMPILE_ARCH=arm64
endif

ifeq ($(COMPILE_ARCH),arm64)
  LONG_BIT=$(shell [ -x /usr/bin/getconf ] && getconf LONG_BIT)
  ifeq ($(LONG_BIT),32)
    COMPILE_ARCH=arm
  endif
endif

ifeq ($(COMPILE_PLATFORM),mingw32)
  ifeq ($(COMPILE_ARCH),i386)
    COMPILE_ARCH=x86
  endif
endif

BUILD_CLIENT     = 1
BUILD_SERVER     = 0

USE_SDL          = 1
USE_JPEG_TURBO   = 1
USE_SYSTEM_JPEG  = 0
USE_WEBP         = 0
USE_SYSTEM_WEBP  = 0
USE_CURL         = 1
USE_ZLIB_NG      = 1
USE_SYSTEM_ZLIB  = 0
USE_LOCAL_HEADERS= 0

USE_OGG_VORBIS    = 1
USE_SYSTEM_OGG    = 0
USE_SYSTEM_VORBIS = 0
USE_OPUS          = 1
USE_SYSTEM_OPUS   = 0
USE_VOIP          = 1
USE_MP3           = 0
USE_SYSTEM_MP3    = 0
USE_FLAC          = 0
USE_SYSTEM_FLAC   = 0

USE_OPENAL        = 1
USE_OPENAL_DLOPEN = 1
USE_SYSTEM_OPENAL = 0

USE_VULKAN       = 1
USE_OPENGL       = 1
USE_OPENGL_API   = 1
USE_VULKAN_API   = 1
USE_RENDERER_DLOPEN = 1

# valid options: opengl, vulkan
RENDERER_DEFAULT = vulkan

ifndef QUAKE3
  QUAKE3         = 0
endif

# valid options: omega, rat, aftershock, etc... or empty (no mod)
ifndef MOD_DEFAULT
  ifneq ($(QUAKE3),1)
    MOD_DEFAULT  = omega
  endif
endif

ifeq ($(USE_RENDERER_DLOPEN),1)
  RENDERER_SUFFIX =
else
  RENDERER_SUFFIX = -$(RENDERER_DEFAULT)
endif

ifeq ($(QUAKE3),1)
  CNAME          = q3-omega$(RENDERER_SUFFIX)
  DNAME          = q3-omgded
else
  CNAME          = omega$(RENDERER_SUFFIX)
  DNAME          = omgded
endif

RENDERER_PREFIX  = renderer


ifeq ($(V),1)
echo_cmd=@:
Q=
else
echo_cmd=@echo
Q=@
endif

#############################################################################
#
# If you require a different configuration from the defaults below, create a
# new file named "Makefile.local" in the same directory as this file and define
# your parameters there. This allows you to change configuration without
# causing problems with keeping up to date with the repository.
#
#############################################################################
-include Makefile.local

ifeq ($(COMPILE_PLATFORM),darwin)
  USE_LOCAL_HEADERS=1
  USE_SYSTEM_ZLIB=1
endif

ifeq ($(COMPILE_PLATFORM),linux)
  USE_SYSTEM_OPENAL=1
endif

ifeq ($(COMPILE_PLATFORM),cygwin)
  PLATFORM=mingw32
endif

ifndef PLATFORM
PLATFORM=$(COMPILE_PLATFORM)
endif
export PLATFORM

ifeq ($(PLATFORM),mingw32)
  MINGW=1
  ifeq ($(ARCH),x86)
    USE_SDL=0
  endif
endif
ifeq ($(PLATFORM),mingw64)
  MINGW=1
  ifeq ($(ARCH),x86)
    USE_SDL=0
  endif
endif

ifeq ($(COMPILE_ARCH),i86pc)
  COMPILE_ARCH=x86
endif

ifeq ($(COMPILE_ARCH),amd64)
  COMPILE_ARCH=x86_64
endif
ifeq ($(COMPILE_ARCH),x64)
  COMPILE_ARCH=x86_64
endif

ifndef ARCH
ARCH=$(COMPILE_ARCH)
endif
export ARCH

ifneq ($(PLATFORM),$(COMPILE_PLATFORM))
  CROSS_COMPILING=1
else
  CROSS_COMPILING=0

  ifneq ($(ARCH),$(COMPILE_ARCH))
    CROSS_COMPILING=1
  endif
endif
export CROSS_COMPILING

ifndef DESTDIR
  ifeq ($(QUAKE3),1)
    DESTDIR=/usr/local/games/quake3
  else
    DESTDIR=/usr/local/games/openarena
  endif
endif

ifndef MOUNT_DIR
MOUNT_DIR=code
endif

ifndef BUILD_DIR
BUILD_DIR=build
endif

ifndef GENERATE_DEPENDENCIES
GENERATE_DEPENDENCIES=1
endif

ifndef USE_CCACHE
ifneq ($(shell which ccache 2> /dev/null),)
USE_CCACHE=1
else
USE_CCACHE=0
endif
endif
export USE_CCACHE

ifndef USE_LOCAL_HEADERS
USE_LOCAL_HEADERS=1
endif

ifndef USE_JPEG_TURBO
USE_JPEG_TURBO=1
endif

ifeq ($(USE_JPEG_TURBO),0)
USE_SYSTEM_JPEG=1
endif

ifndef USE_WEBP
USE_WEBP=1
endif

ifeq ($(USE_SYSTEM_WEBP),1)
USE_WEBP=1
endif

ifndef USE_CURL
USE_CURL=1
endif

ifndef USE_CURL_DLOPEN
  ifdef MINGW
    USE_CURL_DLOPEN=0
  else
    USE_CURL_DLOPEN=1
  endif
endif

ifndef USE_OGG_VORBIS
  USE_OGG_VORBIS=1
endif

ifndef USE_SYSTEM_OGG
  USE_SYSTEM_OGG=1
endif

ifndef USE_SYSTEM_VORBIS
  USE_SYSTEM_VORBIS=1
endif

ifndef USE_OPUS
  USE_OPUS=1
endif

ifndef USE_SYSTEM_OPUS
  USE_SYSTEM_OPUS=1
endif

ifndef USE_VOIP
  USE_VOIP=1
endif

ifndef USE_MP3
  USE_MP3=1
endif

ifndef USE_SYSTEM_MP3
  USE_SYSTEM_MP3=1
endif

ifndef USE_FLAC
  USE_FLAC=1
endif

ifndef USE_SYSTEM_FLAC
  USE_SYSTEM_FLAC=1
endif

ifndef USE_OPENAL
  USE_OPENAL=1
endif

ifndef USE_OPENAL_DLOPEN
  USE_OPENAL_DLOPEN=1
endif

ifndef USE_SYSTEM_OPENAL
  USE_SYSTEM_OPENAL=1
endif

ifndef USE_ZLIB_NG
  USE_ZLIB_NG=1
endif

ifeq ($(USE_ZLIB_NG),0)
  USE_SYSTEM_ZLIB=1
endif

ifndef USE_SYSTEM_ZLIB
  USE_SYSTEM_ZLIB=1
endif

ifeq ($(USE_RENDERER_DLOPEN),0)
  ifeq ($(RENDERER_DEFAULT),opengl)
    USE_OPENGL=1
    USE_VULKAN=0
    USE_OPENGL_API=1
    USE_VULKAN_API=0
  endif
  ifeq ($(RENDERER_DEFAULT),vulkan)
    USE_OPENGL=0
    USE_VULKAN=1
    USE_OPENGL_API=0
  endif
endif

ifneq ($(USE_VULKAN),0)
  USE_VULKAN_API=1
endif


#############################################################################

BD=$(BUILD_DIR)/debug-$(PLATFORM)-$(ARCH)
BR=$(BUILD_DIR)/release-$(PLATFORM)-$(ARCH)
MODE=$(if $(filter debug,$(MAKECMDGOALS)),debug,release)
TARGETDIR=$(BUILD_DIR)/$(MODE)-$(PLATFORM)-$(ARCH)
ADIR=$(MOUNT_DIR)/asm
CDIR=$(MOUNT_DIR)/client
SDIR=$(MOUNT_DIR)/server
RCDIR=$(MOUNT_DIR)/renderercommon
R1DIR=$(MOUNT_DIR)/renderer
RVDIR=$(MOUNT_DIR)/renderervk
SDLDIR=$(MOUNT_DIR)/sdl
SDLHDIR=$(MOUNT_DIR)/thirdparty/libsdl/include
LIBSDIR=$(MOUNT_DIR)/thirdparty/libsdl

CMDIR=$(MOUNT_DIR)/qcommon
UDIR=$(MOUNT_DIR)/unix
W32DIR=$(MOUNT_DIR)/win32
BLIBDIR=$(MOUNT_DIR)/botlib
JPTURBODIR=$(MOUNT_DIR)/thirdparty/libjpeg-turbo
WEBPDIR=$(MOUNT_DIR)/thirdparty/libwebp
CURLDIR=$(MOUNT_DIR)/thirdparty/libcurl
OGGDIR=$(MOUNT_DIR)/thirdparty/libogg
VORBISDIR=$(MOUNT_DIR)/thirdparty/libvorbis
OPUSDIR=$(MOUNT_DIR)/thirdparty/libopus
MADDIR=$(MOUNT_DIR)/thirdparty/libmad
FLACDIR=$(MOUNT_DIR)/thirdparty/libflac
OPENALDIR=$(MOUNT_DIR)/thirdparty/libopenal
ZNGDIR=$(MOUNT_DIR)/thirdparty/libz-ng
VULKANDIR=$(MOUNT_DIR)/thirdparty/libvulkan

bin_path=$(shell which $(1) 2> /dev/null)

ifeq ($(NO_STRIP),1)
  STRIP_FLAG =
else ifeq ($(COMPILE_PLATFORM),darwin)
  STRIP_FLAG = -Wl,-x
else
  STRIP_FLAG = -s
endif

STRIP ?= strip
PKG_CONFIG ?= pkg-config
INSTALL=install
MKDIR=mkdir -p

ifneq ($(call bin_path, $(PKG_CONFIG)),)
  ifneq ($(USE_SDL),0)
    SDL_INCLUDE ?= $(shell $(PKG_CONFIG) --silence-errors --cflags-only-I sdl3)
    SDL_LIBS ?= $(shell $(PKG_CONFIG) --silence-errors --libs sdl3)
  else
    X11_INCLUDE ?= $(shell $(PKG_CONFIG) --silence-errors --cflags-only-I x11)
    X11_LIBS ?= $(shell $(PKG_CONFIG) --silence-errors --libs x11)
  endif
  ifeq ($(USE_SYSTEM_OGG),1)
    OGG_CFLAGS ?= $(shell $(PKG_CONFIG) --silence-errors --cflags ogg || true)
    OGG_LIBS ?= $(shell $(PKG_CONFIG) --silence-errors --libs ogg || echo -logg)
  endif
  ifeq ($(USE_SYSTEM_VORBIS),1)
    VORBIS_CFLAGS ?= $(shell $(PKG_CONFIG) --silence-errors --cflags vorbisfile || true)
    VORBIS_LIBS ?= $(shell $(PKG_CONFIG) --silence-errors --libs vorbisfile || echo -lvorbisfile)
  endif
  ifeq ($(USE_SYSTEM_OPUS),1)
    OPUS_CFLAGS ?= $(shell $(PKG_CONFIG) --silence-errors --cflags opus || true)
    OPUS_LIBS ?= $(shell $(PKG_CONFIG) --silence-errors --libs opus || echo -lopus)
  endif
  ifeq ($(USE_SYSTEM_MP3),1)
    MAD_CFLAGS ?= $(shell $(PKG_CONFIG) --silence-errors --cflags mad || true)
    MAD_LIBS ?= $(shell $(PKG_CONFIG) --silence-errors --libs mad || echo -lmad)
  endif
  ifeq ($(USE_SYSTEM_FLAC),1)
    FLAC_CFLAGS ?= $(shell $(PKG_CONFIG) --silence-errors --cflags flac || true)
    FLAC_LIBS ?= $(shell $(PKG_CONFIG) --silence-errors --libs flac || echo -lFLAC)
  endif
  ifeq ($(USE_SYSTEM_OPENAL),1)
    OPENAL_CFLAGS ?= $(shell $(PKG_CONFIG) --silence-errors --cflags openal || true)
    OPENAL_LIBS ?= $(shell $(PKG_CONFIG) --silence-errors --libs openal)
  endif
  ifeq ($(USE_SYSTEM_ZLIB),1)
    ZLIB_CFLAGS ?= $(shell $(PKG_CONFIG) --silence-errors --cflags zlib || true)
    ZLIB_LIBS ?= $(shell $(PKG_CONFIG) --silence-errors --libs zlib || echo -lz)
  endif
endif

# supply some reasonable defaults for SDL/X11
ifeq ($(X11_INCLUDE),)
  X11_INCLUDE = -I/usr/X11R6/include
endif
ifeq ($(X11_LIBS),)
  X11_LIBS = -lX11
endif
ifeq ($(SDL_LIBS),)
  SDL_LIBS = -lSDL3
endif

# supply some reasonable defaults for ogg/vorbis
ifeq ($(OGG_CFLAGS),)
  OGG_CFLAGS = -I$(OGGDIR)/include
endif
ifeq ($(VORBIS_CFLAGS),)
  VORBIS_CFLAGS = -I$(VORBISDIR)/include
endif
ifeq ($(USE_SYSTEM_OGG),1)
  ifeq ($(OGG_LIBS),)
    OGG_LIBS = -logg
  endif
endif
ifeq ($(USE_SYSTEM_VORBIS),1)
  ifeq ($(VORBIS_LIBS),)
    VORBIS_LIBS = -lvorbisfile
  endif
endif

# supply some reasonable defaults for opus
ifeq ($(USE_SYSTEM_OPUS),1)
  ifeq ($(OPUS_LIBS),)
    OPUS_LIBS = -lopus
  endif
else
  OPUS_CFLAGS = -DOPUS_BUILD -DHAVE_LRINTF -DFLOATING_POINT -DFLOAT_APPROX -DUSE_ALLOCA \
      -I$(OPUSDIR)/include -I$(OPUSDIR)/celt -I$(OPUSDIR)/silk -I$(OPUSDIR)/silk/float
endif

# supply some reasonable defaults for mp3
ifeq ($(USE_SYSTEM_MP3),1)
  ifeq ($(MAD_LIBS),)
    MAD_LIBS = -lmad
  endif
else
  MAD_CFLAGS = -I$(MADDIR)/include
  ifeq ($(ARCH),x86)
    MAD_CFLAGS += -DFPM_INTEL
  else ifeq ($(ARCH),x86_64)
    MAD_CFLAGS += -DFPM_64BIT
  else ifeq ($(ARCH),arm64)
    MAD_CFLAGS += -DFPM_64BIT
  else ifeq ($(ARCH),ppc)
    MAD_CFLAGS += -DFPM_PPC
  else ifeq ($(ARCH),arm)
    MAD_CFLAGS += -DFPM_ARM
  else ifeq ($(ARCH),mips)
    MAD_CFLAGS += -DFPM_MIPS
  else ifeq ($(ARCH),sparc)
    MAD_CFLAGS += -DFPM_SPARC
  else
    MAD_CFLAGS += -DFPM_DEFAULT
  endif
endif

# supply some reasonable defaults for flac
ifeq ($(FLAC_CFLAGS),)
  FLAC_CFLAGS = -I$(FLACDIR)/include
endif
ifeq ($(USE_SYSTEM_FLAC),1)
  ifeq ($(FLAC_LIBS),)
    FLAC_LIBS = -lFLAC
  endif
else
  FLAC_CFLAGS += -DHAVE_FSEEKO -DHAVE_LROUND -DHAVE_STDINT_H -DHAVE_INTTYPES_H -DFLAC__NO_DLL -DFLAC__HAS_OGG=0
  ifeq ($(ARCH),x86)
    FLAC_CFLAGS += -DFLAC__CPU_IA32
  else ifeq ($(ARCH),x86_64)
    FLAC_CFLAGS += -DFLAC__CPU_X86_64
  else ifeq ($(ARCH),arm64)
    FLAC_CFLAGS += -DFLAC__CPU_ARM64
  endif
endif

# supply some reasonable defaults for OpenAL
ifeq ($(OPENAL_CFLAGS),)
  OPENAL_CFLAGS = -I$(OPENALDIR)/include
endif
ifeq ($(USE_SYSTEM_OPENAL),1)
  ifeq ($(OPENAL_LIBS),)
    OPENAL_LIBS = -lopenal
  endif
endif

# supply some reasonable defaults for zlib
ifeq ($(USE_SYSTEM_ZLIB),1)
  ifeq ($(ZLIB_LIBS),)
    ZLIB_LIBS = -lz
  endif
endif

# extract version info
VERSION=$(shell grep "define.*Q3_VERSION.*\"" $(CMDIR)/q_shared.h | \
  sed -e 's/.*".* \([^ ]*\)"/\1/')

# common qvm definition
ifeq ($(ARCH),x86_64)
  HAVE_VM_COMPILED = true
else ifeq ($(ARCH),x86)
  HAVE_VM_COMPILED = true
else
  HAVE_VM_COMPILED = false
endif

ifeq ($(ARCH),arm)
  HAVE_VM_COMPILED = true
endif
ifeq ($(ARCH),arm64)
  HAVE_VM_COMPILED = true
endif
ifeq ($(ARCH),ppc64le)
  HAVE_VM_COMPILED = true
endif
ifeq ($(ARCH),ppc64)
  HAVE_VM_COMPILED = true
endif

BASE_CFLAGS =

ifneq ($(HAVE_VM_COMPILED),true)
  BASE_CFLAGS += -DNO_VM_COMPILED
endif

ifneq ($(USE_RENDERER_DLOPEN),0)
  BASE_CFLAGS += -DUSE_RENDERER_DLOPEN
  BASE_CFLAGS += -DRENDERER_PREFIX=\\\"$(RENDERER_PREFIX)\\\"
  BASE_CFLAGS += -DRENDERER_DEFAULT=$(RENDERER_DEFAULT)
endif

ifdef DEFAULT_BASEDIR
  BASE_CFLAGS += -DDEFAULT_BASEDIR=\\\"$(DEFAULT_BASEDIR)\\\"
endif

ifeq ($(USE_LOCAL_HEADERS),1)
  BASE_CFLAGS += -DUSE_LOCAL_HEADERS=1
endif

ifeq ($(USE_SYSTEM_JPEG),1)
  BASE_CFLAGS += -DUSE_SYSTEM_JPEG
else ifeq ($(USE_JPEG_TURBO),1)
  BASE_CFLAGS += -DUSE_JPEG_TURBO
endif

ifeq ($(USE_WEBP),1)
  BASE_CFLAGS += -DUSE_WEBP
endif

ifeq ($(USE_CURL),1)
  BASE_CFLAGS += -DUSE_CURL
  ifeq ($(USE_CURL_DLOPEN),1)
    BASE_CFLAGS += -DUSE_CURL_DLOPEN
  else
    ifdef MINGW
      BASE_CFLAGS += -DCURL_STATICLIB
    endif
  endif
endif

ifeq ($(USE_OGG_VORBIS),1)
  BASE_CFLAGS += -DUSE_OGG_VORBIS
endif

ifeq ($(USE_OPUS),1)
  BASE_CFLAGS += -DUSE_OPUS
endif

ifeq ($(USE_VOIP),1)
  BASE_CFLAGS += -DUSE_VOIP
endif

ifeq ($(USE_MP3),1)
  BASE_CFLAGS += -DUSE_MP3
endif

ifeq ($(USE_FLAC),1)
  BASE_CFLAGS += -DUSE_FLAC
endif

ifeq ($(USE_OPENAL),1)
  BASE_CFLAGS += -DUSE_OPENAL
  ifeq ($(USE_OPENAL_DLOPEN),1)
    BASE_CFLAGS += -DUSE_OPENAL_DLOPEN
  endif
endif

ifeq ($(USE_SYSTEM_ZLIB),1)
  BASE_CFLAGS += -DUSE_SYSTEM_ZLIB
else ifeq ($(USE_ZLIB_NG),1)
  BASE_CFLAGS += -DUSE_ZLIB_NG
endif

ifeq ($(USE_VULKAN_API),1)
  BASE_CFLAGS += -DUSE_VULKAN_API
endif

ifeq ($(USE_OPENGL_API),1)
  BASE_CFLAGS += -DUSE_OPENGL_API
endif

ifeq ($(GENERATE_DEPENDENCIES),1)
  BASE_CFLAGS += -MMD
endif

WINDRES_FLAGS =

ifeq ($(QUAKE3),1)
  BASE_CFLAGS += -DQUAKE3
  WINDRES_FLAGS += -DQUAKE3
else
  BASE_CFLAGS += -DUSE_Q3KEY -DUSE_MD5
endif

ifdef MOD_DEFAULT
  BASE_CFLAGS += -DDEFAULT_GAME=\\\"$(MOD_DEFAULT)\\\"
  ifeq ($(MOD_DEFAULT),rat)
    WINDRES_FLAGS += -DRAT
  endif
endif

ARCHEXT=

CLIENT_EXTRA_FILES=


#############################################################################
# SETUP AND BUILD -- MINGW32
#############################################################################

ifdef MINGW

  ifeq ($(CROSS_COMPILING),1)
    # If CC is already set to something generic, we probably want to use
    # something more specific
    ifneq ($(findstring $(strip $(CC)),cc gcc),)
      override CC=
    endif

    ifneq ($(findstring $(strip $(STRIP)),strip),)
      override STRIP=
    endif

    # We need to figure out the correct gcc and windres
    ifeq ($(ARCH),x86_64)
      MINGW_PREFIXES=x86_64-w64-mingw32 amd64-mingw32msvc
    endif
    ifeq ($(ARCH),x86)
      MINGW_PREFIXES=i686-w64-mingw32 i586-mingw32msvc i686-pc-mingw32
    endif

    ifndef CC
      override CC=$(firstword $(strip $(foreach MINGW_PREFIX, $(MINGW_PREFIXES), \
         $(call bin_path, $(MINGW_PREFIX)-gcc))))
    endif

    ifndef STRIP
      override STRIP=$(firstword $(strip $(foreach MINGW_PREFIX, $(MINGW_PREFIXES), \
         $(call bin_path, $(MINGW_PREFIX)-strip))))
    endif

    ifndef WINDRES
      WINDRES=$(firstword $(strip $(foreach MINGW_PREFIX, $(MINGW_PREFIXES), \
         $(call bin_path, $(MINGW_PREFIX)-windres))))
    endif
  else
    # Some MinGW installations define CC to cc, but don't actually provide cc,
    # so check that CC points to a real binary and use gcc if it doesn't
    ifeq ($(call bin_path, $(CC)),)
      override CC=gcc
    endif

  endif

  # using generic windres if specific one is not present
  ifeq ($(WINDRES),)
    WINDRES=windres
  endif

  ifeq ($(CC),)
    $(error Cannot find a suitable cross compiler for $(PLATFORM))
  endif

  BASE_CFLAGS += -Wall -Wimplicit -Wstrict-prototypes -DUSE_ICON -DMINGW=1

  BASE_CFLAGS += -Wno-unused-result -fvisibility=hidden
  BASE_CFLAGS += -ffunction-sections -fdata-sections

  ifeq ($(ARCH),x86_64)
    BASE_CFLAGS += -m64
    OPTIMIZE = -O3 -march=x86-64-v2 -ffast-math
  endif
  ifeq ($(ARCH),x86)
    ARCHEXT = -x86
    BASE_CFLAGS += -m32
    OPTIMIZE = -O3 -march=i586 -mtune=i686 -ffast-math
  endif

  SHLIBEXT = dll
  SHLIBCFLAGS = -fPIC -fvisibility=hidden
  SHLIBLDFLAGS = -shared $(LDFLAGS)

  BINEXT = .exe

  LDFLAGS += -mwindows -Wl,--dynamicbase -Wl,--nxcompat
  LDFLAGS += -Wl,--gc-sections -fvisibility=hidden
  LDFLAGS += -lwsock32 -lgdi32 -lwinmm -lole32 -lws2_32 -lpsapi -lcomctl32 -liphlpapi
  RELEASE_LDFLAGS = -flto=auto
  LDFLAGS += $(STRIP_FLAG)

  CLIENT_LDFLAGS=$(LDFLAGS)

  ifeq ($(USE_SDL),1)
    BASE_CFLAGS += -DUSE_LOCAL_HEADERS=1 -I$(SDLHDIR)
    ifeq ($(ARCH),x86)
      CLIENT_LDFLAGS += -L$(LIBSDIR)/windows/mingw/lib32
      CLIENT_LDFLAGS += -lSDL3
      CLIENT_EXTRA_FILES += $(LIBSDIR)/windows/mingw/lib32/SDL3.dll
    else
      CLIENT_LDFLAGS += -L$(LIBSDIR)/windows/mingw/lib64
      CLIENT_LDFLAGS += -lSDL3
      CLIENT_EXTRA_FILES += $(LIBSDIR)/windows/mingw/lib64/SDL3.dll
    endif
  endif

  ifeq ($(USE_SYSTEM_JPEG),1)
    CLIENT_LDFLAGS += -ljpeg
  else ifeq ($(USE_JPEG_TURBO),1)
    BASE_CFLAGS += -I$(TARGETDIR)/libjpeg-turbo/include
    CLIENT_LDFLAGS += -L$(TARGETDIR)/libjpeg-turbo/lib
    CLIENT_LDFLAGS += -ljpeg
  endif

  ifeq ($(USE_SYSTEM_WEBP),1)
    CLIENT_LDFLAGS += -lwebpdecoder
  else ifeq ($(USE_WEBP),1)
    BASE_CFLAGS += -I$(TARGETDIR)/libwebp/include
    CLIENT_LDFLAGS += -L$(TARGETDIR)/libwebp/lib
    CLIENT_LDFLAGS += -lwebpdecoder
  endif

  ifeq ($(USE_CURL),1)
    BASE_CFLAGS += -I$(TARGETDIR)/libcurl/include
    CLIENT_LDFLAGS += -L$(TARGETDIR)/libcurl/lib
    CLIENT_LDFLAGS += -lcurl -lcrypt32
    ifeq ($(ARCH),x86_64)
        CLIENT_LDFLAGS += -liphlpapi -lbcrypt
    endif
  endif

  ifeq ($(USE_OGG_VORBIS),1)
    BASE_CFLAGS += $(OGG_CFLAGS) $(VORBIS_CFLAGS)
    CLIENT_LDFLAGS += $(OGG_LIBS) $(VORBIS_LIBS)
  endif

  ifeq ($(USE_OPUS),1)
    BASE_CFLAGS += $(OPUS_CFLAGS)
    CLIENT_LDFLAGS += $(OPUS_LIBS)
  endif

  ifeq ($(USE_MP3),1)
    BASE_CFLAGS += $(MAD_CFLAGS)
    CLIENT_LDFLAGS += $(MAD_LIBS)
  endif

  ifeq ($(USE_FLAC),1)
    BASE_CFLAGS += $(FLAC_CFLAGS)
    CLIENT_LDFLAGS += $(FLAC_LIBS)
  endif

  ifeq ($(USE_OPENAL),1)
    BASE_CFLAGS += $(OPENAL_CFLAGS)
    ifeq ($(USE_OPENAL_DLOPEN),1)
      ifeq ($(ARCH),x86)
        CLIENT_EXTRA_FILES += $(OPENALDIR)/windows/mingw/lib32/OpenAL32.dll
      else
        CLIENT_EXTRA_FILES += $(OPENALDIR)/windows/mingw/lib64/OpenAL64.dll
      endif
    endif
  endif

  ifeq ($(USE_SYSTEM_ZLIB),1)
    BASE_CFLAGS += $(ZLIB_CFLAGS)
    LDFLAGS += $(ZLIB_LIBS)
  else ifeq ($(USE_ZLIB_NG),1)
    BASE_CFLAGS += -I$(TARGETDIR)/libz-ng/include
    LDFLAGS += -L$(TARGETDIR)/libz-ng/lib
    LDFLAGS += -lz
  endif

  DEBUG_CFLAGS = $(BASE_CFLAGS) -DDEBUG -D_DEBUG -g -O0
  RELEASE_CFLAGS = $(BASE_CFLAGS) -DNDEBUG $(OPTIMIZE) -flto=auto

else # !MINGW

ifeq ($(COMPILE_PLATFORM),darwin)

#############################################################################
# SETUP AND BUILD -- MACOS
#############################################################################

  BASE_CFLAGS += -Wall -Wimplicit -Wstrict-prototypes -pipe

  BASE_CFLAGS += -Wno-unused-result

  BASE_CFLAGS += -ffunction-sections -fdata-sections

  OPTIMIZE = -O3 -fvisibility=hidden -ffast-math

  SHLIBEXT = dylib
  SHLIBCFLAGS = -fPIC -fvisibility=hidden
  SHLIBLDFLAGS = -dynamiclib $(LDFLAGS)

  ARCHEXT = -osx-$(ARCH)

  LDFLAGS += -Wl,-dead_strip
  RELEASE_LDFLAGS = -flto=thin
  LDFLAGS += $(STRIP_FLAG)

  # Default minimum Mac OS X version
  ifeq ($(MACOSX_VERSION_MIN),)
    MACOSX_VERSION_MIN=11.0
  endif

  MACOSX_MAJOR=$(shell echo $(MACOSX_VERSION_MIN) | cut -d. -f1)
  MACOSX_MINOR=$(shell echo $(MACOSX_VERSION_MIN) | cut -d. -f2)
  ifeq ($(shell test $(MACOSX_MINOR) -gt 9; echo $$?),0)
    # Multiply and then remove decimal. 10.10 -> 101000.0 -> 101000
    MAC_OS_X_VERSION_MIN_REQUIRED=$(shell echo "$(MACOSX_MAJOR) * 10000 + $(MACOSX_MINOR) * 100" | bc | cut -d. -f1)
  else
    # Multiply by 100 and then remove decimal. 10.7 -> 1070.0 -> 1070
    MAC_OS_X_VERSION_MIN_REQUIRED=$(shell echo "$(MACOSX_VERSION_MIN) * 100" | bc | cut -d. -f1)
  endif

  LDFLAGS += -mmacosx-version-min=$(MACOSX_VERSION_MIN)
  BASE_CFLAGS += -mmacosx-version-min=$(MACOSX_VERSION_MIN) \
                 -DMAC_OS_X_VERSION_MIN_REQUIRED=$(MAC_OS_X_VERSION_MIN_REQUIRED)

  ifeq ($(ARCH),x86_64)
    BASE_CFLAGS += -arch x86_64
    LDFLAGS += -arch x86_64
    OPTIMIZE += -march=x86-64-v2
  endif
  ifeq ($(ARCH),arm64)
    BASE_CFLAGS += -arch arm64
    LDFLAGS += -arch arm64
  endif

  ifeq ($(USE_LOCAL_HEADERS),1)
    BASE_CFLAGS += -I$(SDLHDIR)
    CLIENT_LDFLAGS += $(LIBSDIR)/macosx/libSDL3.0.dylib
    CLIENT_EXTRA_FILES += $(LIBSDIR)/macosx/libSDL3.0.dylib
  else ifneq ($(SDL_INCLUDE),)
    BASE_CFLAGS += $(SDL_INCLUDE)
    CLIENT_LDFLAGS = $(SDL_LIBS)
  else
    BASE_CFLAGS += -I/Library/Frameworks/SDL3.framework/Headers
    CLIENT_LDFLAGS += -F/Library/Frameworks -framework SDL3
  endif

  ifeq ($(USE_SYSTEM_JPEG),1)
    CLIENT_LDFLAGS += -ljpeg
  else ifeq ($(USE_JPEG_TURBO),1)
    BASE_CFLAGS += -I$(TARGETDIR)/libjpeg-turbo/include
    CLIENT_LDFLAGS += -L$(TARGETDIR)/libjpeg-turbo/lib
    CLIENT_LDFLAGS += -ljpeg
  endif

  ifeq ($(USE_SYSTEM_WEBP),1)
    CLIENT_LDFLAGS += -lwebpdecoder
  else ifeq ($(USE_WEBP),1)
    BASE_CFLAGS += -I$(TARGETDIR)/libwebp/include
    CLIENT_LDFLAGS += -L$(TARGETDIR)/libwebp/lib
    CLIENT_LDFLAGS += -lwebpdecoder
  endif

  ifeq ($(USE_OGG_VORBIS),1)
    BASE_CFLAGS += $(OGG_CFLAGS) $(VORBIS_CFLAGS)
    CLIENT_LDFLAGS += $(OGG_LIBS) $(VORBIS_LIBS)
  endif

  ifeq ($(USE_OPUS),1)
    BASE_CFLAGS += $(OPUS_CFLAGS)
    CLIENT_LDFLAGS += $(OPUS_LIBS)
  endif

  ifeq ($(USE_MP3),1)
    BASE_CFLAGS += $(MAD_CFLAGS)
    CLIENT_LDFLAGS += $(MAD_LIBS)
  endif

  ifeq ($(USE_FLAC),1)
    BASE_CFLAGS += $(FLAC_CFLAGS)
    CLIENT_LDFLAGS += $(FLAC_LIBS)
  endif

  ifeq ($(USE_OPENAL),1)
    BASE_CFLAGS += $(OPENAL_CFLAGS)
    ifeq ($(USE_OPENAL_DLOPEN),1)
      CLIENT_LDFLAGS += $(OPENALDIR)/macosx/libopenal.dylib
      CLIENT_EXTRA_FILES += $(OPENALDIR)/macosx/libopenal.dylib
    else ifeq ($(USE_SYSTEM_OPENAL),1)
      BASE_CFLAGS += -I/System/Library/Frameworks/OpenAL.framework/Headers
      CLIENT_LDFLAGS += -F/Library/Frameworks -framework OpenAL
    endif
  endif

  ifeq ($(USE_SYSTEM_ZLIB),1)
    BASE_CFLAGS += $(ZLIB_CFLAGS)
    LDFLAGS += -lz
  else ifeq ($(USE_ZLIB_NG),1)
    BASE_CFLAGS += -I$(TARGETDIR)/libz-ng/include
    LDFLAGS += -L$(TARGETDIR)/libz-ng/lib
    LDFLAGS += -lz
  endif

  ifeq ($(USE_VULKAN),1)
    CLIENT_LDFLAGS += $(VULKANDIR)/macosx/libMoltenVK.dylib
    CLIENT_EXTRA_FILES += $(VULKANDIR)/macosx/libMoltenVK.dylib
  endif

  DEBUG_CFLAGS = $(BASE_CFLAGS) -DDEBUG -D_DEBUG -g -O0
  RELEASE_CFLAGS = $(BASE_CFLAGS) -DNDEBUG $(OPTIMIZE) -flto=thin

else

#############################################################################
# SETUP AND BUILD -- *NIX PLATFORMS
#############################################################################

  BASE_CFLAGS += -Wall -Wimplicit -Wstrict-prototypes -pipe

  BASE_CFLAGS += -Wno-unused-result

  BASE_CFLAGS += -DUSE_ICON

  BASE_CFLAGS += -I/usr/include -I/usr/local/include

  BASE_CFLAGS += -ffunction-sections -fdata-sections

  OPTIMIZE = -O3 -fvisibility=hidden -ffast-math

  ifeq ($(ARCH),x86_64)
    ARCHEXT = -x64
    OPTIMIZE += -march=x86-64-v2
  else ifeq ($(ARCH),x86)
    OPTIMIZE += -march=i586 -mtune=i686
  endif

  ifeq ($(ARCH),arm)
    ifeq ($(LONG_BIT),32)
      OPTIMIZE += -march=armv7-a+fp
    else
      OPTIMIZE += -march=armv7-a
    endif
    ARCHEXT = -arm
  endif

  ifeq ($(ARCH),arm64)
    ARCHEXT = -arm64
  endif

  ifeq ($(ARCH),ppc64le)
    ARCHEXT = .ppc64le
    OPTIMIZE += -mcpu=power8 -mvsx
  endif

  ifeq ($(ARCH),ppc64)
    ARCHEXT = .ppc64
    OPTIMIZE += -mcpu=power8 -mvsx
  endif

  SHLIBEXT = so
  SHLIBCFLAGS = -fPIC -fvisibility=hidden
  SHLIBLDFLAGS = -shared $(LDFLAGS)

  LDFLAGS += -lm
  LDFLAGS += -Wl,--gc-sections -fvisibility=hidden
  RELEASE_LDFLAGS = -flto=auto
  LDFLAGS += $(STRIP_FLAG)

  ifeq ($(USE_SDL),1)
    BASE_CFLAGS += $(SDL_INCLUDE)
    CLIENT_LDFLAGS = $(SDL_LIBS)
  else
    BASE_CFLAGS += $(X11_INCLUDE)
    CLIENT_LDFLAGS = $(X11_LIBS)
  endif

  ifeq ($(USE_SYSTEM_JPEG),1)
    CLIENT_LDFLAGS += -ljpeg
  else ifeq ($(USE_JPEG_TURBO),1)
    BASE_CFLAGS += -I$(TARGETDIR)/libjpeg-turbo/include
    CLIENT_LDFLAGS += -L$(TARGETDIR)/libjpeg-turbo/lib
    CLIENT_LDFLAGS += -ljpeg
  endif

  ifeq ($(USE_SYSTEM_WEBP),1)
    CLIENT_LDFLAGS += -lwebpdecoder
  else ifeq ($(USE_WEBP),1)
    BASE_CFLAGS += -I$(TARGETDIR)/libwebp/include
    CLIENT_LDFLAGS += -L$(TARGETDIR)/libwebp/lib
    CLIENT_LDFLAGS += -lwebpdecoder
  endif

  ifeq ($(USE_CURL),1)
    ifeq ($(USE_CURL_DLOPEN),0)
      CLIENT_LDFLAGS += -lcurl
    endif
  endif

  ifeq ($(USE_OGG_VORBIS),1)
    BASE_CFLAGS += $(OGG_CFLAGS) $(VORBIS_CFLAGS)
    CLIENT_LDFLAGS += $(OGG_LIBS) $(VORBIS_LIBS)
  endif

  ifeq ($(USE_OPUS),1)
    BASE_CFLAGS += $(OPUS_CFLAGS)
    CLIENT_LDFLAGS += $(OPUS_LIBS)
  endif

  ifeq ($(USE_MP3),1)
    BASE_CFLAGS += $(MAD_CFLAGS)
    CLIENT_LDFLAGS += $(MAD_LIBS)
  endif

  ifeq ($(USE_FLAC),1)
    BASE_CFLAGS += $(FLAC_CFLAGS)
    CLIENT_LDFLAGS += $(FLAC_LIBS)
  endif

  ifeq ($(USE_OPENAL),1)
    BASE_CFLAGS += $(OPENAL_CFLAGS)
    ifeq ($(USE_OPENAL_DLOPEN),0)
      CLIENT_LDFLAGS += $(OPENAL_LIBS)
    endif
  endif

  ifeq ($(USE_SYSTEM_ZLIB),1)
    BASE_CFLAGS += $(ZLIB_CFLAGS)
    LDFLAGS += $(ZLIB_LIBS)
  else ifeq ($(USE_ZLIB_NG),1)
    BASE_CFLAGS += -I$(TARGETDIR)/libz-ng/include
    LDFLAGS += -L$(TARGETDIR)/libz-ng/lib
    LDFLAGS += -lz
  endif

  ifeq ($(PLATFORM),linux)
    LDFLAGS += -ldl -Wl,--hash-style=both
    ifeq ($(ARCH),x86)
      # linux32 make ...
      BASE_CFLAGS += -m32
      LDFLAGS += -m32
    endif
  endif

  DEBUG_CFLAGS = $(BASE_CFLAGS) -DDEBUG -D_DEBUG -g -O0
  RELEASE_CFLAGS = $(BASE_CFLAGS) -DNDEBUG $(OPTIMIZE) -flto=auto

  DEBUG_LDFLAGS = -rdynamic

endif # *NIX platforms

endif # !MINGW


TARGET_CLIENT = $(CNAME)$(ARCHEXT)$(BINEXT)

TARGET_REND1 = $(RENDERER_PREFIX)_opengl_$(SHLIBNAME)
TARGET_RENDV = $(RENDERER_PREFIX)_vulkan_$(SHLIBNAME)

TARGET_SERVER = $(DNAME)$(ARCHEXT)$(BINEXT)

TARGETS =

ifneq ($(BUILD_SERVER),0)
  TARGETS += $(B)/$(TARGET_SERVER)
endif

ifneq ($(BUILD_CLIENT),0)
  TARGETS += $(B)/$(TARGET_CLIENT)
  ifneq ($(USE_RENDERER_DLOPEN),0)
    ifeq ($(USE_OPENGL),1)
      TARGETS += $(B)/$(TARGET_REND1)
    endif
    ifeq ($(USE_VULKAN),1)
      TARGETS += $(B)/$(TARGET_RENDV)
    endif
  endif
endif

CC_REAL := $(CC)
ifeq ($(USE_CCACHE),1)
  CC := ccache $(CC_REAL)
endif

ifneq ($(USE_RENDERER_DLOPEN),0)
    RENDCFLAGS=$(SHLIBCFLAGS)
else
    RENDCFLAGS=$(NOTSHLIBCFLAGS)
endif

define DO_CC
$(echo_cmd) "CC $<"
$(Q)$(CC) $(CFLAGS) -o $@ -c $<
endef

define DO_CC_QVM
$(echo_cmd) "CC_QVM $<"
$(Q)$(CC) $(CFLAGS) -fno-fast-math -o $@ -c $<
endef

define DO_REND_CC
$(echo_cmd) "REND_CC $<"
$(Q)$(CC) $(CFLAGS) $(RENDCFLAGS) -o $@ -c $<
endef

define DO_REF_STR
$(echo_cmd) "REF_STR $<"
$(Q)rm -f $@
$(Q)$(STRINGIFY) $< $@
endef

define DO_BOT_CC
$(echo_cmd) "BOT_CC $<"
$(Q)$(CC) $(CFLAGS) $(BOTCFLAGS) -DBOTLIB -o $@ -c $<
endef

define DO_VORBIS_CC
$(echo_cmd) "CC $<"
$(Q)$(CC) -I$(VORBISDIR)/lib $(CFLAGS) -w -o $@ -c $<
endef

define DO_FLAC_CC
$(echo_cmd) "CC $<"
$(Q)$(CC) -I$(FLACDIR)/src/include $(CFLAGS) -DPACKAGE_VERSION=\"1.4.3\" -o $@ -c $<
endef

define DO_AS
$(echo_cmd) "AS $<"
$(Q)$(CC) $(CFLAGS) -DELF -x assembler-with-cpp -o $@ -c $<
endef

define DO_DED_CC
$(echo_cmd) "DED_CC $<"
$(Q)$(CC) $(CFLAGS) -DDEDICATED -o $@ -c $<
endef

define DO_DED_CC_QVM
$(echo_cmd) "DED_CC_QVM $<"
$(Q)$(CC) $(CFLAGS) -fno-fast-math -DDEDICATED -o $@ -c $<
endef

define DO_WINDRES
$(echo_cmd) "WINDRES $<"
$(Q)$(WINDRES) $(WINDRES_FLAGS) -i $< -o $@
endef

ifndef SHLIBNAME
  SHLIBNAME=$(ARCH).$(SHLIBEXT)
endif

#############################################################################
# THIRDPARTY LIBRARIES CONFIGURATION
#############################################################################

CMAKE_ARGS = -DCMAKE_C_COMPILER=$(CC_REAL) -DCMAKE_SYSTEM_PROCESSOR=$(ARCH) -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_POSITION_INDEPENDENT_CODE=ON
ifeq ($(USE_CCACHE),1)
  CMAKE_ARGS += -DCMAKE_C_COMPILER_LAUNCHER=ccache
endif
ifdef MINGW
  CMAKE_ARGS += -DCMAKE_SYSTEM_NAME=Windows
endif
ifeq ($(COMPILE_PLATFORM),darwin)
  CMAKE_ARGS += -DCMAKE_OSX_ARCHITECTURES=$(ARCH) -DCMAKE_OSX_DEPLOYMENT_TARGET=$(MACOSX_VERSION_MIN)
endif

ifneq ($(USE_SYSTEM_JPEG),1)
ifeq ($(USE_JPEG_TURBO),1)
  JPTURBO_CMAKE_ARGS += $(CMAKE_ARGS) -DENABLE_SHARED=OFF -DWITH_TURBOJPEG=OFF -DWITH_TOOLS=OFF -DWITH_TESTS=OFF -DCMAKE_INSTALL_PREFIX=$(CURDIR)/$(TARGETDIR)/libjpeg-turbo
  ifeq ($(COMPILE_PLATFORM),darwin)
    ifeq ($(ARCH),x86_64)
      JPTURBO_CMAKE_ARGS += -DWITH_SIMD=FALSE
    endif
  endif
endif
endif

ifneq ($(USE_SYSTEM_WEBP),1)
ifeq ($(USE_WEBP),1)
  WEBP_CMAKE_ARGS += $(CMAKE_ARGS) -DBUILD_SHARED_LIBS=OFF -DWEBP_BUILD_ANIM_UTILS=OFF -DWEBP_BUILD_CWEBP=OFF -DWEBP_BUILD_DWEBP=OFF -DWEBP_BUILD_GIF2WEBP=OFF -DWEBP_BUILD_IMG2WEBP=OFF -DWEBP_BUILD_WEBPINFO=OFF -DWEBP_BUILD_LIBWEBPMUX=OFF -DWEBP_BUILD_EXTRAS=OFF -DCMAKE_INSTALL_PREFIX=$(CURDIR)/$(TARGETDIR)/libwebp
endif
endif

ifneq ($(USE_SYSTEM_ZLIB),1)
ifeq ($(USE_ZLIB_NG),1)
  ZLIBNG_CMAKE_ARGS += $(CMAKE_ARGS) -DBUILD_SHARED_LIBS=OFF -DBUILD_TESTING=OFF -DZLIB_COMPAT=ON -DCMAKE_INSTALL_PREFIX=$(CURDIR)/$(TARGETDIR)/libz-ng
endif
endif

ifeq ($(USE_CURL),1)
  ifneq ($(USE_CURL_DLOPEN),1)
    ifdef MINGW
      CURL_CMAKE_ARGS += $(CMAKE_ARGS) -DBUILD_SHARED_LIBS=OFF -DBUILD_STATIC_LIBS=ON -DBUILD_CURL_EXE=OFF -DBUILD_TESTING=OFF -DBUILD_EXAMPLES=OFF -DBUILD_LIBCURL_DOCS=OFF -DBUILD_MISC_DOCS=OFF -DCURL_DISABLE_LDAP=ON -DCURL_USE_LIBPSL=OFF -DCMAKE_INSTALL_PREFIX=$(CURDIR)/$(TARGETDIR)/libcurl
      ifeq ($(ARCH),x86)
        CURL_CMAKE_ARGS += -DENABLE_IPV6=OFF -DCURL_ENABLE_SSL=OFF
      endif
      ifneq ($(USE_SYSTEM_ZLIB),1)
        ifeq ($(USE_ZLIB_NG),1)
          CURL_CMAKE_ARGS += -DZLIB_LIBRARY=$(CURDIR)/$(TARGETDIR)/libz-ng/lib/libz.a -DZLIB_INCLUDE_DIR=$(CURDIR)/$(TARGETDIR)/libz-ng/include
        endif
      endif
    endif
  endif
endif

#############################################################################
# MAIN TARGETS
#############################################################################

default: release
all: debug release

debug:
	@$(MAKE) targets B=$(BD) MODE=debug CFLAGS="$(CFLAGS) $(DEBUG_CFLAGS)" LDFLAGS="$(LDFLAGS) $(DEBUG_LDFLAGS)" V=$(V) NO_STRIP=1

release:
	@$(MAKE) targets B=$(BR) MODE=release CFLAGS="$(CFLAGS) $(RELEASE_CFLAGS)" LDFLAGS="$(LDFLAGS) $(RELEASE_LDFLAGS)" V=$(V)

define ADD_COPY_TARGET
TARGETS += $2
$2: $1
	$(echo_cmd) "CP $$<"
	@cp $1 $2
endef

# These functions allow us to generate rules for copying a list of files
# into the base directory of the build; this is useful for bundling libs,
# README files or whatever else
define GENERATE_COPY_TARGETS
$(foreach FILE,$1, \
  $(eval $(call ADD_COPY_TARGET, \
    $(FILE), \
    $(addprefix $(B)/,$(notdir $(FILE))))))
endef

ifneq ($(BUILD_CLIENT),0)
  $(call GENERATE_COPY_TARGETS,$(CLIENT_EXTRA_FILES))
endif

# Create the build directories and tools, print out
# an informational message, then start building
targets: makedirs tools thirdparty
	@echo ""
	@echo "Building omega in $(B):"
	@echo ""
	@echo "  VERSION: $(VERSION)"
	@echo "  PLATFORM: $(PLATFORM)"
	@echo "  ARCH: $(ARCH)"
	@echo "  COMPILE_PLATFORM: $(COMPILE_PLATFORM)"
	@echo "  COMPILE_ARCH: $(COMPILE_ARCH)"
ifdef MINGW
	@echo "  WINDRES: $(WINDRES)"
	@echo "  STRIP: $(STRIP)"
endif
	@echo "  CC: $(CC)"
	@echo ""
	@echo "  CFLAGS:"
	@for i in $(CFLAGS); \
	do \
		echo "    $$i"; \
	done
	@echo ""
	@echo "  Output:"
	@for i in $(TARGETS); \
	do \
		echo "    $$i"; \
	done
	@echo ""
ifneq ($(TARGETS),)
	@$(MAKE) $(TARGETS) V=$(V)
endif

makedirs:
	@if [ ! -d $(BUILD_DIR) ];then $(MKDIR) $(BUILD_DIR);fi
	@if [ ! -d $(B) ];then $(MKDIR) $(B);fi
	@if [ ! -d $(B)/client ];then $(MKDIR) $(B)/client/qvm;fi
ifeq ($(USE_SYSTEM_OGG),0)
	@if [ ! -d $(B)/client/ogg ];then $(MKDIR) $(B)/client/ogg;fi
endif
ifeq ($(USE_SYSTEM_VORBIS),0)
	@if [ ! -d $(B)/client/vorbis ];then $(MKDIR) $(B)/client/vorbis;fi
endif
ifeq ($(USE_SYSTEM_OPUS),0)
	@if [ ! -d $(B)/client/opus ];then $(MKDIR) $(B)/client/opus;fi
endif
ifeq ($(USE_SYSTEM_MP3),0)
	@if [ ! -d $(B)/client/libmad ];then $(MKDIR) $(B)/client/libmad;fi
endif
ifeq ($(USE_SYSTEM_FLAC),0)
	@if [ ! -d $(B)/client/libflac ];then $(MKDIR) $(B)/client/libflac;fi
endif
	@if [ ! -d $(B)/rend1 ];then $(MKDIR) $(B)/rend1;fi
	@if [ ! -d $(B)/rendv ];then $(MKDIR) $(B)/rendv;fi
ifneq ($(BUILD_SERVER),0)
	@if [ ! -d $(B)/ded ];then $(MKDIR) $(B)/ded/qvm;fi
endif

thirdparty:
ifneq ($(USE_SYSTEM_JPEG),1)
ifeq ($(USE_JPEG_TURBO),1)
ifeq ($(wildcard $(TARGETDIR)/libjpeg-turbo/lib/libjpeg.a),)
	@echo ""
	@echo "Building libjpeg-turbo in $(TARGETDIR)/libjpeg-turbo:"
	@echo ""
	$(MKDIR) $(TARGETDIR)/libjpeg-turbo/build
	cd $(TARGETDIR)/libjpeg-turbo/build && CFLAGS="" LDFLAGS="" cmake $(CURDIR)/$(JPTURBODIR) $(JPTURBO_CMAKE_ARGS)
	@$(MAKE) -C $(TARGETDIR)/libjpeg-turbo/build
	@$(MAKE) -C $(TARGETDIR)/libjpeg-turbo/build install DESTDIR=""
endif
endif
endif
ifeq ($(USE_WEBP),1)
ifneq ($(USE_SYSTEM_WEBP),1)
ifeq ($(wildcard $(TARGETDIR)/libwebp/lib/libwebp.a),)
	@echo ""
	@echo "Building libwebp in $(TARGETDIR)/libwebp:"
	@echo ""
	@$(MKDIR) $(TARGETDIR)/libwebp/build
	@cd $(TARGETDIR)/libwebp/build && CFLAGS="" LDFLAGS="" cmake $(CURDIR)/$(WEBPDIR) $(WEBP_CMAKE_ARGS)
	@$(MAKE) -C $(TARGETDIR)/libwebp/build
	@$(MAKE) -C $(TARGETDIR)/libwebp/build install DESTDIR=""
endif
endif
endif
ifeq ($(USE_ZLIB_NG),1)
ifneq ($(USE_SYSTEM_ZLIB),1)
ifeq ($(wildcard $(TARGETDIR)/libz-ng/lib/libz.a),)
	@echo ""
	@echo "Building zlib-ng in $(TARGETDIR)/libz-ng:"
	@echo ""
	@$(MKDIR) $(TARGETDIR)/libz-ng/build
	@cd $(TARGETDIR)/libz-ng/build && CFLAGS="" LDFLAGS="" cmake $(CURDIR)/$(ZNGDIR) $(ZLIBNG_CMAKE_ARGS)
	@$(MAKE) -C $(TARGETDIR)/libz-ng/build
	@$(MAKE) -C $(TARGETDIR)/libz-ng/build install DESTDIR=""
endif
endif
endif
ifeq ($(USE_CURL),1)
ifdef MINGW
ifeq ($(wildcard $(TARGETDIR)/libcurl/lib/libcurl.a),)
	@echo ""
	@echo "Building curl in $(TARGETDIR)/libcurl:"
	@echo ""
	$(MKDIR) $(TARGETDIR)/libcurl/build
	cd $(TARGETDIR)/libcurl/build && CFLAGS="" LDFLAGS="" cmake $(CURDIR)/$(CURLDIR) $(CURL_CMAKE_ARGS)
	@$(MAKE) -C $(TARGETDIR)/libcurl/build
	@$(MAKE) -C $(TARGETDIR)/libcurl/build install DESTDIR=""
endif
endif
endif

#############################################################################
# CLIENT/SERVER
#############################################################################

Q3REND1OBJ = \
  $(B)/rend1/tr_animation.o \
  $(B)/rend1/tr_arb.o \
  $(B)/rend1/tr_backend.o \
  $(B)/rend1/tr_bsp.o \
  $(B)/rend1/tr_cmds.o \
  $(B)/rend1/tr_curve.o \
  $(B)/rend1/tr_flares.o \
  $(B)/rend1/tr_font.o \
  $(B)/rend1/tr_image.o \
  $(B)/rend1/tr_image_png.o \
  $(B)/rend1/spng.o \
  $(B)/rend1/tr_image_jpg.o \
  $(B)/rend1/tr_image_bmp.o \
  $(B)/rend1/tr_image_tga.o \
  $(B)/rend1/tr_image_pcx.o \
  $(B)/rend1/tr_image_pvr.o \
  $(B)/rend1/tr_init.o \
  $(B)/rend1/tr_light.o \
  $(B)/rend1/tr_main.o \
  $(B)/rend1/tr_marks.o \
  $(B)/rend1/tr_mesh.o \
  $(B)/rend1/tr_model.o \
  $(B)/rend1/tr_model_iqm.o \
  $(B)/rend1/tr_noise.o \
  $(B)/rend1/tr_scene.o \
  $(B)/rend1/tr_shade.o \
  $(B)/rend1/tr_shade_calc.o \
  $(B)/rend1/tr_shader.o \
  $(B)/rend1/tr_shadows.o \
  $(B)/rend1/tr_sky.o \
  $(B)/rend1/tr_surface.o \
  $(B)/rend1/tr_vbo.o \
  $(B)/rend1/tr_world.o

ifeq ($(USE_WEBP),1)
  Q3REND1OBJ += $(B)/rend1/tr_image_webp.o
endif

ifneq ($(USE_RENDERER_DLOPEN), 0)
  Q3REND1OBJ += \
    $(B)/rend1/q_shared.o \
    $(B)/rend1/q_math.o
endif

Q3RENDVOBJ = \
  $(B)/rendv/tr_animation.o \
  $(B)/rendv/tr_backend.o \
  $(B)/rendv/tr_bsp.o \
  $(B)/rendv/tr_cmds.o \
  $(B)/rendv/tr_curve.o \
  $(B)/rendv/tr_font.o \
  $(B)/rendv/tr_image.o \
  $(B)/rendv/tr_image_png.o \
  $(B)/rendv/spng.o \
  $(B)/rendv/tr_image_jpg.o \
  $(B)/rendv/tr_image_bmp.o \
  $(B)/rendv/tr_image_tga.o \
  $(B)/rendv/tr_image_pcx.o \
  $(B)/rendv/tr_image_pvr.o \
  $(B)/rendv/tr_init.o \
  $(B)/rendv/tr_light.o \
  $(B)/rendv/tr_main.o \
  $(B)/rendv/tr_marks.o \
  $(B)/rendv/tr_mesh.o \
  $(B)/rendv/tr_model.o \
  $(B)/rendv/tr_model_iqm.o \
  $(B)/rendv/tr_noise.o \
  $(B)/rendv/tr_scene.o \
  $(B)/rendv/tr_shade.o \
  $(B)/rendv/tr_shade_calc.o \
  $(B)/rendv/tr_shader.o \
  $(B)/rendv/tr_shadows.o \
  $(B)/rendv/tr_sky.o \
  $(B)/rendv/tr_surface.o \
  $(B)/rendv/tr_world.o \
  $(B)/rendv/vk.o \
  $(B)/rendv/vk_flares.o \
  $(B)/rendv/vk_vbo.o

ifeq ($(USE_WEBP),1)
  Q3RENDVOBJ += $(B)/rendv/tr_image_webp.o
endif

ifneq ($(USE_RENDERER_DLOPEN), 0)
  Q3RENDVOBJ += \
    $(B)/rendv/q_shared.o \
    $(B)/rendv/q_math.o
endif

ifeq ($(USE_OGG_VORBIS),1)
ifeq ($(USE_SYSTEM_OGG),0)
OGGOBJ = \
  $(B)/client/ogg/bitwise.o \
  $(B)/client/ogg/framing.o
endif

ifeq ($(USE_SYSTEM_VORBIS),0)
VORBISOBJ = \
  $(B)/client/vorbis/analysis.o \
  $(B)/client/vorbis/bitrate.o \
  $(B)/client/vorbis/block.o \
  $(B)/client/vorbis/codebook.o \
  $(B)/client/vorbis/envelope.o \
  $(B)/client/vorbis/floor0.o \
  $(B)/client/vorbis/floor1.o \
  $(B)/client/vorbis/info.o \
  $(B)/client/vorbis/lookup.o \
  $(B)/client/vorbis/lpc.o \
  $(B)/client/vorbis/lsp.o \
  $(B)/client/vorbis/mapping0.o \
  $(B)/client/vorbis/mdct.o \
  $(B)/client/vorbis/psy.o \
  $(B)/client/vorbis/registry.o \
  $(B)/client/vorbis/res0.o \
  $(B)/client/vorbis/smallft.o \
  $(B)/client/vorbis/sharedbook.o \
  $(B)/client/vorbis/synthesis.o \
  $(B)/client/vorbis/vorbisfile.o \
  $(B)/client/vorbis/window.o
endif
endif

ifeq ($(USE_OPUS),1)
ifeq ($(USE_SYSTEM_OPUS),0)
OPUSOBJ = \
  $(B)/client/opus/analysis.o \
  $(B)/client/opus/mlp.o \
  $(B)/client/opus/mlp_data.o \
  $(B)/client/opus/opus.o \
  $(B)/client/opus/opus_decoder.o \
  $(B)/client/opus/opus_encoder.o \
  $(B)/client/opus/opus_multistream.o \
  $(B)/client/opus/opus_multistream_encoder.o \
  $(B)/client/opus/opus_multistream_decoder.o \
  $(B)/client/opus/repacketizer.o \
  $(B)/client/opus/extensions.o \
  \
  $(B)/client/opus/bands.o \
  $(B)/client/opus/celt.o \
  $(B)/client/opus/cwrs.o \
  $(B)/client/opus/entcode.o \
  $(B)/client/opus/entdec.o \
  $(B)/client/opus/entenc.o \
  $(B)/client/opus/kiss_fft.o \
  $(B)/client/opus/laplace.o \
  $(B)/client/opus/mathops.o \
  $(B)/client/opus/mdct.o \
  $(B)/client/opus/modes.o \
  $(B)/client/opus/pitch.o \
  $(B)/client/opus/celt_encoder.o \
  $(B)/client/opus/celt_decoder.o \
  $(B)/client/opus/celt_lpc.o \
  $(B)/client/opus/quant_bands.o \
  $(B)/client/opus/rate.o \
  $(B)/client/opus/vq.o \
  \
  $(B)/client/opus/CNG.o \
  $(B)/client/opus/code_signs.o \
  $(B)/client/opus/init_decoder.o \
  $(B)/client/opus/decode_core.o \
  $(B)/client/opus/decode_frame.o \
  $(B)/client/opus/decode_parameters.o \
  $(B)/client/opus/decode_indices.o \
  $(B)/client/opus/decode_pulses.o \
  $(B)/client/opus/decoder_set_fs.o \
  $(B)/client/opus/dec_API.o \
  $(B)/client/opus/enc_API.o \
  $(B)/client/opus/encode_indices.o \
  $(B)/client/opus/encode_pulses.o \
  $(B)/client/opus/gain_quant.o \
  $(B)/client/opus/interpolate.o \
  $(B)/client/opus/LP_variable_cutoff.o \
  $(B)/client/opus/NLSF_decode.o \
  $(B)/client/opus/NSQ.o \
  $(B)/client/opus/NSQ_del_dec.o \
  $(B)/client/opus/PLC.o \
  $(B)/client/opus/shell_coder.o \
  $(B)/client/opus/tables_gain.o \
  $(B)/client/opus/tables_LTP.o \
  $(B)/client/opus/tables_NLSF_CB_NB_MB.o \
  $(B)/client/opus/tables_NLSF_CB_WB.o \
  $(B)/client/opus/tables_other.o \
  $(B)/client/opus/tables_pitch_lag.o \
  $(B)/client/opus/tables_pulses_per_block.o \
  $(B)/client/opus/VAD.o \
  $(B)/client/opus/control_audio_bandwidth.o \
  $(B)/client/opus/quant_LTP_gains.o \
  $(B)/client/opus/VQ_WMat_EC.o \
  $(B)/client/opus/HP_variable_cutoff.o \
  $(B)/client/opus/NLSF_encode.o \
  $(B)/client/opus/NLSF_VQ.o \
  $(B)/client/opus/NLSF_unpack.o \
  $(B)/client/opus/NLSF_del_dec_quant.o \
  $(B)/client/opus/process_NLSFs.o \
  $(B)/client/opus/stereo_LR_to_MS.o \
  $(B)/client/opus/stereo_MS_to_LR.o \
  $(B)/client/opus/check_control_input.o \
  $(B)/client/opus/control_SNR.o \
  $(B)/client/opus/init_encoder.o \
  $(B)/client/opus/control_codec.o \
  $(B)/client/opus/A2NLSF.o \
  $(B)/client/opus/ana_filt_bank_1.o \
  $(B)/client/opus/biquad_alt.o \
  $(B)/client/opus/bwexpander_32.o \
  $(B)/client/opus/bwexpander.o \
  $(B)/client/opus/debug.o \
  $(B)/client/opus/decode_pitch.o \
  $(B)/client/opus/inner_prod_aligned.o \
  $(B)/client/opus/lin2log.o \
  $(B)/client/opus/log2lin.o \
  $(B)/client/opus/LPC_analysis_filter.o \
  $(B)/client/opus/LPC_fit.o \
  $(B)/client/opus/LPC_inv_pred_gain.o \
  $(B)/client/opus/table_LSF_cos.o \
  $(B)/client/opus/NLSF2A.o \
  $(B)/client/opus/NLSF_stabilize.o \
  $(B)/client/opus/NLSF_VQ_weights_laroia.o \
  $(B)/client/opus/pitch_est_tables.o \
  $(B)/client/opus/resampler.o \
  $(B)/client/opus/resampler_down2_3.o \
  $(B)/client/opus/resampler_down2.o \
  $(B)/client/opus/resampler_private_AR2.o \
  $(B)/client/opus/resampler_private_down_FIR.o \
  $(B)/client/opus/resampler_private_IIR_FIR.o \
  $(B)/client/opus/resampler_private_up2_HQ.o \
  $(B)/client/opus/resampler_rom.o \
  $(B)/client/opus/sigm_Q15.o \
  $(B)/client/opus/sort.o \
  $(B)/client/opus/sum_sqr_shift.o \
  $(B)/client/opus/stereo_decode_pred.o \
  $(B)/client/opus/stereo_encode_pred.o \
  $(B)/client/opus/stereo_find_predictor.o \
  $(B)/client/opus/stereo_quant_pred.o \
  \
  $(B)/client/opus/apply_sine_window_FLP.o \
  $(B)/client/opus/corrMatrix_FLP.o \
  $(B)/client/opus/encode_frame_FLP.o \
  $(B)/client/opus/find_LPC_FLP.o \
  $(B)/client/opus/find_LTP_FLP.o \
  $(B)/client/opus/find_pitch_lags_FLP.o \
  $(B)/client/opus/find_pred_coefs_FLP.o \
  $(B)/client/opus/LPC_analysis_filter_FLP.o \
  $(B)/client/opus/LTP_analysis_filter_FLP.o \
  $(B)/client/opus/LTP_scale_ctrl_FLP.o \
  $(B)/client/opus/noise_shape_analysis_FLP.o \
  $(B)/client/opus/process_gains_FLP.o \
  $(B)/client/opus/regularize_correlations_FLP.o \
  $(B)/client/opus/residual_energy_FLP.o \
  $(B)/client/opus/warped_autocorrelation_FLP.o \
  $(B)/client/opus/wrappers_FLP.o \
  $(B)/client/opus/autocorrelation_FLP.o \
  $(B)/client/opus/burg_modified_FLP.o \
  $(B)/client/opus/bwexpander_FLP.o \
  $(B)/client/opus/energy_FLP.o \
  $(B)/client/opus/inner_product_FLP.o \
  $(B)/client/opus/k2a_FLP.o \
  $(B)/client/opus/LPC_inv_pred_gain_FLP.o \
  $(B)/client/opus/pitch_analysis_core_FLP.o \
  $(B)/client/opus/scale_copy_vector_FLP.o \
  $(B)/client/opus/scale_vector_FLP.o \
  $(B)/client/opus/schur_FLP.o \
  $(B)/client/opus/sort_FLP.o
endif
endif

ifeq ($(USE_MP3),1)
ifeq ($(USE_SYSTEM_MP3),0)
MP3OBJ = \
  $(B)/client/libmad/bit.o \
  $(B)/client/libmad/decoder.o \
  $(B)/client/libmad/fixed.o \
  $(B)/client/libmad/frame.o \
  $(B)/client/libmad/huffman.o \
  $(B)/client/libmad/layer3.o \
  $(B)/client/libmad/layer12.o \
  $(B)/client/libmad/stream.o \
  $(B)/client/libmad/synth.o \
  $(B)/client/libmad/timer.o \
  $(B)/client/libmad/version.o
endif
endif

ifeq ($(USE_FLAC),1)
ifeq ($(USE_SYSTEM_FLAC),0)
FLACOBJ = \
  $(B)/client/libflac/bitmath.o \
  $(B)/client/libflac/bitreader.o \
  $(B)/client/libflac/bitwriter.o \
  $(B)/client/libflac/cpu.o \
  $(B)/client/libflac/crc.o \
  $(B)/client/libflac/fixed.o \
  $(B)/client/libflac/float.o \
  $(B)/client/libflac/format.o \
  $(B)/client/libflac/lpc.o \
  $(B)/client/libflac/md5.o \
  $(B)/client/libflac/memory.o \
  $(B)/client/libflac/stream_decoder.o \
  $(B)/client/libflac/window.o
endif
endif

Q3OBJ = \
  $(B)/client/cl_cgame.o \
  $(B)/client/cl_cin.o \
  $(B)/client/cl_console.o \
  $(B)/client/cl_input.o \
  $(B)/client/cl_keys.o \
  $(B)/client/cl_main.o \
  $(B)/client/cl_net_chan.o \
  $(B)/client/cl_parse.o \
  $(B)/client/cl_scrn.o \
  $(B)/client/cl_ui.o \
  $(B)/client/cl_avi.o \
  $(B)/client/cl_jpeg.o \
  \
  $(B)/client/cm_load.o \
  $(B)/client/cm_patch.o \
  $(B)/client/cm_polylib.o \
  $(B)/client/cm_test.o \
  $(B)/client/cm_trace.o \
  \
  $(B)/client/cmd.o \
  $(B)/client/common.o \
  $(B)/client/cvar.o \
  $(B)/client/files.o \
  $(B)/client/history.o \
  $(B)/client/keys.o \
  $(B)/client/md4.o \
  $(B)/client/md5.o \
  $(B)/client/msg.o \
  $(B)/client/net_chan.o \
  $(B)/client/net_ip.o \
  $(B)/client/huffman.o \
  $(B)/client/huffman_static.o \
  \
  $(B)/client/snd_adpcm.o \
  $(B)/client/snd_dma.o \
  $(B)/client/snd_mem.o \
  $(B)/client/snd_mix.o \
  $(B)/client/snd_wavelet.o \
  \
  $(B)/client/snd_main.o \
  $(B)/client/snd_codec.o \
  $(B)/client/snd_codec_wav.o \
  \
  $(B)/client/sv_bot.o \
  $(B)/client/sv_ccmds.o \
  $(B)/client/sv_client.o \
  $(B)/client/sv_filter.o \
  $(B)/client/sv_game.o \
  $(B)/client/sv_init.o \
  $(B)/client/sv_main.o \
  $(B)/client/sv_net_chan.o \
  $(B)/client/sv_snapshot.o \
  $(B)/client/sv_world.o \
  \
  $(B)/client/q_math.o \
  $(B)/client/q_shared.o \
  \
  $(B)/client/unzip.o \
  \
  $(B)/client/be_aas_bspq3.o \
  $(B)/client/be_aas_cluster.o \
  $(B)/client/be_aas_debug.o \
  $(B)/client/be_aas_entity.o \
  $(B)/client/be_aas_file.o \
  $(B)/client/be_aas_main.o \
  $(B)/client/be_aas_move.o \
  $(B)/client/be_aas_optimize.o \
  $(B)/client/be_aas_reach.o \
  $(B)/client/be_aas_route.o \
  $(B)/client/be_aas_routealt.o \
  $(B)/client/be_aas_sample.o \
  $(B)/client/be_ai_char.o \
  $(B)/client/be_ai_chat.o \
  $(B)/client/be_ai_gen.o \
  $(B)/client/be_ai_goal.o \
  $(B)/client/be_ai_move.o \
  $(B)/client/be_ai_weap.o \
  $(B)/client/be_ai_weight.o \
  $(B)/client/be_ea.o \
  $(B)/client/be_interface.o \
  $(B)/client/l_crc.o \
  $(B)/client/l_libvar.o \
  $(B)/client/l_log.o \
  $(B)/client/l_memory.o \
  $(B)/client/l_precomp.o \
  $(B)/client/l_script.o \
  $(B)/client/l_struct.o

ifeq ($(USE_WEBP),1)
  Q3OBJ += $(B)/client/cl_webp.o
endif

ifeq ($(USE_OGG_VORBIS),1)
  Q3OBJ += $(OGGOBJ) $(VORBISOBJ) \
    $(B)/client/snd_codec_ogg.o
endif

ifeq ($(USE_OPUS),1)
  Q3OBJ += $(OPUSOBJ)
endif

ifeq ($(USE_MP3),1)
  Q3OBJ += $(MP3OBJ) \
    $(B)/client/snd_codec_mp3.o
endif

ifeq ($(USE_FLAC),1)
  Q3OBJ += $(FLACOBJ) \
    $(B)/client/snd_codec_flac.o
endif

ifeq ($(USE_OPENAL),1)
  Q3OBJ += \
    $(B)/client/qal.o \
    $(B)/client/snd_openal.o
endif

ifneq ($(USE_RENDERER_DLOPEN),1)
  ifeq ($(USE_VULKAN),1)
    Q3OBJ += $(Q3RENDVOBJ)
  else
    Q3OBJ += $(Q3REND1OBJ)
  endif
endif

ifeq ($(ARCH),x86)
ifndef MINGW
  Q3OBJ += \
    $(B)/client/snd_mix_mmx.o \
    $(B)/client/snd_mix_sse.o
endif
endif

ifeq ($(ARCH),x86_64)
  Q3OBJ += \
    $(B)/client/snd_mix_x86_64.o
endif

Q3OBJ += \
  $(B)/client/qvm/vm.o \
  $(B)/client/qvm/vm_interpreted.o

ifeq ($(HAVE_VM_COMPILED),true)
  ifeq ($(ARCH),x86)
    Q3OBJ += $(B)/client/qvm/vm_x86.o
  endif
  ifeq ($(ARCH),x86_64)
    Q3OBJ += $(B)/client/qvm/vm_x86.o
  endif
  ifeq ($(ARCH),arm)
    Q3OBJ += $(B)/client/qvm/vm_armv7l.o
  endif
  ifeq ($(ARCH),arm64)
    Q3OBJ += $(B)/client/qvm/vm_aarch64.o
  endif
  ifeq ($(ARCH),ppc64le)
    Q3OBJ += $(B)/client/qvm/vm_powerpc.o
  endif
  ifeq ($(ARCH),ppc64)
    Q3OBJ += $(B)/client/qvm/vm_powerpc.o
  endif
endif

ifeq ($(USE_CURL),1)
  Q3OBJ += $(B)/client/cl_curl.o
endif

ifdef MINGW

  Q3OBJ += \
    $(B)/client/win_main.o \
    $(B)/client/win_shared.o \
    $(B)/client/win_syscon.o \
    $(B)/client/win_resource.o

ifeq ($(USE_SDL),1)
    Q3OBJ += \
        $(B)/client/sdl_glimp.o \
        $(B)/client/sdl_gamma.o \
        $(B)/client/sdl_input.o \
        $(B)/client/sdl_snd.o
else # !USE_SDL
    Q3OBJ += \
        $(B)/client/win_gamma.o \
        $(B)/client/win_glimp.o \
        $(B)/client/win_input.o \
        $(B)/client/win_minimize.o \
        $(B)/client/win_snd.o \
        $(B)/client/win_wndproc.o

ifeq ($(USE_OPENGL_API),1)
    Q3OBJ += \
        $(B)/client/win_qgl.o
endif

ifeq ($(USE_VULKAN_API),1)
    Q3OBJ += \
        $(B)/client/win_qvk.o
endif
endif # !USE_SDL

else # !MINGW

  Q3OBJ += \
    $(B)/client/unix_main.o \
    $(B)/client/unix_shared.o \
    $(B)/client/linux_signals.o

ifeq ($(USE_SDL),1)
    Q3OBJ += \
        $(B)/client/sdl_glimp.o \
        $(B)/client/sdl_gamma.o \
        $(B)/client/sdl_input.o \
        $(B)/client/sdl_snd.o
else # !USE_SDL
    Q3OBJ += \
        $(B)/client/linux_glimp.o \
        $(B)/client/linux_snd.o \
        $(B)/client/x11_dga.o \
        $(B)/client/x11_randr.o \
        $(B)/client/x11_vidmode.o
ifeq ($(USE_OPENGL_API),1)
    Q3OBJ += \
        $(B)/client/linux_qgl.o
endif
ifeq ($(USE_VULKAN_API),1)
    Q3OBJ += \
        $(B)/client/linux_qvk.o
endif
endif # !USE_SDL

endif # !MINGW

# client binary

$(B)/$(TARGET_CLIENT): $(Q3OBJ)
	$(echo_cmd) "LD $@"
	$(Q)$(CC) -o $@ $(Q3OBJ) $(CLIENT_LDFLAGS) $(LDFLAGS)

# modular renderers

$(B)/$(TARGET_REND1): $(Q3REND1OBJ)
	$(echo_cmd) "LD $@"
	$(Q)$(CC) -o $@ $(Q3REND1OBJ) $(SHLIBCFLAGS) $(SHLIBLDFLAGS)

$(B)/$(TARGET_RENDV): $(Q3RENDVOBJ)
	$(echo_cmd) "LD $@"
	$(Q)$(CC) -o $@ $(Q3RENDVOBJ) $(SHLIBCFLAGS) $(SHLIBLDFLAGS)

#############################################################################
# DEDICATED SERVER
#############################################################################

Q3DOBJ = \
  $(B)/ded/sv_bot.o \
  $(B)/ded/sv_client.o \
  $(B)/ded/sv_ccmds.o \
  $(B)/ded/sv_filter.o \
  $(B)/ded/sv_game.o \
  $(B)/ded/sv_init.o \
  $(B)/ded/sv_main.o \
  $(B)/ded/sv_net_chan.o \
  $(B)/ded/sv_snapshot.o \
  $(B)/ded/sv_world.o \
  \
  $(B)/ded/cm_load.o \
  $(B)/ded/cm_patch.o \
  $(B)/ded/cm_polylib.o \
  $(B)/ded/cm_test.o \
  $(B)/ded/cm_trace.o \
  $(B)/ded/cmd.o \
  $(B)/ded/common.o \
  $(B)/ded/cvar.o \
  $(B)/ded/files.o \
  $(B)/ded/history.o \
  $(B)/ded/keys.o \
  $(B)/ded/md4.o \
  $(B)/ded/md5.o \
  $(B)/ded/msg.o \
  $(B)/ded/net_chan.o \
  $(B)/ded/net_ip.o \
  $(B)/ded/huffman.o \
  $(B)/ded/huffman_static.o \
  \
  $(B)/ded/q_math.o \
  $(B)/ded/q_shared.o \
  \
  $(B)/ded/unzip.o \
  \
  $(B)/ded/be_aas_bspq3.o \
  $(B)/ded/be_aas_cluster.o \
  $(B)/ded/be_aas_debug.o \
  $(B)/ded/be_aas_entity.o \
  $(B)/ded/be_aas_file.o \
  $(B)/ded/be_aas_main.o \
  $(B)/ded/be_aas_move.o \
  $(B)/ded/be_aas_optimize.o \
  $(B)/ded/be_aas_reach.o \
  $(B)/ded/be_aas_route.o \
  $(B)/ded/be_aas_routealt.o \
  $(B)/ded/be_aas_sample.o \
  $(B)/ded/be_ai_char.o \
  $(B)/ded/be_ai_chat.o \
  $(B)/ded/be_ai_gen.o \
  $(B)/ded/be_ai_goal.o \
  $(B)/ded/be_ai_move.o \
  $(B)/ded/be_ai_weap.o \
  $(B)/ded/be_ai_weight.o \
  $(B)/ded/be_ea.o \
  $(B)/ded/be_interface.o \
  $(B)/ded/l_crc.o \
  $(B)/ded/l_libvar.o \
  $(B)/ded/l_log.o \
  $(B)/ded/l_memory.o \
  $(B)/ded/l_precomp.o \
  $(B)/ded/l_script.o \
  $(B)/ded/l_struct.o

ifdef MINGW
  Q3DOBJ += \
  $(B)/ded/win_main.o \
  $(B)/client/win_resource.o \
  $(B)/ded/win_shared.o \
  $(B)/ded/win_syscon.o
else
  Q3DOBJ += \
  $(B)/ded/linux_signals.o \
  $(B)/ded/unix_main.o \
  $(B)/ded/unix_shared.o
endif

  Q3DOBJ += \
  $(B)/ded/qvm/vm.o \
  $(B)/ded/qvm/vm_interpreted.o

ifeq ($(HAVE_VM_COMPILED),true)
  ifeq ($(ARCH),x86)
    Q3DOBJ += $(B)/ded/qvm/vm_x86.o
  endif
  ifeq ($(ARCH),x86_64)
    Q3DOBJ += $(B)/ded/qvm/vm_x86.o
  endif
  ifeq ($(ARCH),arm)
    Q3DOBJ += $(B)/ded/qvm/vm_armv7l.o
  endif
  ifeq ($(ARCH),arm64)
    Q3DOBJ += $(B)/ded/qvm/vm_aarch64.o
  endif
  ifeq ($(ARCH),ppc64le)
    Q3DOBJ += $(B)/ded/qvm/vm_powerpc.o
  endif
  ifeq ($(ARCH),ppc64)
    Q3DOBJ += $(B)/ded/qvm/vm_powerpc.o
  endif
endif

$(B)/$(TARGET_SERVER): $(Q3DOBJ)
	$(echo_cmd) "LD $@"
	$(Q)$(CC) -o $@ $(Q3DOBJ) $(LDFLAGS)

#############################################################################
## CLIENT/SERVER RULES
#############################################################################

$(B)/client/%.o: $(ADIR)/%.s
	$(DO_AS)

$(B)/client/%.o: $(CDIR)/%.c
	$(DO_CC)

$(B)/client/%.o: $(SDIR)/%.c
	$(DO_CC)

$(B)/client/%.o: $(CMDIR)/%.c
	$(DO_CC)

$(B)/client/qvm/%.o: $(CMDIR)/%.c
	$(DO_CC_QVM)

$(B)/client/%.o: $(BLIBDIR)/%.c
	$(DO_BOT_CC)

$(B)/client/ogg/%.o: $(OGGDIR)/src/%.c
	$(DO_CC)

$(B)/client/vorbis/%.o: $(VORBISDIR)/lib/%.c
	$(DO_VORBIS_CC)

$(B)/client/opus/%.o: $(OPUSDIR)/src/%.c
	$(DO_CC)

$(B)/client/opus/%.o: $(OPUSDIR)/celt/%.c
	$(DO_CC)

$(B)/client/opus/%.o: $(OPUSDIR)/silk/%.c
	$(DO_CC)

$(B)/client/opus/%.o: $(OPUSDIR)/silk/float/%.c
	$(DO_CC)

$(B)/client/libmad/%.o: $(MADDIR)/%.c
	$(DO_CC)

$(B)/client/libflac/%.o: $(FLACDIR)/src/%.c
	$(DO_FLAC_CC)

$(B)/client/%.o: $(SDLDIR)/%.c
	$(DO_CC)

$(B)/rend1/%.o: $(R1DIR)/%.c
	$(DO_REND_CC)

$(B)/rend1/%.o: $(RCDIR)/%.c
	$(DO_REND_CC)

$(B)/rend1/%.o: $(CMDIR)/%.c
	$(DO_REND_CC)

$(B)/rend1/spng.o: $(JPTURBODIR)/src/spng/spng.c
	$(DO_REND_CC) -DSPNG_STATIC

$(B)/rendv/%.o: $(RVDIR)/%.c
	$(DO_REND_CC)

$(B)/rendv/%.o: $(RCDIR)/%.c
	$(DO_REND_CC)

$(B)/rendv/%.o: $(CMDIR)/%.c
	$(DO_REND_CC)

$(B)/rendv/spng.o: $(JPTURBODIR)/src/spng/spng.c
	$(DO_REND_CC) -DSPNG_STATIC

$(B)/client/%.o: $(UDIR)/%.c
	$(DO_CC)

$(B)/client/%.o: $(W32DIR)/%.c
	$(DO_CC)

$(B)/client/%.o: $(W32DIR)/%.rc
	$(DO_WINDRES)

$(B)/ded/%.o: $(ADIR)/%.s
	$(DO_AS)

$(B)/ded/%.o: $(SDIR)/%.c
	$(DO_DED_CC)

$(B)/ded/%.o: $(CMDIR)/%.c
	$(DO_DED_CC)

$(B)/ded/qvm/%.o: $(CMDIR)/%.c
	$(DO_DED_CC_QVM)

$(B)/ded/%.o: $(BLIBDIR)/%.c
	$(DO_BOT_CC)

$(B)/ded/%.o: $(UDIR)/%.c
	$(DO_DED_CC)

$(B)/ded/%.o: $(W32DIR)/%.c
	$(DO_DED_CC)

$(B)/ded/%.o: $(W32DIR)/%.rc
	$(DO_WINDRES)

#############################################################################
# MISC
#############################################################################

install: release
	@for i in $(TARGETS); do \
		if [ -f $(BR)$$i ]; then \
			$(INSTALL) -D -m 0755 "$(BR)/$$i" "$(DESTDIR)$$i"; \
		fi \
	done

clean: clean-debug clean-release

clean2:
	@echo "CLEAN $(B)"
	@if [ -d $(B) ];then (find $(B) -name '*.d' -exec rm {} \;)fi
	@rm -f $(Q3OBJ) $(Q3DOBJ)
	@rm -f $(TARGETS)

clean-debug:
	@rm -rf $(BD)

clean-release:
	@echo $(BR)
	@rm -rf $(BR)

distclean: clean
	@rm -rf $(BUILD_DIR)

#############################################################################
# DEPENDENCIES
#############################################################################

D_FILES=$(shell find . -name '*.d')

ifneq ($(strip $(D_FILES)),)
 include $(D_FILES)
endif

.PHONY: all clean clean2 clean-debug clean-release copyfiles \
	debug default dist distclean makedirs release \
	targets tools toolsclean
