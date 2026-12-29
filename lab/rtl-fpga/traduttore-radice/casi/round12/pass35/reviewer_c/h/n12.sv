module t(input clk, input ck2, input [3:0] a, output logic [3:0] y, z); always @(posedge clk or posedge ck2) if (clk) y <= a; else y <= y + 1; always @(posedge ck2) z <= y; endmodule
