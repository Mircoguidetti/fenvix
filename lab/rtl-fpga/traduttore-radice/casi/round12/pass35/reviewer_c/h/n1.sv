module t(input clk, input en, input [3:0] a, output logic [3:0] y); logic [3:0] r; always @(posedge clk) r <= a; always @(negedge clk) if (en) y <= r; endmodule
