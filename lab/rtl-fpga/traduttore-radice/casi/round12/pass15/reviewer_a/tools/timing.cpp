#include TOPH
#include <cstdio>
int main(){auto c=new VerilatedContext; auto t=new TOP(c); 
 for(int k=0;k<4;k++){ t->clk=0; t->d=0x10+k; t->eval(); for(int s=0;s<5;s++){ c->timeInc(1); t->eval(); } t->clk=1; t->eval(); for(int s=0;s<5;s++){ c->timeInc(1); t->eval(); } OUT; } puts(""); }
