module t(input clk, input [3:0] a, output logic [3:0] y); wire c1 = clk, c2 = c1, c3 = c2; logic [3:0] r; always @(posedge c1) r <= a; always @(posedge c3) y <= r; endmodule
