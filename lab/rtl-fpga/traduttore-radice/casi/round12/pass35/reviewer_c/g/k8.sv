module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] m [bit [1:0]]; always @(posedge clk) y <= a; endmodule
