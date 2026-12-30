// top p1a
// top p1b
// top p1c
// top p1d
// top p1e
// top p1f
// top p1g
// top p1h
// more unusual writing styles of different teams
// a: struct with an inner array written with += at variable lanes and read in the same block, tasks with inout
module p1a(input logic clk,rst, input logic [2:0] i,j, input logic [7:0] d, output logic [7:0][7:0] y, output logic [10:0] s);
 typedef struct packed {logic [7:0][7:0] l; logic [10:0] sum;} t; t r;
 task automatic bump(inout t x, input logic [2:0] k, input logic [7:0] v); x.l[k]+=v; x.sum=x.sum+11'(x.l[k])-11'(v); endtask
 always_ff @(posedge clk) begin t n; n=r; bump(n,i,d); bump(n,j,~d); if (rst) n='0; r<=n; end assign y=r.l, s=r.sum; endmodule
// b: do/while, early return, nested function returning a struct, repeat
module p1b(input logic clk, input logic [15:0] x, output logic [3:0] a, output logic [15:0] r, output logic [4:0] b);
 typedef struct packed {logic f; logic [3:0] p;} fp; function automatic fp ff(input logic [15:0] v, input logic d); ff='0; for (int i=0;i<16;i++) begin automatic int k = d?15-i:i; if (v[k]) return '{1'b1,4'(k)}; end endfunction
 always_ff @(posedge clk) begin int n; logic [15:0] t; a<=ff(x,1).p; b<=ff(~x,1'b0); t=x; n=0; do begin t={t[0],t[15:1]}^16'(n); n++; end while (n<5); repeat (3) t=t+{t[7:0],t[15:8]}; r<=t; end endmodule
// c: tristate-free muxed bus with one-hot AND-OR through reduction of unpacked arrays and default clocking of enable
module p1c #(parameter N=6)(input logic clk, input logic [N-1:0] oh, input logic [N-1:0][8:0] d, output logic [8:0] y, output logic e); logic [8:0] m [N:0]; assign m[0]='0; for (genvar i=0;i<N;i++) assign m[i+1]=m[i]|({9{oh[i]}}&d[i]); always_ff @(posedge clk) begin y<=m[N]; e<=(oh&(oh-1))!=0; end endmodule
// d: param struct with functions computing widths, unpacked param table indexes, generate case
module p1d #(parameter int M=2)(input logic clk, input logic [23:0] a, output logic [23:0] y); localparam int WT [0:3]='{4,8,12,24}; localparam int W=WT[M]; generate case (M) 0,1: begin : s always_ff @(posedge clk) y<={(24/W){a[W-1:0]}}; end 2: begin : m logic [1:0][W-1:0] t; always_ff @(posedge clk) begin t<=a; y<={t[0],t[1]}; end end default: assign y=a; endcase endgenerate endmodule
// e: packed array of enums and an fsm for each entry
module p1e(input logic clk,rst_n, input logic [3:0] go,ak, output logic [3:0][1:0] so, output logic [2:0] nb); typedef enum logic [1:0] {I,R,W,X} s_t; s_t [3:0] s,n; always_comb begin n=s; nb=0; foreach (s[k]) begin case (s[k]) I: if (go[k]) n[k]=R; R: n[k]= ak[k]?X:W; W: if (ak[k]) n[k]=X; X: n[k]= go[k]?R:I; endcase nb+=3'(s[k]!=I); end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) s<={4{I}}; else s<=n; assign so=s; endmodule
// f: async set and reset, sync clear with priority, enable flops from a vendor style wrapper
module dffe #(parameter W=1, parameter logic [W-1:0] RV='0)(input wire ck,rn,sn,ce,sc, input wire [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn or negedge sn) if (!rn) q<=RV; else if (!sn) q<=~RV; else if (ce) q<=sc?RV:d; endmodule
module p1f(input clk,rn,sn,ce,sc, input [11:0] d, output [11:0] q, output z); wire [3:0] a; dffe #(4,4'b1010) u0(clk,rn,sn,ce,sc,d[3:0],a); dffe #(.W(8)) u1(.ck(clk),.rn(rn),.sn(1'b1),.ce(~ce),.sc(sc&a[0]),.d({d[7:4],a}),.q(q[11:4])); assign q[3:0]=a; assign z=&q; endmodule
// g: vote / triple redundancy with arrays of instances with array ports
module vt #(parameter W=8)(input logic [2:0][W-1:0] i, output logic [W-1:0] o, output logic e); assign o=(i[0]&i[1])|(i[1]&i[2])|(i[0]&i[2]); assign e=!(i[0]==i[1]&&i[1]==i[2]); endmodule
module p1g(input logic clk,rst_n, input logic [3:0][7:0] d, input logic [2:0] se, output logic [3:0][7:0] q, output logic [3:0] e); logic [3:0][2:0][7:0] r; logic [3:0][7:0] v; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r<='0; else foreach (r[i,j]) r[i][j]<= (se==3'(j+1)) ? ~d[i] : d[i]^v[i]; vt u[3:0](.i(r),.o(v),.e(e)); assign q=v; endmodule
// h: wide mask generation with shifts of all ones, sized casts, negative strides
module p1h(input logic clk, input logic [5:0] s,l, input logic [63:0] d, output logic [63:0] m,o, output logic signed [6:0] k); always_ff @(posedge clk) begin m<=((64'd1<<l)-1)<<s; o<=(d>>s)&~('1<<l); k<=$signed({1'b0,s})-$signed({1'b0,l}); if (k<0) o<=d<<-k; end endmodule
