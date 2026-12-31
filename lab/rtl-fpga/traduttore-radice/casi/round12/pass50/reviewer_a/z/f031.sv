module t(input clk, input [7:0] a, output logic [7:0] y);
 assign y = $clog2(a) + $bits(a) + $onehot(a) + $isunknown(a);
endmodule
