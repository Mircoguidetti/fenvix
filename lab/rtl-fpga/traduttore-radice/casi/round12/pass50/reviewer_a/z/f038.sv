module t(input clk, input [7:0] a, output logic [7:0] y);
 assign y = a / 3 + a % 7 + (a / {1'b0,a[2:0]});
endmodule
