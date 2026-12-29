module t(input clk, input [15:0] a, b, c, output logic hit); wire [17:0] s = a + b + c; always_ff @(posedge clk) hit <= s == 18'd300; endmodule
