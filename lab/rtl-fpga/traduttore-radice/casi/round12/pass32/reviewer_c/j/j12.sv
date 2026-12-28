module t(input clk, input [4:0] s, input [31:0] a, output logic hit); wire [31:0] r = (a << s) | (a >> (32 - s)); always_ff @(posedge clk) hit <= r == 32'h80000001; endmodule
