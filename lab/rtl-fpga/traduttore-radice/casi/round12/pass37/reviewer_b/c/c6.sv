// union, enum fsm, wait states, nested struct arrays in ports
package z; typedef union packed {logic [31:0] w; logic [3:0][7:0] b; struct packed {logic [6:0] f; logic [24:0] r;} i;} u; typedef struct packed {u [1:0] a; logic [2:0] n;} s; typedef enum logic [2:0] {A=1,B=3,C=6} e; endpackage
module c6 import z::*;(input clk,rst,input s i,output s o,input [1:0] k,output e st,output logic [6:0] f);
 e nx; always_comb begin nx=st; case(st) A: if(i.n[0]) nx=B; B: if(i.a[0].i.f==7'h13) nx=C; else if(i.n==0) nx=A; C: nx=e'(i.n[1]?A:C); default: nx=A; endcase end
 always_ff @(posedge clk or negedge rst) if(!rst) begin st<=A; o<='{a:'{default:32'h5a5a0000},n:3'd5}; end else begin st<=nx; if(st==B) o.a[k[0]].b[k]<=i.a[k[1]].b[~k]; else o.n<=o.n+i.n; if(nx inside {C,3'd5}) o.a[1]<={i.a[0].w[15:0],o.a[1].w[31:16]}; end
 assign f=o.a[k[0]].i.f;
endmodule
