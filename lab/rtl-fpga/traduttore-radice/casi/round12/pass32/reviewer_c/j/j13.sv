module t(input clk, input [2:0] s, input [255:0] a, output logic hit); wire [31:0] r = a[32*s +: 32]; always_ff @(posedge clk) hit <= r == 32'h80000001; endmodule
