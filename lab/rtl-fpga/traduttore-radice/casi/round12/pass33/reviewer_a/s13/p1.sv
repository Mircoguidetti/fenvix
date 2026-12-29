module t(input clk, input [15:0] a, b, c, d, output logic hit); wire [17:0] s = a + b + c + d; always_ff @(posedge clk) hit <= (s >> 2) == 16'd1234; endmodule
