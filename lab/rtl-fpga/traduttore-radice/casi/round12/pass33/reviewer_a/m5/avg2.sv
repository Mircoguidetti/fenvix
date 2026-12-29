module t(input clk, input [15:0] a, b, output logic hit); wire [16:0] s = a + b; always_ff @(posedge clk) hit <= s[16:1] == 16'd1234; endmodule
