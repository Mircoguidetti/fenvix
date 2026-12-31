
module mul_sgn_mix (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic signed [7:0] p; logic [7:0] q; assign p = d[7:0], q = e[7:0]; assign y = p * $signed({1'b0, q}) + $signed(p >>> 2);
endmodule
