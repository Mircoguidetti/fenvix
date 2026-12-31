module t(input clk, input [7:0] a, output logic [7:0] y);
 always @(clk) y = a;
endmodule
