module t(input clk, ck2, input [3:0] a, output logic [3:0] y); always_ff @(posedge clk or posedge ck2) y <= y + a; endmodule
