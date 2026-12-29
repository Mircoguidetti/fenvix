module t(input clk, input [3:0] a, output logic [3:0] y); event e; always @(posedge clk) y <= a; endmodule
