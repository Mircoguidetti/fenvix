module t_p1(input clk, input signed [7:0] x, input [31:0] u, output [31:0] q);
  assign q = u + (x**2 + 1);
endmodule
module t_p2(input clk, input signed [7:0] x, input [31:0] u, output [31:0] q);
  assign q = u + ~(x**2);
endmodule
module t_p3(input clk, input signed [7:0] x, input [31:0] u, output reg [31:0] q);
  always @(posedge clk) q += x**2;
endmodule
module t_p4(input clk, input signed [7:0] x, y, input [31:0] u, output reg [31:0] q);
  always @(posedge clk) q <= q + (x**2 + y**2);
endmodule
module t_p5(input clk, input signed [7:0] x, input [31:0] u, output [31:0] q, r);
  assign q = u >> (x**2); assign r = {u} * (x**3);
endmodule
module t_p6(input clk, input signed [7:0] x, y, input u, output [31:0] q);
  assign q = (u ? x**2 : 32'sd5) + 32'd1;
endmodule
module t_p7(input clk, input signed [7:0] x, y, input [15:0] u, output [31:0] q, output [15:0] r);
  function [31:0] sq(input signed [7:0] a); sq = a**2 + 32'd0; endfunction
  assign q = sq(x); assign r = (x - y)**2 + u;
endmodule
module t_d1(input clk, input [7:0] a, b, input s, output reg [7:0] y);
  always @(posedge clk) begin y <= #1 a; if (s) y <= #2 b; end
endmodule
module t_d2(input clk, input [7:0] a, b, input s, output reg [7:0] y);
  always @(posedge clk) begin y[3:0] <= #1 a; y[7:4] <= b; end
endmodule
module t_d3(input clk, input [7:0] a, b, input s, output reg [7:0] y, z);
  localparam D = 1;
  always @(posedge clk) y <= #D a; always @(posedge clk) z <= #D y;
endmodule
module t_d4(input clk, input [7:0] a, b, input s, output reg [7:0] y, z);
  always @(posedge clk) y <= #1 a; always @(posedge clk) z <= y;
endmodule
module t_d5(input clk, input [7:0] a, b, input s, output reg [7:0] y, output [7:0] w);
  always @(posedge clk) y <= #5 a; reg [7:0] z; always @(negedge clk) z <= y; assign w = z;
endmodule
module t_d6(input clk, input [7:0] a, b, input s, output reg [7:0] y);
  task t(input [7:0] v); y <= #1 v; endtask
  always @(posedge clk) begin t(a); if (s) y <= b; end
endmodule
module t_d7(input clk, input [7:0] a, b, input s, output reg [7:0] y);
  reg [7:0] m [4]; always @(posedge clk) begin m[a[1:0]] <= #1 b; if (s) m[0] <= a; y <= m[b[1:0]]; end
endmodule
module t_d8(input clk, input [7:0] a, b, input s, output reg [7:0] y, z);
  always @(posedge clk) begin {y, z} <= #1 {a, b}; if (s) z <= #1 a; end
endmodule
module t_i1(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 2; reg [7:0] v = 7; always @(m) v = m; always @(posedge clk) y <= v + a;
endmodule
module t_i2(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m; initial m = 2; reg [7:0] v = 7; always @* v = m; always @(posedge clk) y <= v + a;
endmodule
module t_i3(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 2; reg [7:0] v; always @* v = m; always @(posedge clk) y <= v + a;
endmodule
module t_i4(input clk, input [7:0] a, output reg [7:0] y);
  wire [1:0] m = 2; reg [7:0] v = 7; always @* v = m; always @(posedge clk) y <= v + a;
endmodule
module t_i5(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 2; reg [7:0] v = 7; always @* v = m; always @(posedge clk) begin m <= m + a; y <= v + a; end
endmodule
module t_i6(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 2; reg [7:0] v; always @* v = m; always @(posedge clk) begin m <= a; y <= v + a; end
endmodule
module t_i7(input clk, input [7:0] a, output [7:0] y);
  reg [7:0] m [2] = '{3, 4}; reg [7:0] v = 7; always @* v = m[0] + m[1]; assign y = v ^ a;
endmodule
