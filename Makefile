# Makefile for self-extracting-executable
# Builds compressor and decompressor tools without CMake

# Detect OS
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
    OS_FLAGS := -DOS_DARWIN
    STAT_CMD := stat -f %z
else ifeq ($(UNAME_S),FreeBSD)
    OS_FLAGS := -DOS_FREEBSD
    STAT_CMD := stat -f %z
else ifeq ($(UNAME_S),Linux)
    OS_FLAGS := -DOS_LINUX
    STAT_CMD := stat -c %s
else
    $(error Unsupported platform: $(UNAME_S))
endif

# Compiler settings
CXX ?= g++
CXXFLAGS := -std=c++17 -O3 -Wall -I. $(OS_FLAGS)
LDFLAGS :=

# ZSTD library (static linking)
ZSTD_INCLUDE := $(shell pkg-config --cflags libzstd 2>/dev/null || echo "-I/opt/homebrew/opt/zstd/include")
# Try to find static library first, fall back to dynamic if not available
ZSTD_STATIC := $(shell pkg-config --variable=libdir libzstd 2>/dev/null)/libzstd.a
ifeq ($(wildcard $(ZSTD_STATIC)),)
    ZSTD_STATIC := /opt/homebrew/opt/zstd/lib/libzstd.a
endif
ifeq ($(wildcard $(ZSTD_STATIC)),)
    $(warning Static ZSTD library not found, falling back to dynamic linking)
    ZSTD_LIBS := $(shell pkg-config --libs libzstd 2>/dev/null || echo "-L/opt/homebrew/opt/zstd/lib -lzstd")
else
    ZSTD_LIBS := $(ZSTD_STATIC)
endif

.PHONY: all clean

all: compressor

pre_compressor: compressor.cpp types.h
	$(CXX) $(CXXFLAGS) $(ZSTD_INCLUDE) -o $@ compressor.cpp $(LDFLAGS) $(ZSTD_LIBS)

decompressor: decompressor.cpp types.h
	$(CXX) $(CXXFLAGS) $(ZSTD_INCLUDE) -o $@ decompressor.cpp $(LDFLAGS) $(ZSTD_LIBS)

compressor: pre_compressor decompressor post_build.sh
	cat pre_compressor decompressor > compressor
	bash post_build.sh >> compressor
	chmod +x compressor

clean:
	rm -f pre_compressor decompressor compressor
