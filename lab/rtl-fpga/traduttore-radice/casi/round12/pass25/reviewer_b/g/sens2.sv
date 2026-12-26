module top(input clk, input [15:0] a, input [3:0] i, input en, output reg [15:0] y, output [15:0] o);
  logic [15:0] k, z; always_ff @(posedge clk) k <= a;
  always @(k) begin if (en) z = k; else z = 0; end
  always @(k, i) y = z + i; assign o = z;
endmodule
