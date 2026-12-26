module rj3(input clk, input [32:0] v, output logic o1); wire z = 0;  assign o1 = (z ? 33'd5 : v) < (70'd3 / 70'd0); endmodule
