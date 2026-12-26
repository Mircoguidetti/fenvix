// Forms that have a NOTE in a `localparam` or in a `generate if`, and none when they are written in a range, in a dimension, in {n{...}}, in a cast, in [i +: n], in an `enum`, as the value of an argument by default
module t1(input [31:0] a, output [31:0] y, output bad);   // `8'(v >> 4)` of a vector with two dimensions, in a range: 8'h34 & 7 = 4, Verilator 7
  localparam logic [3:0][7:0] CFG = 32'h11223374; localparam int W = 8'(CFG >> 4);     // 8'h37: this one has the NOTE
  assign y = W; assign bad = W != 8'h37; endmodule
module t2(input [31:0] a, output [31:0] y, output bad);
  localparam logic [3:0][7:0] CFG = 32'h00001200; wire [8'(CFG >> 8) - 1:0] x;         // 18 bits
  assign x = a; assign y = x; assign bad = y != a[17:0]; endmodule
module t3(input [31:0] a, output [31:0] y, output bad);
  localparam logic [3:0][7:0] CFG = 32'h00000120; assign y = {8'(CFG >> 4){1'b1}}; assign bad = y != 32'h3ffff; endmodule   // 8'h12 = 18 ones
module t4(input [31:0] a, output [31:0] y, output bad);
  localparam logic [3:0][7:0] CFG = 32'h00000120; assign y = (8'(CFG >> 4))'(a); assign bad = y != a[17:0]; endmodule
module t5(input [31:0] a, output [31:0] y, output bad);
  localparam logic [3:0][7:0] CFG = 32'h00000120; assign y = a[0 +: 8'(CFG >> 4)]; assign bad = y != a[17:0]; endmodule
module t6(input [31:0] a, output [31:0] y, output bad);
  localparam logic [3:0][7:0] CFG = 32'h00000120; function automatic logic [31:0] f(input logic [31:0] x, input logic [7:0] n = 8'(CFG >> 4)); return x + n; endfunction assign y = f(a); assign bad = y != a + 18; endmodule
module t7(input clk, input we, input [7:0] i, d, output [7:0] q, output bad);          // a cast lost in a dimension: 8'(200 + 100) = 44 places
  localparam logic [7:0] A = 200, B = 100; logic [7:0] m [8'(A + B)]; initial foreach (m[k]) m[k] = 0;
  always_ff @(posedge clk) if (we) m[i] <= d; assign q = i < 100 ? m[i[6:0] % 100] : 0; assign bad = $size(m) != 44; endmodule
module t8(input [31:0] a, output [31:0] y, output bad);
  localparam logic signed [3:0] S = -4'sd2; localparam logic [7:0] U = 8'd100; wire [((U + S ** 2) >> 3) - 1:0] x;   // 4'sd14 without a sign: (100 + 196) >> 3 = 37
  assign x = '1; assign y = $bits(x); assign bad = y != 37; endmodule
module t9(input [31:0] a, output [31:0] y, output bad);
  localparam logic signed [7:0] S = -8'sd2; localparam logic [7:0] U = 8'd4; wire [31:0] x = {(U + 16'(S >>> 1)){1'b1}};   // 4 + 16'hffff = 3 on 16 bits
  assign y = x; assign bad = y != 7; endmodule
