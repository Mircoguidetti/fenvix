#include "Vt.h"
#include <cstdio>
// fill m[0..7]=0x10+i through ptr=i-1 .. , then ptr=7,cmd=FF: position 8 of 8
int main(){auto*t=new Vt;auto ck=[&]{t->clk=0;t->eval();t->clk=1;t->eval();};
 t->cmd=0xFF; for(int i=0;i<7;i++){t->ptr=i;t->d=0x11+i;ck();} t->cmd=0;t->ptr=0;ck(); unsigned a=t->o; t->ptr=7;t->cmd=0xFF;t->d=0xEE;ck(); t->cmd=0;t->ptr=0;ck(); printf("m[0] before %02x, after writing m[7+1]: %02x\n",a,t->o);}
