// top v1a
// top v1b
// top v1c
// top v1d
// top v1e
// top v1f
// top v1g
// top v1h
// styles seldom seen: nested module, macro made registers, upward references, config by string, checkers in the design, parameter arrays of structs from the instance
`define FF(q,d,r) always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= r; else q <= d;
`define FFL(q,d,l,r) always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= r; else if (l) q <= d;
`define FFNR(q,d) always_ff @(posedge clk) q <= d;
module v1a(input logic clk,rst_n, input logic [7:0] d, input logic l, output logic [7:0] a,b, output logic [2:0] c); logic [7:0] n; assign n=b+a; `FF(a,d^8'h3,8'h11) `FFL(b,n,l,'1) `FFNR(c,{c[1:0],l}) endmodule
module in_(input logic c, input logic [15:0] i, output logic [15:0] o); always_ff @(posedge c) o<=i+1+v1b.t[3:0]; endmodule
module v1b(input logic clk, input logic [15:0] x, output logic [15:0] y,z); // module inside of a module that sees the outer signals
 logic [15:0] t; assign t=x*3; in_ u(clk,t,y), v(.c(clk),.i(y),.o(z)); endmodule
module v1c #(parameter MODE="FAST", parameter int L= MODE=="FAST" ? 1 : MODE=="SLOW" ? 3 : 0)(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic [31:0] id); if (L==0) $error("bad"); logic [L-1:0][7:0] p; if (L==1) always_ff @(posedge clk) p<=d; else always_ff @(posedge clk) p<={p[L-2:0],d}; assign q=p[L-1], id=32'(MODE); endmodule
module v1d(input logic clk, input logic [7:0] d, output logic [7:0] q,r, output logic [31:0] i); v1c #("SLOW") a(.clk,.d,.q,.id()); v1c #(.MODE("NONE"),.L(2)) b(.clk,.d(q),.q(r),.id(i)); endmodule
package v1p; typedef struct packed {logic [3:0] w; logic [3:0] o; logic s;} f_t; parameter f_t DEF [2]='{'{4,0,1},'{8,4,0}}; endpackage
module v1e #(parameter int N=2, parameter v1p::f_t F [N]=v1p::DEF)(input logic clk, input logic [15:0] x, output logic signed [N-1:0][15:0] y); for (genvar i=0;i<N;i++) begin logic [F[i].w-1:0] t; assign t=x[F[i].o+:F[i].w]; always_ff @(posedge clk) y[i]<= F[i].s ? 16'(signed'(t)) : 16'(t); end endmodule
module v1f(input logic clk, input logic [15:0] x, output logic signed [2:0][15:0] y); localparam v1p::f_t G [3]='{'{w:5,o:3,s:1},'{w:1,o:15,s:1},'{w:12,o:0,s:0}}; v1e #(.N(3),.F(G)) u(.*); endmodule
module v1g(input logic clk,rst_n,push,pop, input logic [7:0] d, output logic [7:0] q, output logic [2:0] n, output logic bad); // fifo with a shadow checker made of logic and assertions with an action
 logic [7:0] m [4]; logic [1:0] r,w; assign q=m[r]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r<=0; w<=0; n<=0; bad<=0; end else begin if (push&&n<4) begin m[w]<=d; w<=w+1; end if (pop&&n>0) r<=r+1; n<=n+3'(push&&n<4)-3'(pop&&n>0); a1: assert (!(push&&n==4)) else bad<=1; end p1: assert property (@(posedge clk) disable iff (!rst_n) n<=4); c1: cover property (@(posedge clk) n==4); endmodule
module v1h(input logic clk, input logic [1:0] s, input logic [3:0][7:0] a, output logic [7:0] y,z,w); // functions with static variables that every path writes, wire functions, unnamed blocks with variables
 function [7:0] pick; input [1:0] k; input [31:0] v; reg [7:0] t; begin case (k) 2'd0: t=v[7:0]; 2'd1: t=v[15:8]; 2'd2: t=v[23:16]; default: t=v[31:24]; endcase pick=t^8'h80; end endfunction wire [7:0] #0 pw=pick(s,a); assign y=pw; always_ff @(posedge clk) begin z<=pick(~s,a); begin logic [7:0] t; t=pick(s^2'd1,{a[0],a[1],a[2],a[3]}); w<=t+pw; end end endmodule
