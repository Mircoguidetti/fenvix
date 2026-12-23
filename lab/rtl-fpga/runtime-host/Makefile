CC = gcc
CFLAGS = -std=c11 -O2 -g -Wall -Wextra -Werror -Wconversion -Wshadow -fPIC
SRC = $(wildcard src/*.c)
DIP = $(SRC) $(wildcard src/*.h) $(wildcard include/*.h) prove/memoria.c Makefile
B = build
# le prove contano la memoria presa e resa, e fanno fallire una richiesta: solo nella libreria delle prove, i sorgenti sono gli stessi
AVVOLGI = -Wl,--wrap=malloc,--wrap=calloc,--wrap=realloc,--wrap=free,--wrap=fwrite

all: $(B)/libfnxrt.a $(B)/prove.so $(B)/prove-asan.so
$(B)/libfnxrt.a: $(DIP)
	mkdir -p $(B)/o && cd $(B)/o && $(CC) $(CFLAGS) -c $(addprefix ../../,$(SRC)) && ar rcs ../libfnxrt.a *.o
$(B)/prove.so: $(DIP)
	mkdir -p $(B) && $(CC) $(CFLAGS) -shared -o $@ $(SRC) prove/memoria.c $(AVVOLGI)
$(B)/prove-asan.so: $(DIP)
	mkdir -p $(B) && $(CC) $(CFLAGS) -O1 -fsanitize=address,undefined -fno-sanitize-recover=all -shared -o $@ $(SRC) prove/memoria.c $(AVVOLGI)
clean:
	rm -rf $(B)
.PHONY: all clean
