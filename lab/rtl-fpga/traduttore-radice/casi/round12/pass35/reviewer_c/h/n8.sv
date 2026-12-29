module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] c; initial c = 3; always @(posedge clk) c <= c + a; always @(c or a[0]) y = c + a; endmodule
