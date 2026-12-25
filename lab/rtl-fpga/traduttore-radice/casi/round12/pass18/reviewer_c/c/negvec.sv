module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] s = 0; always @(posedge clk) s <= s + 1; always @(negedge s) y <= y + a; endmodule
