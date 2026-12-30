// '{default: R}
package p; typedef struct packed {logic [3:0] a; logic [7:0] b;} t; typedef logic [3:0][7:0] row; localparam t R = '{a:4'h9, b:8'd5}; localparam row S = 32'h01020304; endpackage
module r1(input clk, rst, input p::t d, input [1:0] s, output p::t y); p::t q [4];
 always_ff @(posedge clk) if (rst) q <= '{default: p::R}; else q[s] <= d; assign y = q[s]; endmodule
module r2(input clk, rst, input [31:0] d, input [1:0] s, output [31:0] y); p::row q [4];
 always_ff @(posedge clk) if (rst) q <= '{default: p::S}; else q[s] <= d; assign y = q[s]; endmodule
module r3(input clk, rst, input [31:0] d, input [1:0] s, output [31:0] y); p::row q [4]; logic [31:0] v; assign v = 32'h7;
 always_ff @(posedge clk) if (rst) q <= '{default: v}; else q[s] <= d; assign y = q[s]; endmodule
module r4(input clk, rst, input [7:0] d, input [1:0] s, output [31:0] y); p::row q [4]; logic [7:0] v; assign v = d;
 always_ff @(posedge clk) if (rst) q <= '{default: v}; else q[s][0] <= d; assign y = q[s]; endmodule
module r5(input clk, rst, input [31:0] d, input [1:0] s, output [31:0] y); typedef struct packed {p::row a; p::row b;} u; u q; p::row w; assign w = d;
 always_ff @(posedge clk) if (rst) q <= '{default: w}; else q.a <= ~d; assign y = q.a ^ (q.b << 1); endmodule
module r6(input clk, rst, input [7:0] d, input [1:0] s, output [31:0] y); typedef struct packed {logic [3:0][7:0] a; logic [7:0] b;} u; u q; logic [7:0] w; assign w = d;
 always_ff @(posedge clk) if (rst) q <= '{default: w}; else q.b <= ~d; assign y = q.a ^ q.b; endmodule
module r7(input clk, rst, input p::t d, input [1:0] s, output p::t y); p::t q [2][2];
 always_ff @(posedge clk) if (rst) q <= '{default: p::R}; else q[s[1]][s[0]] <= d; assign y = q[s[0]][s[1]]; endmodule
module r8(input clk, rst, input [31:0] d, input s, output [31:0] y); logic [1:0][3:0][7:0] q; p::row w; assign w = d;
 always_ff @(posedge clk) if (rst) q <= '{default: w}; else q[s] <= ~d; assign y = q[s]; endmodule
