// export chain, imports shadowing
package p0; localparam int W = 5; localparam int D = 3; typedef logic [W-1:0] w_t; endpackage
package p1; import p0::*; export p0::*; localparam int E = W + 1; endpackage
package p2; import p1::W; export p1::W; localparam int D = 9; localparam int Z = W * 2; endpackage
package p3; localparam int W = 7; localparam int Q = 1; endpackage
module m1 import p1::*; import p3::Q; (input clk, input [7:0] a, output logic [7:0] y); localparam int R = W + D + E + Q; assign y = a + R; endmodule
module m2 import p2::*; (input clk, input [7:0] a, output logic [7:0] y); localparam int R = W + D + Z; if (R[0]) assign y = a + R; else assign y = a - R; endmodule
module m3 import p1::*; import p3::W; (input clk, input [7:0] a, output logic [7:0] y); assign y = a + W[7:0] + D[7:0]; endmodule
module t(input clk, input [7:0] a, output logic [7:0] x, y, z); m1 u(clk, a, x); m2 v(clk, a, y); m3 w(clk, a, z); endmodule
