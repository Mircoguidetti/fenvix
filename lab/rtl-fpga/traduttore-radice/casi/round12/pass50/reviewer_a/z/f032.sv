module t(input clk, input [7:0] a, output logic [7:0] y);
 assign y = a[0] ? a[1] ? 1 : 2 : a[2] ? 3 : 'x;
endmodule
