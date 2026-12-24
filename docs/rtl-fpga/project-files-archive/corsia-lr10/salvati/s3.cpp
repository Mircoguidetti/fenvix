#include <bits/stdc++.h>
using namespace std;typedef pair<int,int> pii;
int NX,NY,nv,nm,no,ns,base_;const int L=14,Lf=4,SA=4,NF=8;
vector<int> kind,usc;struct Op{int core,rd,tm,mem,rip,n,r[4];};vector<Op> op;struct St{int x,n,e;};vector<St> st;
struct Nd{int ti,core,dest,k,x,h;};// 0 op 1 invio 2 scrivi 3 copia 4 xinvio
vector<Nd> nd;vector<int> es,ed,ec;vector<int> hs,sc,sv,hp,pc,pv;vector<int> T,Tb,extra;
vector<int> padr;vector<vector<int>> cop;vector<char> hostc;
int pip(int c){return c>=base_?Lf:L;}
int salti(int a,int b){if(a>=base_||b>=base_)return SA;return ((b%NX-a%NX)+NX)%NX+((b/NX-a/NX)+NY)%NY;}
int dur(int i){auto&z=nd[i];return (z.ti==1||z.ti==3)?pip(z.core)+z.h+1:pip(z.core);}
void arc(int a,int b,int c){es.push_back(a);ed.push_back(b);ec.push_back(c);}
void build(){nd.clear();es.clear();ed.clear();ec.clear();vector<int> f(nv,-1);unordered_map<long long,int> inv;unordered_map<long long,vector<int>> ls;hostc.assign(nv,0);
 vector<vector<int>> lld(nm);vector<int> ul(nm,-1);
 auto serve=[&](int x,int c,int q){if(kind[x]==1||kind[x]==2){if(c>=base_)hostc[x]=1;return;}
  if(kind[x]==3){ls[(long long)x<<12|c].push_back(q);return;}
  int s=f[x];if(nd[s].core==c){arc(s,q,pip(c));return;}
  long long key=(long long)x<<12|c;auto it=inv.find(key);int i;if(it==inv.end()){i=nd.size();int o=nd[s].core;nd.push_back({1,o,c,-1,x,salti(o,c)});arc(s,i,pip(o));inv[key]=i;}else i=it->second;
  arc(i,q,dur(i));};
 for(int k=0;k<no;k++){auto&o=op[k];int q=nd.size();nd.push_back({0,o.core,-1,k,-1,0});for(int i=0;i<o.n;i++){bool g=0;for(int j=0;j<i;j++)g|=o.r[j]==o.r[i];if(!g)serve(o.r[i],o.core,q);}
  if(o.rd>=0)f[o.rd]=q;if(o.tm==1)lld[o.mem].push_back(q);if(o.tm==2){for(int a:lld[o.mem])arc(a,q,1);if(ul[o.mem]>=0)arc(ul[o.mem],q,1);ul[o.mem]=q;}}
 vector<map<int,int>> let(nv);for(auto&p:ls)let[p.first>>12][p.first&4095]=p.second.size();
 padr.assign(nv,-1);cop.assign(nv,{});
 for(auto&s:st){int o;if(f[s.n]>=0)o=nd[f[s.n]].core;else if(let[s.x].size()){o=-1;int b=-1;for(auto&p:let[s.x])if(p.second>b)b=p.second,o=p.first;}else o=0;
  padr[s.x]=o;for(auto&p:let[s.x])if(p.first!=o)cop[s.x].push_back(p.first);
  int w=nd.size();nd.push_back({2,o,-1,-1,s.x,0});serve(s.n,o,w);{auto it=ls.find((long long)s.x<<12|o);if(it!=ls.end())for(int r:it->second)arc(r,w,1);}
  for(int c:cop[s.x]){int q=nd.size();nd.push_back({3,o,c,-1,s.x,salti(o,c)});serve(s.n,o,q);for(int r:ls[(long long)s.x<<12|c])arc(r,q,0);}}
 for(auto&s:st)if(s.e){int q=nd.size();nd.push_back({4,padr[s.x],-1,-1,s.x,0});serve(s.n,padr[s.x],q);}
 int N=nd.size(),M=es.size();hs.assign(N+1,0);hp.assign(N+1,0);for(int i=0;i<M;i++)hs[es[i]+1]++,hp[ed[i]+1]++;for(int i=0;i<N;i++)hs[i+1]+=hs[i],hp[i+1]+=hp[i];
 sc.resize(M);sv.resize(M);pc.resize(M);pv.resize(M);auto a=hs,b=hp;for(int i=0;i<M;i++){sv[a[es[i]]]=ed[i];sc[a[es[i]]++]=ec[i];pv[b[ed[i]]]=es[i];pc[b[ed[i]]++]=ec[i];}
 T.assign(N,0);extra.assign(N,0);}
vector<int> nxt,Ps,Pt,BK;
int sched(bool banks){int N=nd.size();vector<int> pr(N),deg(N),ord;ord.reserve(N);for(int i=0;i<N;i++){deg[i]=hp[i+1]-hp[i];if(!deg[i])ord.push_back(i);}
 for(size_t i=0;i<ord.size();i++)for(int e=hs[ord[i]];e<hs[ord[i]+1];e++)if(!--deg[sv[e]])ord.push_back(sv[e]);
 if((int)ord.size()!=N){puts("cerchio");exit(1);}
 for(int i=N-1;i>=0;i--){int z=ord[i],p=dur(z)+extra[z];for(int e=hs[z];e<hs[z+1];e++)p=max(p,sc[e]+pr[sv[e]]);pr[z]=p;}
 vector<int> rdy(N,0),man(N);for(int i=0;i<N;i++)man[i]=hp[i+1]-hp[i];
 typedef tuple<int,int,int> t3;priority_queue<t3,vector<t3>,greater<t3>> att;for(int i=0;i<N;i++)if(!man[i])att.push({0,-pr[i],i});
 vector<priority_queue<pii,vector<pii>,greater<pii>>> lib(base_+1);const int MC=12000;static vector<unsigned char> link,arr,port;link.assign(MC*base_*2,0);arr.assign(MC*(base_+1),0);port.assign(MC,0);
 vector<int> bk(nv,-1),res(nv,0);int viv[16]={0};
 auto reads=[&](int i,int*o){auto&z=nd[i];if(z.ti==0){auto&q=op[z.k];for(int j=0;j<q.n;j++)o[j]=q.r[j];return q.n;}if(z.ti==1){o[0]=z.x;return 1;}o[0]=nxt[z.x];if(z.ti==2){o[1]=o[0];return 2;}return 1;};
 vector<char> fix(nv,0);
 if(banks){auto put=[&](int x,int a){int b=a;for(int j=a;j<a+8;j++)if(viv[j]<viv[b])b=j;bk[x]=b;viv[b]++;fix[x]=1;};
  for(int x=0;x<nv;x++)for(int c:cop[x])if(c==base_)put(x,0);for(int x=0;x<nv;x++)if(padr[x]==base_)put(x,8);for(int x=0;x<nv;x++)if(hostc[x])put(x,8);
  for(int i=0;i<N;i++)if(nd[i].core==base_){int o[4],n=reads(i,o);for(int a=0;a<n;a++){bool g=0;for(int b=0;b<a;b++)g|=o[a]==o[b];if(!g)res[o[a]]++;}}}
 Ps.assign(N,-1);Pt.assign(N,-1);int done=0,t=0,best=1;vector<pii> sca;vector<int> em;
 while(done<N){while(att.size()&&get<0>(att.top())<=t){auto[r,p,n]=att.top();att.pop();lib[nd[n].core].push({p,n});}
  bool any=0;if(t>MC-100){puts("lungo");return 99999;}
  for(int c=0;c<=base_;c++){auto&h=lib[c];if(h.empty())continue;sca.clear();em.clear();int po=c==base_?NF:1;int us[16][4];memset(us,-1,sizeof us);int slot=255;
   while(h.size()&&(int)em.size()<po){auto x=h.top();h.pop();int n=x.second;auto&z=nd[n];int s=-1,j=-1,o[4],nr=0;bool bc=banks&&c==base_;
    if(bc){nr=reads(n,o);bool ok=1;for(int f=0;f<nr;f++){int u=us[bk[o[f]]][f];if(u>=0&&u!=o[f])ok=0;}if(!ok){sca.push_back(x);continue;}
     if(z.ti==2){s=bk[z.x]-8;if(!(slot>>s&1)){sca.push_back(x);continue;}}
     else{for(int q=0;q<8;q++)if(slot>>q&1){if(z.ti==0){if(viv[8+q]>=256)continue;if(s<0||viv[8+q]<viv[8+s])s=q;}else if(s<0)s=q;}if(s<0){sca.push_back(x);continue;}}}
    if(z.ti==1||z.ti==3){if(z.core<base_&&z.dest<base_){int X=z.core%NX,Y=z.core/NX,q=t+L;bool ok=1;for(int pass=0;pass<2&&ok;pass++){if(pass&&arr[(t+L+z.h)*(base_+1)+z.dest]){ok=0;break;}
        int a=X,b=Y,qq=q;while(a!=z.dest%NX){auto&l=link[(qq*base_+b*NX+a)*2];if(pass)l=1;else if(l){ok=0;break;}a=(a+1)%NX;qq++;}
        if(!ok)break;while(b!=z.dest/NX){auto&l=link[(qq*base_+b*NX+a)*2+1];if(pass)l=1;else if(l){ok=0;break;}b=(b+1)%NY;qq++;}}
       if(!ok){sca.push_back(x);continue;}arr[(t+L+z.h)*(base_+1)+z.dest]++;}
      else{int q=t+pip(z.core)+z.h;auto&ar=arr[q*(base_+1)+z.dest];if(ar>=(z.dest==base_?NF:1)){sca.push_back(x);continue;}
       if(banks&&z.dest==base_){if(z.ti==3){j=bk[z.x];if(port[q]>>j&1){sca.push_back(x);continue;}}else{for(int y=0;y<8;y++)if(!(port[q]>>y&1)&&viv[y]<256&&(j<0||viv[y]<viv[j]))j=y;if(j<0){sca.push_back(x);continue;}}port[q]|=1<<j;Pt[n]=j;if(z.ti==1){bk[z.x]=j;viv[j]++;}}
       ar++;}}
    if(bc){Ps[n]=s;slot&=~(1<<s);for(int f=0;f<nr;f++)us[bk[o[f]]][f]=o[f];if(z.ti==0&&op[z.k].rd>=0){bk[op[z.k].rd]=8+s;viv[8+s]++;}
     for(int a=0;a<nr;a++){bool g=0;for(int b=0;b<a;b++)g|=o[a]==o[b];if(!g&&!--res[o[a]]&&!usc[o[a]]&&!fix[o[a]])viv[bk[o[a]]]--;}}
    em.push_back(n);}
   for(auto&x:sca)h.push(x);if(h.size())any=1;
   for(int e:em){T[e]=t;done++;best=max(best,t+dur(e));for(int a=hs[e];a<hs[e+1];a++){int s=sv[a];rdy[s]=max(rdy[s],t+sc[a]);if(!--man[s])att.push({max(rdy[s],nd[s].core==c?t+1:t),-pr[s],s});}}}
  if(any)t++;else if(att.size())t=max(t+1,get<0>(att.top()));}
 BK=bk;return best;}
vector<pii> crit(){int N=nd.size(),z=0,b=-1;for(int i=0;i<N;i++)if(T[i]+dur(i)>b)b=T[i]+dur(i),z=i;vector<pii> o;while(hp[z+1]>hp[z]){int p=-1,m=-1;for(int e=hp[z];e<hp[z+1];e++)if(T[pv[e]]+pc[e]>m)m=T[pv[e]]+pc[e],p=pv[e];o.push_back({z,T[z]-m});z=p;}o.push_back({z,T[z]});return o;}
int migliora(int g,bool bk,bool pr){extra.assign(nd.size(),0);int best=1<<30;vector<int> be,bT;for(int i=0;i<=g;i++){int v=sched(bk);if(pr)printf("%d ",v),fflush(stdout);if(v<best)best=v,be=extra,bT=T;for(auto&p:crit())if(p.second>0)extra[p.first]+=p.second;}T=bT;extra=be;return best;}
int main(int c,char**v){FILE*f=fopen(v[1],"rb");auto R=[&]{int x;if(fread(&x,4,1,f)!=1)exit(2);return x;};NX=R();NY=R();nv=R();base_=NX*NY;kind.resize(nv);for(int&x:kind)x=R();usc.resize(nv);for(int&x:usc)x=R();nm=R();no=R();op.resize(no);for(auto&o:op){o.core=R();o.rd=R();o.tm=R();o.mem=R();o.rip=R();o.n=R();for(int&x:o.r)x=R();}ns=R();st.resize(ns);nxt.assign(nv,-1);for(auto&s:st){s.x=R();s.n=R();s.e=R();nxt[s.x]=s.n;}
 int g0=atoi(v[2]),steps=atoi(v[3]),g=atoi(v[4]),bk=atoi(v[5]);double lim=atof(v[6]);auto t0=chrono::steady_clock::now();
 vector<int> par(no),pd(nv,-1);iota(par.begin(),par.end(),0);function<int(int)> fi=[&](int x){while(par[x]!=x)x=par[x]=par[par[x]];return x;};for(int i=0;i<no;i++)if(op[i].rd>=0)pd[op[i].rd]=i;for(int i=0;i<no;i++)if(op[i].rip>=0&&pd[op[i].rip]>=0)par[fi(i)]=fi(pd[op[i].rip]);
 auto close=[&]{set<int> d;for(int i=0;i<no;i++)if(op[i].core==base_)d.insert(fi(i));int n=0;for(int i=0;i<no;i++)if(op[i].core!=base_&&d.count(fi(i)))op[i].core=base_,n++;return n;};
 printf("chiusura catene +%d\n",close());build();printf("nodi %zu archi %zu\n",nd.size(),es.size());int b=migliora(g0,bk,1);printf("\npartenza %d\n",b);int best=1<<30;
 if(steps){migliora(g,bk,0);}
 for(int s=0;s<steps;s++){int n=0;for(auto&p:crit()){auto&z=nd[p.first];if(z.ti==0&&z.core<base_&&!op[z.k].tm)op[z.k].core=base_,n++;}if(!n){puts("fermo");break;}close();build();int x=migliora(g,bk,0);if(x<best&&c>8){vector<int> e2=extra;int y=sched(bk);if(y!=x)puts("DIVERSO");FILE*o=fopen(v[8],"wb");int h[2]={(int)nd.size(),nv};fwrite(h,4,2,o);for(size_t i=0;i<nd.size();i++){int r[8]={nd[i].ti,nd[i].core,nd[i].dest,nd[i].k,nd[i].x,T[i],Ps[i],Pt[i]};fwrite(r,4,8,o);}fwrite(BK.data(),4,nv,o);fclose(o);}
 best=min(best,x);printf("%d ",x);fflush(stdout);if(chrono::duration<double>(chrono::steady_clock::now()-t0).count()>lim)break;}
 printf("\nmigliore %d\n",min(b,best));
 if(c>7){FILE*o=fopen(v[7],"wb");rewind(f);vector<char> buf(1<<20);size_t n;while((n=fread(buf.data(),1,buf.size(),f)))fwrite(buf.data(),1,n,o);long off=4L*(3+2L*nv+2);for(int i=0;i<no;i++){fseek(o,off+40L*i,SEEK_SET);fwrite(&op[i].core,4,1,o);}fclose(o);}}
