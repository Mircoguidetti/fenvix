module t(input clk, input [7:0] a, output logic [7:0] y);
 assign y = {<<4{a}};
endmodule
