module t(input clk, input [7:0] a, output logic [7:0] y);
 always @(a or clk) if (clk) y = a;
endmodule
