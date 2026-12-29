module t(input clk, input [7:0] a, b, c, output logic hit); wire [9:0] s = a + b + c; always_ff @(posedge clk) hit <= s == 10'd30; endmodule
