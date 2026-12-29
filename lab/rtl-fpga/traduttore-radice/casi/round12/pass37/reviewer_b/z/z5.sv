// always_comb with functions modifying structures, nested struct literals, signals of enum array, early return & default assignment
package zp; typedef enum logic [1:0] {R,G,B} c_e; typedef struct packed {c_e c; logic signed [6:0] v;} it; typedef struct packed {it [2:0] l; logic [1:0] n;} st;
 function automatic st push(st s,it x); push=s; if(s.n==3) return s; push.l[s.n]=x; push.n=s.n+1; endfunction function automatic st pop(st s); pop=s; pop.l={it'(0),s.l[2:1]}; if(s.n!=0) pop.n=s.n-1; endfunction endpackage
module z5 import zp::*;(input clk,rst,input it x,input pu,po,output st s,output it h,output logic signed [8:0] t,output c_e m[3]);
 st n; always_comb begin n=s; if(po) n=pop(n); if(pu) n=push(n,x); t=0; foreach(s.l[i]) if(i<s.n) t+=s.l[i].v; foreach(m[i]) m[i]=i<s.n?s.l[i].c:R; end always_ff @(posedge clk) if(rst) s<='{l:'{default:'0},n:0}; else s<=n; assign h=s.l[0];
endmodule
