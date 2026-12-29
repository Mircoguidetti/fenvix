module t(input clk, input a, b, input [3:0] d, output logic signed [3:0] y); always_ff @(posedge clk) y <= $signed(a) % $signed(b) + $signed(a) / $signed(b); endmodule
