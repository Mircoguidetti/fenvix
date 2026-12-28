module t(input clk, input [31:0] a, b, output logic hit); wire [31:0] m = a > b ? a - b : b - a; always_ff @(posedge clk) hit <= m == 32'd77; endmodule
