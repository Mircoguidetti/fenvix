module t(input clk, input [7:0] a, output logic [7:0] y);
 assign y = 8'(unsigned'(3'(signed'(a[1:0]))));
endmodule
