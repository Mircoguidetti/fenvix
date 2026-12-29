module t(input clk, input ck2, input [3:0] a, output logic [3:0] y, z); always @(posedge clk) y <= a; always @(posedge ck2) z <= y; endmodule
