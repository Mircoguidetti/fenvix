// b8 same, declared after: chain of declarations
module s4(input [3:0] a, output [3:0] q); assign q = a; endmodule
module t(input clk, input [7:0] a, output [7:0] y, output reg [7:0] r); logic [7:0] w = 8'h39; logic [7:0] x = w + 1; s4 v(a[7:4], w[7:4]); always @(posedge clk) r <= r ^ x; assign y = w; endmodule
