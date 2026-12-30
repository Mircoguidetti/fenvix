#include "Vua1.h"
#include <cstdio>
int main(){ Vua1 t; t.ck[0]=0;t.ck[1]=0;t.d=0;t.eval(); for(int i=0;i<6;i++){ t.d=(i+1)&3; t.eval(); t.ck[0]=1; if(i%2)t.ck[1]=1; t.eval(); printf("d=%d q=%d p=%d;",t.d,t.q,t.p); t.ck[0]=0;t.ck[1]=0; t.eval();} puts(""); }
