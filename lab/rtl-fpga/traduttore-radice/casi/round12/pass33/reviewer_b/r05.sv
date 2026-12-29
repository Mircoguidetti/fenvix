module t(input clk, input [15:0] a, b, c, d, input [31:0] f, h, output logic q);  wire [17:0] s = {a, 1'b0} + b; always_ff @(posedge clk) q <= s > 18'd150001; endmodule
