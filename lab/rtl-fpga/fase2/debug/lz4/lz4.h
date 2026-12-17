// Intestazione mancante sulla macchina (c'è solo /lib/x86_64-linux-gnu/liblz4.so.1, senza lz4.h): le sole due
// funzioni di LZ4 che usa lo scrittore FST di Verilator (fstcpp_writer.cpp, non modificato), con la firma della
// libreria LZ4 1.9 (DEBUG-A.md §2 punto 3).
#pragma once
extern "C" {
int LZ4_compressBound(int inputSize);
int LZ4_compress_default(const char* src, char* dst, int srcSize, int dstCapacity);
}
