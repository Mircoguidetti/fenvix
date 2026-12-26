module t_za(input clk, input m, input [3:0] a, output reg [3:0] y, output [3:0] e); localparam [3:0] P=4'b1??0, Q=4'b0?1?; always_comb casez (a) (m?P:Q): y=1; default: y=0; endcase assign e=m?(a[3]&!a[0]):(!a[3]&a[1]); endmodule
module t_zb(input clk, input [3:0] a, output reg [1:0] y, output [1:0] e); localparam [7:0] P={4'b1??0,4'b0?1?}; always_comb begin y=0; for(int k=0;k<2;k++) casez (a) P[4*k+:4]: y[k]=1; default:; endcase end assign e={a[3]&!a[0],!a[3]&a[1]}; endmodule
module t_zc(input clk, input [3:0] a, output [1:0] y, output [1:0] e); localparam [1:0][3:0] P={4'b1??0,4'b0?1?}; genvar k; generate for(k=0;k<2;k++) begin: g assign y[k]= a ==? P[k]; end endgenerate assign e={a[3]&!a[0],!a[3]&a[1]}; endmodule
module zd #(parameter [3:0] P=4'b1??0)(input [3:0] a, output reg y); always_comb casez(a) P: y=1; default: y=0; endcase endmodule
module t_zd(input clk, input [3:0] a, output [1:0] y, output [1:0] e); zd u(a,y[1]); zd #(.P(4'b0?1?)) v(a,y[0]); assign e={a[3]&!a[0],!a[3]&a[1]}; endmodule
module ze #(parameter [3:0] P=4'b1??0)(input [3:0] a, output y); assign y = a ==? P; endmodule
module t_ze(input clk, input [3:0] a, output [1:0] y, output [1:0] e); ze u(a,y[1]); ze #(.P(4'b0?1?)) v(a,y[0]); assign e={a[3]&!a[0],!a[3]&a[1]}; endmodule
module t_zf(input clk, input [3:0] a, input [2:0] f, output reg [1:0] y, output [1:0] e); localparam [3:0] P=4'b1??0; always_comb begin y=0; casez ({a,f}) {P,3'b0??}: y=1; {P,3'b1?1}: y=2; default:; endcase end assign e=(a[3]&!a[0])?(!f[2]?1:f[0]?2:0):0; endmodule
module t_zg(input clk, input [3:0] a, output y, output e); localparam [3:0] P=4'b1??0; function automatic logic hit(input [3:0] x, input [3:0] p); casez(x) p: hit=1; default: hit=0; endcase endfunction assign y=hit(a,P); assign e=a[3]&!a[0]; endmodule
module t_zh(input clk, input [3:0] a, output y, output e); typedef enum logic [3:0] {A=4'b1??0,B=4'b0?1?} o_t; assign y=a ==? A; assign e=a[3]&!a[0]; endmodule
module t_zi(input clk, input [3:0] a, output reg y, output e); localparam [3:0] P=4'b1??0; always_comb casex(a) P|4'b0: y=1; default: y=0; endcase assign e=a[3]&!a[0]; endmodule
module t_zj(input clk, input [3:0] a, output reg y, output e); typedef struct packed {logic [3:0] v; logic [1:0] k;} t; localparam t P='{4'b1??0,2'd1}; always_comb casez(a) P.v: y=1; default: y=0; endcase assign e=a[3]&!a[0]; endmodule
module t_zk(input clk, input [3:0] a, output reg y, output e); `define PAT 4'b1??0
 always_comb y = a inside {`PAT, 4'b01?1}; assign e=(a[3]&!a[0])|(a[3:2]==1&a[0]); endmodule
