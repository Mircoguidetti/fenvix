// type params, nested structs with arrays, let, macros, streaming, foreach multi-d, break/continue
`define MAXN(a,b) ((a)>(b)?(a):(b))
package ip; typedef enum logic [3:0] {S0=4'b0001,S1=4'b0010,S2=4'b0100,S3=4'b1000} oh_t; typedef struct packed {logic [2:0][4:0] c; union packed {logic [7:0] r; struct packed {logic s; logic [6:0] m;} f;} u; oh_t st;} n_t; endpackage
module fifo_t #(parameter type T=logic, parameter int unsigned D=5, localparam int AW=D>1?$clog2(D):1)(input logic clk, rst_n, input T d, input logic push, pop, output T q, output logic full, empty, output logic [AW:0] lvl);
 T m [D]; logic [AW-1:0] w,r; assign full=lvl==(AW+1)'(D); assign empty=lvl==0; assign q=m[r];
 function automatic logic [AW-1:0] nx(logic [AW-1:0] p); return p==AW'(D-1)?'0:p+1'b1; endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {w,r,lvl}<='0; else begin if (push&!full) w<=nx(w); if (pop&!empty) r<=nx(r); lvl<=lvl+(AW+1)'(push&!full)-(AW+1)'(pop&!empty); end
 always_ff @(posedge clk) if (push&!full) m[w]<=d;
endmodule
module i1 import ip::*; (input logic clk, rst_n, input logic [28:0] x, input logic push,pop, output logic [28:0] y, output logic [7:0] rv, output logic [4:0] mx, output logic [2:0] fst, output logic full, empty, output oh_t s);
 n_t a,b; always_comb begin a='{c:x[14:0],u:x[22:15],st:oh_t'(s)}; end logic [3:0] lv; fifo_t #(.T(n_t),.D(5)) f(.clk,.rst_n,.d(a),.push,.pop,.q(b),.full,.empty,.lvl(lv));
 let big(p,q)=p>q?p:q; assign y={b.u.f.s,b.u.f.m,b.c,b.st,lv[1:0]}; assign rv={<<{b.u.r}}; 
 always_comb begin mx='0; foreach (b.c[i]) mx=`MAXN(mx,b.c[i]); fst=7; for (int i=0;i<7;i++) begin if (i==3) continue; if (x[i]) begin fst=3'(i); break; end end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s<=S0; else unique case (s) S0: if (push) s<=S1; S1: s<= pop?S2:S1; S2: s<=S3; S3: s<=S0; default: s<=S0; endcase
endmodule
