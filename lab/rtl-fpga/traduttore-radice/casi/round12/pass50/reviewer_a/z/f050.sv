module t(input clk, input [7:0] a, output logic [7:0] y);
 specify (a => y) = 1; endspecify assign y = a;
endmodule
