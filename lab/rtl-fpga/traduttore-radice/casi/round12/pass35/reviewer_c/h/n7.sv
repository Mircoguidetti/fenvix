module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] c; logic d; always @(posedge clk) c <= c + a; always @(c) y = c + a; endmodule
