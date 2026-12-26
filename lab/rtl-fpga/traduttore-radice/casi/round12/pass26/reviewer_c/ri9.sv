module ri9(input clk, input [32:0] v, output logic o1); wire z = 0;  assign o1 = (40'd3 / 40'd0) > (z ? 33'd5 : v); endmodule
