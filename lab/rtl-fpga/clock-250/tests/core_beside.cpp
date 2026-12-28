// The core with 5 stages or more and the one of before beside each other, same inputs at every cycle (core_beside.py). The programs keep to the contract: no LLD of a word less than L cycles after an LST to it.
// Written by the reviewer of the fifth round (docs/rtl-fpga/clock-250/gstack/03-revisioni.md); the number of stages is LST_STAGES.
#include "Vtop.h"
#include "verilated.h"
#include <random>
#include <vector>
#include <cstdio>
#include <cstdlib>
typedef unsigned long long u64;
Vtop*d; u64 cyc=0,diff=0,cmp=0,nlld=0,nlst=0,nrow=0,nhost=0,npause=0,nper=0,nx=0,nsend=0,nxr=0,nlstw=0,near=0,nstop=0,ndouble=0,nlane=0; std::mt19937 g;
unsigned R(unsigned n){return g()%n;}
bool strict=true; int phase=0;
#define EQ(x) if(d->a_##x!=d->b_##x){ if(diff++<5) printf("DIFF %s cycle %llu phase %d: %llx %llx\n",#x,cyc,phase,(u64)d->a_##x,(u64)d->b_##x);}
bool hchk=false;
void tick(){ d->clk=0; d->eval();
 if(cyc>20){ EQ(t_wep) EQ(t_wen) EQ(t_mwe) EQ(t_xwe) EQ(inj_v) EQ(e_vuota) EQ(e_secca) EQ(e_piena) EQ(lane_v) cmp++;
  if(d->a_t_wep){EQ(t_wap) EQ(t_wdp)} if(d->a_t_wen){EQ(t_wan) EQ(t_wdn)} if(d->a_t_mwe){EQ(t_mwa) EQ(t_mwd) nlstw++;} if(d->a_t_xwe){EQ(t_xval)nx++;}
  if(d->a_inj_v){EQ(inj_dst) EQ(inj_rd) EQ(inj_val)nsend++;}
  if(d->a_lane_v){EQ(lane_port) nlane++;}
  EQ(x_testa)
  if(hchk){EQ(h_rd) nhost++;} }
 d->clk=1; d->eval(); cyc++; }
void idle(){d->h_v=0;d->h_we=0;hchk=false;}
void hw(int sp,unsigned off,u64 v){d->h_v=1;d->h_we=1;d->h_sp=sp;d->h_off=off;d->h_wd=v;hchk=false;tick();idle();}
struct I{int op;unsigned rd;bool nop;int addr;bool dyn;int dur;u64 w;};
int main(int c,char**v){ int seed=atoi(v[1]); int runs=atoi(v[2]); strict=atoi(v[3]); g.seed(seed); d=new Vtop; d->clk=0; idle();
 d->attivo=0;d->av=0;d->fine=0;d->prep_inizio=0;d->prep_fine=0;d->arr_v=0;d->cw_v=0;d->x_togli=0;d->rnd=0;d->j0=0;d->h_sp=0;d->h_off=0;d->h_wd=0;
 for(int i=0;i<30;i++)tick();
 unsigned small[8]; for(int i=0;i<2048;i++)hw(0,i,g()&0x1ffff);
 for(int i=0;i<16384;i++)hw(1,i,g()&0xffff);
 for(int i=0;i<512;i++)hw(3,8192+i,g()&0xffff);
 for(int i=0;i<32;i++)hw(3,i,g()&0xffff);
 for(int i=0;i<4096;i++)hw(2,i,0);
 const int L=LST_STAGES;
 for(int run=0;run<runs;run++){ phase=1;
  for(int i=0;i<8;i++){small[i]=(i&1)?small[i-1]:R(40);hw(0,i,small[i]);}
  unsigned rdd=R(3)?2*R(897):0; ndouble+=rdd>0; d->rnd=0; if(R(2)){d->rnd=32*R(9);}
  hw(3,33,rdd);                        // the double zone; registers 0-7 are fixed and equal in pairs, so an address is the same in both halves
  for(int i=0;i<32;i++)hw(3,i,g()&0xffff);
  int n=1+R(120); int vcpl; std::vector<I> P; int t=0; std::vector<int> at;
  std::vector<std::pair<int,int>> lst; // t, addr(-1 unknown)
  for(int i=0;i<n;i++){ I x; x.dur=1;x.addr=-2; int k=R(100); u64 w=0; unsigned rd=8+R(2040),a=R(2048),b=R(2048),cc=R(2048),dd=R(2048);
   int op; if(k<22)op=21; else if(k<44)op=22; else if(k<52)op=23; else if(k<58)op=24; else if(k<66)op=25; else if(k<71)op=30; else if(k<75)op=0; else {op=1+R(20);}
   if(op==21){ unsigned base; a=R(8);
      // a word written less than L cycles ago is forbidden; the other quarters of its row are searched on purpose
      for(;;){ int near_=-1; for(auto&q:lst) if(t-q.first<L) near_=q.second; 
        if(near_>=0&&R(3)) {int want=(near_&~3)|R(4); if(want<(int)small[a])continue; base=want-small[a];} else base=R(R(2)?64:16300);
        int ad=base+small[a]; bool bad=false; for(auto&q:lst) if(t-q.first<L&&q.second==ad)bad=true; if(bad&&strict){if(!R(20))a=R(8);continue;} bool row=false; for(auto&q:lst) if(t-q.first<L&&(q.second>>2)==(ad>>2))row=true; nrow+=row; for(auto&q:lst) if(t-q.first==L&&q.second==ad)near++; x.addr=ad;break;}
      w=((u64)21<<59)|((u64)rd<<48)|((u64)a<<37)|base; nlld++; }     // the bit 15 (u) stays 0
   else if(op==22){ a=R(8); unsigned base=R(R(2)?64:16300); int ad=base+small[a]; w=((u64)22<<59)|((u64)a<<37)|((u64)b<<26)|((u64)cc<<15)|base; lst.push_back({t,ad}); x.addr=ad; nlst++; }
   else if(op==23) w=((u64)23<<59)|((u64)R(2048)<<48)|((u64)a<<37)|((u64)(LANE_NUMBER&&R(3)==0?LANE_NUMBER:R(2048))<<26);   // one in three to the lane
   else if(op==24) w=((u64)24<<59)|((u64)a<<37);
   else if(op==25){ w=((u64)25<<59)|((u64)rd<<48)|((u64)R(256)<<37); nxr++; }
   else if(op==30) w=((u64)15<<60)|((u64)(g()&1)<<59)|((u64)rd<<48)|((u64)a<<37)|((u64)b<<26)|((u64)cc<<15)|((u64)dd<<4)|R(16);
   else if(op==0){ x.dur=1+R(9); w=((u64)x.dur<<32); }
   else if(op==1) w=((u64)1<<59)|((u64)rd<<48)|((u64)(g()&0xffff)<<32);
   else if(op>=12&&op<=14) w=((u64)op<<59)|((u64)rd<<48)|((u64)a<<37)|((u64)R(16)<<26);
   else if(op==15) w=((u64)op<<59)|((u64)rd<<48)|((u64)a<<37)|((u64)b<<26)|((u64)R(16)<<15);
   else if(op==16) w=((u64)op<<59)|((u64)rd<<48)|((u64)a<<37)|((u64)R(17)<<26)|((u64)R(17)<<15);
   else w=((u64)op<<59)|((u64)rd<<48)|((u64)a<<37)|((u64)b<<26)|((u64)cc<<15);
   x.op=op;x.w=w;P.push_back(x);at.push_back(t);t+=x.dur; }
  vcpl=t-1+L+(R(3)?0:R(20));           // the last instruction ends exactly at the end of the period (t + L <= VCPL)
  for(int i=0;i<n;i++)hw(2,i,P[i].w); hw(3,32,n);
  // start: like fnx4_passo, 4 cycles of preparation
  phase=2; d->attivo=1;d->j0=R(2); d->prep_inizio=1; tick(); d->prep_inizio=0; tick();tick(); d->prep_fine=1;tick();d->prep_fine=0;
  int periods=1+R(8); long q=0; int pp=R(3)?R(60):0; int pause=0; int qx=0; 
  std::vector<int> pend(4,0); bool stop=R(4)==0; long left=stop?R(periods*vcpl):-1; nstop+=stop;     // one run in four is broken off in the middle
  auto env=[&](bool on){ d->arr_v=R(4)==0; d->arr_rd=R(256); d->arr_val=g(); d->cw_v=R(3)==0; d->cw_a=R(512); d->cw_d=g(); 
     int have=pend[0]; d->x_togli=(qx>0&&R(2)); if(d->x_togli)qx--; };
  int hist[3]={0,0,0};
  for(int p=0;p<periods&&left!=0;p++){ nper++; for(int tt=0;tt<vcpl&&left!=0;left--){ 
     if(pause>0){d->av=0;d->fine=0;pause--;npause++;} else if((int)R(400)<pp){pause=R(12);d->av=0;d->fine=0;npause++;} else {d->av=1;d->fine=tt==vcpl-1;tt++;}
     env(true); tick(); qx+=hist[2];hist[2]=hist[1];hist[1]=hist[0];hist[0]=d->a_t_xwe; } }
  d->av=0;d->fine=0; int dr=stop?0:L+2+R(6); for(int i=0;i<dr;i++){env(true);tick();qx+=hist[2];hist[2]=hist[1];hist[1]=hist[0];hist[0]=d->a_t_xwe;}
  d->arr_v=0;d->cw_v=0;d->x_togli=0; d->attivo=0; phase=3;
  // the host, from the first stopped cycle: reads one behind the other, of every space, mixed with writes
  bool prev=false; for(int i=0;i<300;i++){ int sp=R(4); d->h_v=1; d->h_we=R(5)==0; d->h_sp=sp; d->h_wd=((u64)g()<<32)|g();
    if(sp==0){d->h_off=R(2048);if(d->h_we)d->h_off=8+R(2040);} else if(sp==1)d->h_off=R(3)?R(64):R(16384); else if(sp==2)d->h_off=R(4096); else {d->h_off=R(2)?8192+R(512):R(35); if(d->h_we&&d->h_off==32)d->h_wd=n; if(d->h_we&&d->h_off==33)d->h_wd=0;}
    hchk=prev; tick(); prev=true; }
  hchk=true; d->h_v=0; d->h_we=0; tick(); idle();
  // the whole memory, compared
  if(run%20==0) for(int i=0;i<=16384;i++){d->h_v=1;d->h_we=0;d->h_sp=1;d->h_off=i&16383;hchk=i>0;tick();} idle();
  if(run%20==0) for(int i=0;i<=2048;i++){d->h_v=1;d->h_we=0;d->h_sp=0;d->h_off=i&2047;hchk=i>0;tick();} idle();
 }
 printf("seed %d strict %d: runs broken off %llu with the double zone %llu cycles %llu periods %llu pauses %llu LLD %llu (same row as a LST in flight %llu, same word exactly L later %llu) LST %llu written %llu SEND %llu to the lane %llu XSEND %llu XRCV %llu host reads %llu DIFFERENCES %llu\n",seed,strict,nstop,ndouble,cmp,nper,npause,nlld,nrow,near,nlst,nlstw,nsend,nlane,nx,nxr,nhost,diff); return 0;}
