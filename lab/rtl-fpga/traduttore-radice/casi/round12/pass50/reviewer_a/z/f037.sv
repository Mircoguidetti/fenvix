module t(input clk, input [7:0] a, output logic [7:0] y);
 assign y = a ** 2 + 2 ** a[2:0];
endmodule
