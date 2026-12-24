CC = gcc
CFLAGS = -std=c11 -O2 -g -Wall -Wextra -Werror -Wconversion -Wshadow -fPIC
RT = ../runtime-host
B = build
SRC = $(filter-out src/cl.c src/aws.c,$(wildcard src/*.c))
DEPS = $(wildcard src/*.c src/*.h include/*.h) $(wildcard $(RT)/src/*.[ch] $(RT)/include/*.h) $(RT)/tests/memory.c $(wildcard tests/*.c) Makefile
# the tests count the memory taken and given back, and make one request fail: only in the test library, the sources are the same
WRAP = -Wl,--wrap=malloc,--wrap=calloc,--wrap=realloc,--wrap=free,--wrap=fwrite
TESTS = $(SRC) $(wildcard $(RT)/src/*.c) $(RT)/tests/memory.c $(wildcard tests/*.c)

all: $(B)/tests.so $(B)/tests-asan.so
$(B)/tests.so: $(DEPS)
	mkdir -p $(B) && $(CC) $(CFLAGS) -shared -o $@ $(TESTS) $(WRAP)
$(B)/tests-asan.so: $(DEPS)
	mkdir -p $(B) && $(CC) $(CFLAGS) -O1 -fsanitize=address,undefined -fno-sanitize-recover=all -shared -o $@ $(TESTS) $(WRAP)
clean:
	rm -rf $(B)
.PHONY: all clean
