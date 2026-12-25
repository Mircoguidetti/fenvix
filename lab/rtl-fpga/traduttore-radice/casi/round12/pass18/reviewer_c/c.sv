//--- arrtwice
module t(input clk, input [3:0] a,b, output logic [3:0] y, z); logic [3:0] n [2];
 always_comb begin n[0]=a; n[0]=n[0]+b; y=n[1]; n[1]=a; end assign z=n[0]; endmodule
//--- casx1
module t(input clk, input [3:0] a, output logic [3:0] y, z, w); always_comb begin case (a) 4'b1x0x: y=1; 4'b0011: y=2; default: y=0; endcase
 casez (a) 4'b1x0?: z=1; 4'b0011: z=2; default: z=0; endcase w = a === 4'b10x0; end endmodule
//--- wildtab
module t(input clk, input [3:0] a, input [1:0] i, output logic y, z, w); localparam logic [3:0] P [4] = '{4'b1xx0, 4'b01xx, 4'b0000, 4'b111x};
 always_comb begin y = a ==? P[i]; casex (a) P[0]: z=1; P[1]: z = 0; default: z = a[0]; endcase w = a !=? P[1]; end endmodule
//--- wildfor
module t(input clk, input [3:0] a, output logic [3:0] hit); localparam logic [3:0] P [4] = '{4'b1??0, 4'b01??, 4'b0000, 4'b111?};
 always_comb begin for (int i=0;i<4;i++) hit[i] = a ==? P[i]; end endmodule
//--- wildpk
module t(input clk, input [3:0] a, input [1:0] i, output logic [3:0] hit, output logic one); localparam logic [3:0][3:0] P = {4'b1??0, 4'b01??, 4'b0000, 4'b111?};
 always_comb begin for (int k=0;k<4;k++) hit[k] = a ==? P[k]; one = a ==? P[i]; end endmodule
//--- wildgen
module m #(parameter logic [3:0] M = 0)(input [3:0] a, output h, output logic g); assign h = a ==? M; always_comb casez (a) M: g = 1; default: g = 0; endcase endmodule
module t(input clk, input [3:0] a, output [2:0] h, g); m #(4'b1??0) x(a,h[0],g[0]); m #(4'b01??) y(a,h[1],g[1]); m #(4'b0?11) z(a,h[2],g[2]); endmodule
//--- wildfn
module t(input clk, input [3:0] a, input [1:0] i, output logic h);
 function automatic logic hit(input [3:0] v, input logic [3:0] m); return v ==? m; endfunction assign h = hit(a, 4'b1??0); endmodule
//--- wildfnz
module t(input clk, input [3:0] a, input [1:0] i, output logic h);
 function automatic logic hit(input [3:0] v, input logic [3:0] m); casez (v) m: return 1; default: return 0; endcase endfunction assign h = hit(a, 4'b1??0); endmodule
//--- wildst
module t(input clk, input [3:0] a, output logic h); typedef struct packed {logic [3:0] m; logic [3:0] v;} r_t; localparam r_t R = '{m:4'b1??0, v:4'd3};
 assign h = a ==? R.m; endmodule
//--- wildsta
module t(input clk, input [3:0] a, output logic [1:0] h); typedef struct packed {logic [3:0] m; logic [3:0] v;} r_t; localparam r_t [1:0] R = '{'{m:4'b1??0, v:4'd3}, '{m:4'b0?1?, v:4'd4}};
 always_comb for (int i=0;i<2;i++) h[i] = a ==? R[i].m; endmodule
//--- posvec
module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] s = 0; always @(posedge clk) s <= s + 1; always @(posedge s) y <= y + a; endmodule
//--- negvec
module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] s = 0; always @(posedge clk) s <= s + 1; always @(negedge s) y <= y + a; endmodule
//--- senspart
module t(input clk, input [3:0] a, b, output reg [3:0] y); always @(a) y = a & b; endmodule
//--- senspart2
module t(input clk, input [3:0] a, b, output reg [3:0] y); reg [3:0] q; always @(posedge clk) q <= b; always @(a or q) if (a[0]) y = q; else y = b; endmodule
//--- parun
module m #(parameter P = 8'hff)(output [15:0] o, output [15:0] p); localparam X = 4'd15 + 4'd1; localparam Y = -P; assign o = P + 1; assign p = X + Y; endmodule
module t(input clk, input [3:0] a, output [15:0] o, p, q, r); m x(o,p); m #(.P(4'd9)) z(q,r); endmodule
//--- shneg
module t(input clk, input [7:0] a, input signed [2:0] n, output [7:0] x,y, output signed [7:0] z, w); assign x = a << n; assign y = a >> n; assign z = $signed(a) >>> n; assign w = $signed(a) <<< (n-1); endmodule
//--- pw
module t(input clk, input signed [3:0] a, input signed [2:0] n, input [2:0] u, output signed [7:0] x,y,z, output [7:0] w); assign x = a ** n; assign y = a ** u; assign z = (-2) ** u; assign w = 2 ** (n); endmodule
//--- tern
module t(input clk, input [3:0] a, input signed [3:0] s, output [7:0] x,y,z,w); assign x = a[0] ? s : -1; assign y = a[1] ? s : a; assign z = (a[2] ? s : 2'sb10) + 8'sd0; assign w = a ? s*s : ~s; endmodule
//--- ncase
module t(input clk, input [2:0] a, input signed [2:0] s, output logic [3:0] x,y,z); always_comb begin case (s) -1: x=1; -2: x=2; 3'd5: x=3; default: x=0; endcase
 case (a) 9: y=1; 1: y=2; -1: y=3; default: y=0; endcase case (a+a) 14: z=1; 6: z=2; 8: z=3; default: z=0; endcase end endmodule
//--- case1
module t(input clk, input [2:0] a, b, output logic [3:0] x, y); always_comb begin case (1'b1) a[0]: x=1; a[1]&b[0]: x=2; b>a: x=3; default: x=0; endcase x[3] = b[2];
 case (1) a[0]: y=1; a[2:1]: y=2; b: y=3; default: y=0; endcase end endmodule
