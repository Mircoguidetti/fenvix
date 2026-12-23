CC = gcc
CFLAGS = -std=c11 -O2 -g -Wall -Wextra -Werror -Wconversion -Wshadow -fPIC
SRC = $(wildcard src/*.c)
DEPS = $(SRC) $(wildcard src/*.h) $(wildcard include/*.h) tests/memory.c Makefile
B = build
# the tests count the memory taken and given back, and make one request fail: only in the test library, the sources are the same
WRAP = -Wl,--wrap=malloc,--wrap=calloc,--wrap=realloc,--wrap=free,--wrap=fwrite

all: $(B)/libfnxrt.a $(B)/tests.so $(B)/tests-asan.so
$(B)/libfnxrt.a: $(DEPS)
	mkdir -p $(B)/o && cd $(B)/o && $(CC) $(CFLAGS) -c $(addprefix ../../,$(SRC)) && ar rcs ../libfnxrt.a *.o
$(B)/tests.so: $(DEPS)
	mkdir -p $(B) && $(CC) $(CFLAGS) -shared -o $@ $(SRC) tests/memory.c $(WRAP)
$(B)/tests-asan.so: $(DEPS)
	mkdir -p $(B) && $(CC) $(CFLAGS) -O1 -fsanitize=address,undefined -fno-sanitize-recover=all -shared -o $@ $(SRC) tests/memory.c $(WRAP)
clean:
	rm -rf $(B)
.PHONY: all clean
