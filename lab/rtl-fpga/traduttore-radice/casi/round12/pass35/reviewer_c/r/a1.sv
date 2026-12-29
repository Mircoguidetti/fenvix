module m #(parameter W=4)(input clk, input [W-1:0] d, output logic [W-1:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w; m #(4) u(clk, {a[3:1], w[0]}, w); defparam u.W = 4; assign y = w; endmodule
