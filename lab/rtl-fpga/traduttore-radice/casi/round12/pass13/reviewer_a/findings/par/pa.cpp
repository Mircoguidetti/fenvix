#include "Vpa.h"
#include <cstdio>
int main(){ Vpa t; t.eval(); for(int i=0;i<13;i++) printf("u%d bits=%d signed=%d cat=%010lx inv=%016lx\n",i,(int)t.b[i],(int)t.g[i],(long)t.c[i],(long)t.h[i]); }
