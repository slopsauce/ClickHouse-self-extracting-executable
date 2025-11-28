# Self-Extracting Executable Tool

A fast, cross-platform tool for creating self-extracting compressed executables using ZSTD compression.

Extracted from [ClickHouse](https://github.com/ClickHouse/ClickHouse) as a standalone utility.

## Features

- **High compression** - Uses ZSTD (typically 60-80% size reduction)
- **Cross-platform** - Linux, macOS, FreeBSD
- **Self-contained** - ZSTD is statically linked, no dependencies needed
- **Multi-file support** - Bundle multiple files into one executable
- **Automatic execution** - Decompress and run on first launch
- **Parallel decompression** - Fast extraction using multiple processes

## Quick Start

### Build

```bash
make

Requirements:
- C++17 compiler (g++, clang)
- ZSTD library (brew install zstd on macOS, apt-get install libzstd-dev on Ubuntu)

Usage

# Compress a single binary
./compressor output.compressed input_binary

# Compress with specific compression level (1-22, default 5)
./compressor --level=19 output.compressed input_binary

# Bundle multiple files (first one is executed by default)
./compressor --exec=myapp output.compressed myapp config.json data.db

# Decompression only (no execution)
./compressor --exec="" archive.compressed file1 file2 file3

How It Works

When a user runs the compressed executable:
1. First run: Decompresses itself, replaces the compressed binary, then executes
2. Subsequent runs: Executes directly (already decompressed)

The compressed binary contains:
- Decompressor code (runs first)
- ZSTD-compressed data
- Metadata (file sizes, offsets, permissions)

Examples

Distribute a single executable:
./compressor my-app.compressed my-app
# User downloads and runs:
./my-app.compressed  # Decompresses to my-app and executes

Bundle app with dependencies:
./compressor --exec=server bundle.compressed server config.yaml ssl-cert.pem
# On first run: extracts all 3 files, runs server

Maximum compression for large binaries:
./compressor --level=22 app.ultra-compressed large-application

Binary Format

┌──────────────────────┐
│  Decompressor Code   │  ← Executable that runs first
├──────────────────────┤
│  Compressed Files    │  ← ZSTD compressed data
├──────────────────────┤
│  File Metadata       │  ← Offsets, sizes, permissions
├──────────────────────┤
│  Global Metadata     │  ← Archive structure info
└──────────────────────┘

Command-Line Options

- --level=<N> - Compression level (default: 5, max: 22, negative: faster/bigger)
- --decompressor=<path> - Use custom decompressor binary
- --exec=<path> - Specify which file to execute after decompression
  - If omitted: file matching output name is executed
  - If --exec="": decompression only, no execution

Platform Support

- Linux - Full support, tested on Ubuntu/Debian/RHEL
- macOS - Full support, Intel and Apple Silicon
- FreeBSD - Full support

Build Options

make        # Build with static ZSTD
make clean  # Remove build artifacts

The Makefile automatically:
- Detects your OS and sets appropriate flags
- Links ZSTD statically for portability
- Creates the final compressor tool

Technical Details

- Compression: Block-based ZSTD (128MB blocks)
- Decompression: Parallel processing (up to 10 workers)
- Lock mechanism: Prevents race conditions during first-run decompression
- Inode tracking: Detects already-decompressed binaries (Linux)
